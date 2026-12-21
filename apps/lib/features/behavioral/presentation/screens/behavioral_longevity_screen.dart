import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_bloc.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_event.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_state.dart';
import 'package:savoryx/features/behavioral/presentation/widgets/cost_per_use_card.dart';
import 'package:savoryx/features/behavioral/presentation/widgets/regret_audit_card.dart';

/// Dedicated screen hosting the 14-Day Regret Audit queue and Cost-per-Use longevity tracker.
class BehavioralLongevityScreen extends StatefulWidget {
  const BehavioralLongevityScreen({
    super.key,
    this.bloc,
  });

  final BehavioralBloc? bloc;

  @override
  State<BehavioralLongevityScreen> createState() =>
      _BehavioralLongevityScreenState();
}

class _BehavioralLongevityScreenState extends State<BehavioralLongevityScreen> {
  BehavioralBloc? _ownedBloc;

  @override
  void initState() {
    super.initState();
    if (widget.bloc == null && getIt.isRegistered<BehavioralBloc>()) {
      _ownedBloc = getIt<BehavioralBloc>()
        ..add(const BehavioralEvent.started());
    }
  }

  @override
  void dispose() {
    final bloc = _ownedBloc;
    if (bloc != null && !bloc.isClosed) {
      bloc.close();
    }
    super.dispose();
  }

  Future<void> _openAddItemDialog(
    BuildContext context,
    BehavioralBloc bloc,
  ) async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogCtx) {
        return AlertDialog(
          title: const Text('Tambah Item Cost-per-Use'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                key: const ValueKey<String>('add_item_name_field'),
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  hintText: 'Contoh: Sepatu Lari',
                ),
              ),
              const SizedBox(height: 12.0),
              TextField(
                key: const ValueKey<String>('add_item_price_field'),
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga Beli (Rp)',
                  hintText: 'Contoh: 1200000',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              key: const ValueKey<String>('add_item_confirm_button'),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final int priceMinor =
          CurrencyFormatter.parseToMinorUnit(priceController.text);
      if (nameController.text.trim().isNotEmpty && priceMinor > 0) {
        bloc.add(
          BehavioralEvent.addItemRequested(
            itemName: nameController.text.trim(),
            purchasePriceMinorUnits: priceMinor,
            purchasedAt: DateTime.now().toUtc(),
          ),
        );
      }
    }

    nameController.dispose();
    priceController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeBloc = widget.bloc ?? _ownedBloc;
    if (activeBloc == null) {
      return const Scaffold(
        body: Center(child: Text('Modul Behavioral belum tersedia.')),
      );
    }

    return BlocProvider<BehavioralBloc>.value(
      value: activeBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Behavioral Longevity',
            style: ClayTypography.headlineSm(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: BlocConsumer<BehavioralBloc, BehavioralState>(
          listenWhen: (prev, curr) {
            final currMsg = curr is BehavioralLoaded ? curr.statusMessage : null;
            final prevMsg = prev is BehavioralLoaded ? prev.statusMessage : null;
            return (currMsg != null && currMsg != prevMsg) ||
                curr is BehavioralFailure;
          },
          listener: (BuildContext context, BehavioralState state) {
            final String? message = switch (state) {
              BehavioralLoaded(:final statusMessage) => statusMessage,
              BehavioralFailure(:final message) => message,
              _ => null,
            };
            if (message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          builder: (BuildContext context, BehavioralState state) {
            return switch (state) {
              BehavioralInitial() || BehavioralLoading() => const Center(
                  child: Text('Memuat data behavioral...'),
                ),
              BehavioralFailure(:final message) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      message,
                      style: ClayTypography.bodyMd(color: ClayColors.error),
                    ),
                  ),
                ),
              BehavioralLoaded(
                :final items,
                :final dueRegretAudits,
                :final auditSummary,
              ) =>
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 40.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ClayCard(
                        borderRadius: BorderRadius.circular(
                          AppConstants.clayCardBorderRadius,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'KEPUASAN PEMBELIAN WANTS',
                                  style: ClayTypography.labelSm(
                                    color: ClayColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  auditSummary.totalAudited == 0
                                      ? 'Belum ada audit'
                                      : '${ChartAngleCalculator.formatBasisPointsPercentage(auditSummary.satisfactionRateBasisPoints)} Puas',
                                  style: ClayTypography.headlineMd(
                                    color: ClayColors.tertiary,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${auditSummary.totalAudited} diaudit',
                              style: ClayTypography.labelMd(
                                color: ClayColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Text(
                        '14-Day Regret Audit (${dueRegretAudits.length} menunggu)',
                        style: ClayTypography.headlineSm(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      if (dueRegretAudits.isEmpty)
                        ClayCard(
                          borderRadius: BorderRadius.circular(
                            AppConstants.clayCardBorderRadius,
                          ),
                          child: Text(
                            'Semua transaksi Wants berusia 14+ hari sudah dievaluasi.',
                            style: ClayTypography.bodyMd(
                              color: ClayColors.onSurfaceVariant,
                            ),
                          ),
                        )
                      else
                        ...dueRegretAudits.map(
                          (due) => Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: RegretAuditCard(
                              dueTransaction: due,
                              onSelectVerdict: (verdict) => activeBloc.add(
                                BehavioralEvent.submitVerdictRequested(
                                  transactionId: due.transactionId,
                                  verdict: verdict,
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 22.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Cost-per-Use Tracker',
                            style: ClayTypography.headlineSm(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          ClayButton(
                            key: const ValueKey<String>(
                              'behavioral_add_item_button',
                            ),
                            color: ClayColors.tertiaryContainer,
                            borderRadius: BorderRadius.circular(14.0),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 8.0,
                            ),
                            onTap: () =>
                                _openAddItemDialog(context, activeBloc),
                            child: Text(
                              '+ Tambah Item',
                              style: ClayTypography.labelSm(
                                color: ClayColors.onTertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10.0),
                      if (items.isEmpty)
                        ClayCard(
                          borderRadius: BorderRadius.circular(
                            AppConstants.clayCardBorderRadius,
                          ),
                          child: Text(
                            'Tambahkan barang bernilai tinggi untuk memantau biaya riil per pemakaian.',
                            style: ClayTypography.bodyMd(
                              color: ClayColors.onSurfaceVariant,
                            ),
                          ),
                        )
                      else
                        ...items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: CostPerUseCard(
                              item: item,
                              onLogUsage: () => activeBloc.add(
                                BehavioralEvent.logUsageRequested(item.id),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            };
          },
        ),
      ),
    );
  }
}
