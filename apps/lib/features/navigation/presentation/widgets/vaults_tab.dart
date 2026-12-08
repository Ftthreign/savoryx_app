import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/debt/presentation/screens/peer_debt_screen.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_bloc.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_event.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_state.dart';
import 'package:savoryx/features/reconciliation/presentation/screens/reconciliation_wizard_screen.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_bloc.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_event.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_state.dart';
import 'package:savoryx/features/vault/presentation/widgets/clay_vault_card.dart';
import 'package:savoryx/features/vault/presentation/widgets/create_vault_sheet.dart';
import 'package:savoryx/features/vault/presentation/widgets/vault_allocation_modal.dart';

/// Vaults tab displaying Sinking Funds segregated from physical account balances,
/// reactive Safe-to-Spend checks, and direct access to Balance Reconciliation.
class VaultsTab extends StatefulWidget {
  const VaultsTab({
    super.key,
    this.vaultBloc,
    this.accountsStream,
  });

  final VaultBloc? vaultBloc;
  final Stream<List<AccountEntity>>? accountsStream;

  @override
  State<VaultsTab> createState() => _VaultsTabState();
}

class _VaultsTabState extends State<VaultsTab> {
  late final VaultBloc _vaultBloc;
  late final bool _ownsBloc;
  StreamSubscription<List<AccountEntity>>? _accountsSub;

  List<AccountEntity> _accounts = const [];
  String? _selectedAccountId;

  @override
  void initState() {
    super.initState();
    if (widget.vaultBloc != null) {
      _vaultBloc = widget.vaultBloc!;
      _ownsBloc = false;
    } else {
      _vaultBloc = getIt<VaultBloc>();
      _ownsBloc = true;
    }

    final Stream<List<AccountEntity>> stream =
        widget.accountsStream ?? getIt<WatchAccountsUseCase>().call();
    _accountsSub = stream.listen(_onAccountsUpdated);
  }

  void _onAccountsUpdated(List<AccountEntity> accounts) {
    if (!mounted) return;
    final active = accounts.where((a) => !a.isDeleted).toList();
    String? nextId = _selectedAccountId;
    if (active.isEmpty) {
      nextId = null;
    } else if (nextId == null || !active.any((a) => a.id == nextId)) {
      nextId = active.first.id;
    }

    final bool accountChanged = nextId != _selectedAccountId;
    setState(() {
      _accounts = active;
      _selectedAccountId = nextId;
    });

    if (accountChanged && nextId != null) {
      _vaultBloc.add(VaultEvent.loadAccountVaults(nextId));
    }
  }

  void _selectAccount(AccountEntity account) {
    if (_selectedAccountId == account.id) return;
    setState(() => _selectedAccountId = account.id);
    _vaultBloc.add(VaultEvent.loadAccountVaults(account.id));
  }

  AccountEntity? get _selectedAccount {
    final targetId = _selectedAccountId;
    if (targetId == null) return null;
    for (final a in _accounts) {
      if (a.id == targetId) return a;
    }
    return null;
  }

  void _openCreateVaultSheet() {
    final account = _selectedAccount;
    if (account == null) return;
    CreateVaultSheet.show(
      context,
      onSubmit: (input) {
        _vaultBloc.add(
          VaultEvent.created(
            accountId: account.id,
            name: input.name,
            targetAmount: input.targetAmount,
            isLocked: input.isLocked,
          ),
        );
      },
    );
  }

  void _openReconciliationWizard(BigInt totalAllocated) {
    final account = _selectedAccount;
    final Map<String, BigInt> allocatedMap = account == null
        ? const {}
        : <String, BigInt>{account.id: totalAllocated};

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<ReconciliationBloc>(
          create: (_) => getIt<ReconciliationBloc>(),
          child: BlocConsumer<ReconciliationBloc, ReconciliationState>(
            listener: (wizardCtx, recState) {
              if (recState is ReconciliationSuccess) {
                Navigator.of(wizardCtx).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Audit saldo fisik berhasil disimpan.'),
                    ),
                  );
                }
              } else if (recState is ReconciliationFailure) {
                ScaffoldMessenger.of(wizardCtx).showSnackBar(
                  SnackBar(content: Text(recState.message)),
                );
              }
            },
            builder: (wizardCtx, recState) => ReconciliationWizardScreen(
              accounts: _accounts,
              initialAccountId: account?.id,
              allocatedVaultsByAccount: allocatedMap,
              isSubmitting: recState is ReconciliationSubmitting,
              onConfirm: (submission) {
                wizardCtx.read<ReconciliationBloc>().add(
                      ReconciliationEvent.submitted(
                        accountId: submission.account.id,
                        physicalBalance: submission.physicalBalance,
                        notes: submission.notes,
                      ),
                    );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _openPeerDebtsScreen() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PeerDebtScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _accountsSub?.cancel();
    if (_ownsBloc) {
      _vaultBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return BlocProvider<VaultBloc>.value(
      value: _vaultBloc,
      child: BlocConsumer<VaultBloc, VaultState>(
        listener: (context, state) {
          if (state is VaultFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final List<VaultEntity> vaults = switch (state) {
            VaultLoaded(:final vaults) => vaults,
            VaultLoading(:final vaults) => vaults,
            VaultFailure(:final vaults) => vaults,
            VaultInitial() => const [],
          };

          final AccountEntity? selectedAccount = _selectedAccount;
          final BalanceSegregationResult segregation = switch (state) {
            VaultLoaded(:final segregation) => segregation,
            VaultFailure(:final segregation) when segregation != null =>
              segregation,
            _ => BalanceSegregator.segregate(
                physicalBalance:
                    BigInt.from(selectedAccount?.balance ?? 0),
                vaultBalances: vaults.map((v) => v.currentBalance),
              ),
          };

          final String currency = selectedAccount?.currency ?? 'IDR';

          return SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              key: const PageStorageKey<String>('vaults_scroll_view'),
              padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 110.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VIRTUAL VAULTS',
                            style: ClayTypography.labelSm(color: mutedText),
                          ),
                          Text(
                            'Sinking Funds',
                            style: ClayTypography.headlineSm(color: onSurface),
                          ),
                        ],
                      ),
                      ClayButton(
                        key: const Key('open_peer_debt_screen_btn'),
                        borderRadius: BorderRadius.circular(18.0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 9.0,
                        ),
                        semanticLabel: 'Buka Peer Debt dan Talangan',
                        onTap: _openPeerDebtsScreen,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.handshake_outlined,
                              size: 16.0,
                              color: onSurface,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              'Peer Debts',
                              style: ClayTypography.labelSm(color: onSurface),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14.0),
                  if (_accounts.isNotEmpty)
                    _AccountSelectorStrip(
                      accounts: _accounts,
                      selectedAccountId: _selectedAccountId,
                      onSelected: _selectAccount,
                      isDark: isDark,
                    ),
                  const SizedBox(height: 14.0),
                  _VaultSummaryHeroCard(
                    segregation: segregation,
                    currency: currency,
                    onSurface: onSurface,
                    mutedText: mutedText,
                  ),
                  const SizedBox(height: 14.0),
                  _VaultTopActionsRow(
                    hasAccount: selectedAccount != null,
                    onCreateVault: _openCreateVaultSheet,
                    onOpenReconcile: () =>
                        _openReconciliationWizard(segregation.totalAllocated),
                    isDark: isDark,
                    onSurface: onSurface,
                  ),
                  const SizedBox(height: 18.0),
                  if (vaults.isEmpty)
                    _EmptyVaultsCard(
                      hasAccount: selectedAccount != null,
                      mutedText: mutedText,
                      onSurface: onSurface,
                    )
                  else
                    ...vaults.map(
                      (vault) => Padding(
                        padding: const EdgeInsets.only(bottom: 14.0),
                        child: ClayVaultCard(
                          name: vault.name,
                          currentBalance: vault.currentBalance,
                          targetAmount: vault.targetAmount,
                          targetDate: vault.targetDate,
                          currency: currency,
                          isLocked: vault.isLocked,
                          onAllocate: () => VaultAllocationModal.show(
                            context,
                            vaultName: vault.name,
                            mode: VaultTransferMode.allocate,
                            availableLimit: segregation.availableForAllocation,
                            currency: currency,
                            onConfirm: (amount) => _vaultBloc.add(
                              VaultEvent.fundsAllocated(
                                vaultId: vault.id,
                                amount: amount,
                              ),
                            ),
                          ),
                          onWithdraw: () => VaultAllocationModal.show(
                            context,
                            vaultName: vault.name,
                            mode: VaultTransferMode.withdraw,
                            availableLimit: vault.currentBalance,
                            currency: currency,
                            onConfirm: (amount) => _vaultBloc.add(
                              VaultEvent.fundsWithdrawn(
                                vaultId: vault.id,
                                amount: amount,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AccountSelectorStrip extends StatelessWidget {
  const _AccountSelectorStrip({
    required this.accounts,
    required this.selectedAccountId,
    required this.onSelected,
    required this.isDark,
  });

  final List<AccountEntity> accounts;
  final String? selectedAccountId;
  final ValueChanged<AccountEntity> onSelected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: accounts.map((acc) {
          final bool selected = acc.id == selectedAccountId;
          final Color chipColor = selected
              ? ClayColors.secondaryContainer
              : (isDark
                  ? ClayColors.surfaceContainerDark
                  : ClayColors.surfaceContainerLowest);
          final Color textColor = selected
              ? ClayColors.onSecondaryContainer
              : Theme.of(context).colorScheme.onSurface;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ClayButton(
              onTap: () => onSelected(acc),
              color: chipColor,
              borderRadius: BorderRadius.circular(16.0),
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 8.0,
              ),
              child: Text(
                acc.name,
                style: ClayTypography.labelMd(color: textColor),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _VaultSummaryHeroCard extends StatelessWidget {
  const _VaultSummaryHeroCard({
    required this.segregation,
    required this.currency,
    required this.onSurface,
    required this.mutedText,
  });

  final BalanceSegregationResult segregation;
  final String currency;
  final Color onSurface;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      isHero: true,
      borderRadius: BorderRadius.circular(24.0),
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Safe-to-Spend',
            style: ClayTypography.labelMd(color: mutedText),
          ),
          const SizedBox(height: 4.0),
          Text(
            CurrencyFormatter.formatMinorUnit(
              segregation.safeToSpend.toInt(),
              currency: currency,
            ),
            style: ClayTypography.headlineMd(
              color: segregation.isOverAllocated ? ClayColors.error : onSurface,
            ),
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo Fisik',
                      style: ClayTypography.labelSm(color: mutedText),
                    ),
                    Text(
                      CurrencyFormatter.formatMinorUnit(
                        segregation.physicalBalance.toInt(),
                        currency: currency,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayTypography.labelLg(color: onSurface),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Teralokasi Vault',
                      style: ClayTypography.labelSm(color: mutedText),
                    ),
                    Text(
                      CurrencyFormatter.formatMinorUnit(
                        segregation.totalAllocated.toInt(),
                        currency: currency,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayTypography.labelLg(color: onSurface),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (segregation.isOverAllocated) ...[
            const SizedBox(height: 12.0),
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: ClayColors.errorContainer,
                borderRadius: BorderRadius.circular(14.0),
              ),
              child: Text(
                'Over-Allocated: Total vault melebihi saldo fisik sebesar ${CurrencyFormatter.formatMinorUnit(segregation.deficitAmount.toInt(), currency: currency)}.',
                style: ClayTypography.bodySm(color: ClayColors.onErrorContainer),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VaultTopActionsRow extends StatelessWidget {
  const _VaultTopActionsRow({
    required this.hasAccount,
    required this.onCreateVault,
    required this.onOpenReconcile,
    required this.isDark,
    required this.onSurface,
  });

  final bool hasAccount;
  final VoidCallback onCreateVault;
  final VoidCallback onOpenReconcile;
  final bool isDark;
  final Color onSurface;

  @override
  Widget build(BuildContext context) {
    final Color secondaryBg = isDark
        ? ClayColors.surfaceContainerDark
        : ClayColors.surfaceContainerLowest;

    return Row(
      children: [
        Expanded(
          child: ClayButton(
            onTap: hasAccount ? onCreateVault : null,
            color: ClayColors.tertiaryContainer,
            borderRadius: BorderRadius.circular(18.0),
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            semanticLabel: 'Buat Vault',
            child: Center(
              child: Text(
                '+ Buat Vault',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayTypography.labelMd(color: ClayColors.onTertiary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10.0),
        Expanded(
          child: ClayButton(
            onTap: hasAccount ? onOpenReconcile : null,
            color: secondaryBg,
            borderRadius: BorderRadius.circular(18.0),
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            semanticLabel: 'Audit Saldo Fisik',
            child: Center(
              child: Text(
                'Audit Saldo Fisik',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayTypography.labelMd(color: onSurface),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyVaultsCard extends StatelessWidget {
  const _EmptyVaultsCard({
    required this.hasAccount,
    required this.mutedText,
    required this.onSurface,
  });

  final bool hasAccount;
  final Color mutedText;
  final Color onSurface;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      borderRadius: BorderRadius.circular(24.0),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasAccount
                ? 'Belum ada Virtual Vault di akun ini'
                : 'Belum ada akun aktif',
            style: ClayTypography.headlineSm(color: onSurface),
          ),
          const SizedBox(height: 6.0),
          Text(
            hasAccount
                ? 'Pisahkan dana darurat, pajak, atau target impian agar Safe-to-Spend tetap disiplin.'
                : 'Tambahkan akun terlebih dahulu untuk mulai mengalokasikan dana ke Sinking Funds.',
            style: ClayTypography.bodySm(color: mutedText),
          ),
        ],
      ),
    );
  }
}
