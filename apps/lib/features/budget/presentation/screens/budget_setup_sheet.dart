import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_bloc.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_event.dart';
import 'package:savoryx/features/category/domain/entities/category_entity.dart';
import 'package:savoryx/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:uuid/uuid.dart';

/// Claymorphism bottom sheet for creating or editing a monthly category budget
/// and triggering prior-period surplus/deficit rollover via [BudgetBloc].
class BudgetSetupSheet extends StatefulWidget {
  const BudgetSetupSheet({
    super.key,
    required this.period,
    this.budgetBloc,
    this.getCategoriesUseCase,
    this.existingBudgets = const [],
  });

  final String period;
  final BudgetBloc? budgetBloc;
  final GetCategoriesUseCase? getCategoriesUseCase;
  final List<BudgetEntity> existingBudgets;

  static Future<void> show(
    BuildContext context, {
    required String period,
    BudgetBloc? budgetBloc,
    GetCategoriesUseCase? getCategoriesUseCase,
    List<BudgetEntity> existingBudgets = const [],
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BudgetSetupSheet(
        period: period,
        budgetBloc: budgetBloc,
        getCategoriesUseCase: getCategoriesUseCase,
        existingBudgets: existingBudgets,
      ),
    );
  }

  @override
  State<BudgetSetupSheet> createState() => _BudgetSetupSheetState();
}

class _BudgetSetupSheetState extends State<BudgetSetupSheet> {
  static const Uuid _uuid = Uuid();
  static const List<int> _quickPresets = [500000, 1500000, 3000000, 5000000];

  final TextEditingController _amountController =
      TextEditingController(text: '3000000');
  final TextEditingController _capController = TextEditingController();

  List<CategoryEntity> _categories = const [];
  String? _selectedCategoryId;
  String? _errorText;
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCategories());
  }

  Future<void> _loadCategories() async {
    final getCategories = widget.getCategoriesUseCase ??
        (getIt.isRegistered<GetCategoriesUseCase>()
            ? getIt<GetCategoriesUseCase>()
            : null);

    if (getCategories == null) {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
      return;
    }

    try {
      final cats = await getCategories();
      if (!mounted) return;
      final active = cats.where((c) => !c.isDeleted).toList();
      final String? initialId = active.isNotEmpty ? active.first.id : null;
      setState(() {
        _categories = active;
        _selectedCategoryId = initialId;
        _isLoadingCategories = false;
      });
      if (initialId != null) {
        _syncAmountForCategory(initialId);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingCategories = false);
      }
    }
  }

  void _syncAmountForCategory(String categoryId) {
    final existing = widget.existingBudgets
        .where((b) => b.categoryId == categoryId)
        .firstOrNull;
    if (existing != null) {
      _amountController.text = existing.allocatedAmount.toString();
    }
  }

  BudgetBloc? _resolveBloc(BuildContext context) {
    if (widget.budgetBloc != null) return widget.budgetBloc;
    if (getIt.isRegistered<BudgetBloc>()) return getIt<BudgetBloc>();
    return null;
  }

  void _onSaveBudget(BuildContext context) {
    final categoryId = _selectedCategoryId;
    if (categoryId == null || categoryId.trim().isEmpty) {
      setState(() => _errorText = 'Pilih kategori anggaran terlebih dahulu.');
      return;
    }

    final BigInt? amount = BigInt.tryParse(_amountController.text.trim());
    if (amount == null || amount <= BigInt.zero) {
      setState(
        () => _errorText = 'Nominal anggaran harus lebih besar dari 0.',
      );
      return;
    }

    final existing = widget.existingBudgets
        .where((b) => b.categoryId == categoryId)
        .firstOrNull;
    final now = DateTime.now().toUtc();

    final entity = BudgetEntity(
      id: existing?.id ?? _uuid.v7(),
      categoryId: categoryId,
      period: widget.period,
      allocatedAmount: amount,
      spentAmount: existing?.spentAmount ?? BigInt.zero,
      rolloverAmount: existing?.rolloverAmount ?? BigInt.zero,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final bloc = _resolveBloc(context);
    if (bloc == null) {
      setState(() => _errorText = 'BudgetBloc belum terdaftar.');
      return;
    }

    unawaited(HapticFeedback.mediumImpact());
    bloc.add(BudgetEvent.upsertRequested(entity));
    Navigator.of(context).pop();
  }

  void _onApplyRollover(BuildContext context) {
    final bloc = _resolveBloc(context);
    if (bloc == null) {
      setState(() => _errorText = 'BudgetBloc belum terdaftar.');
      return;
    }

    final capRaw = _capController.text.trim();
    final BigInt? maxCap = capRaw.isEmpty ? null : BigInt.tryParse(capRaw);
    if (capRaw.isNotEmpty && (maxCap == null || maxCap < BigInt.zero)) {
      setState(() => _errorText = 'Batas maksimal surplus rollover tidak valid.');
      return;
    }

    unawaited(HapticFeedback.selectionClick());
    bloc.add(
      BudgetEvent.applyRolloverRequested(
        targetPeriod: widget.period,
        maxSurplusCarryForward: maxCap,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _capController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final Color inputFill = isDark
        ? ClayColors.surfaceContainerDarkLowest
        : ClayColors.surfaceContainerLowest;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? ClayColors.surfaceDark : ClayColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32.0)),
        boxShadow: ClayShadows.elevated(isDark: isDark, scale: 1.2),
      ),
      padding: EdgeInsets.only(
        top: 14.0,
        left: 20.0,
        right: 20.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18.0,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44.0,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: isDark
                        ? ClayColors.surfaceContainerDarkHigh
                        : ClayColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                'Atur Anggaran Bulanan',
                style: ClayTypography.headlineSm(color: onSurface),
              ),
              Text(
                'Periode ${widget.period}',
                style: ClayTypography.bodySm(color: mutedText),
              ),
              const SizedBox(height: 14.0),
              Text(
                'Pilih Kategori',
                style: ClayTypography.labelMd(color: mutedText),
              ),
              const SizedBox(height: 8.0),
              if (_isLoadingCategories)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: LinearProgressIndicator(),
                )
              else if (_categories.isEmpty)
                Text(
                  'Belum ada kategori tersedia.',
                  style: ClayTypography.bodySm(color: mutedText),
                )
              else
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _categories.map((cat) {
                    final selected = cat.id == _selectedCategoryId;
                    return GestureDetector(
                      key: Key('budget_category_chip_${cat.id}'),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedCategoryId = cat.id;
                          _errorText = null;
                        });
                        _syncAmountForCategory(cat.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? ClayColors.tertiaryAccent
                                  .withOpacity(isDark ? 0.28 : 0.18)
                              : inputFill,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: selected
                                ? ClayColors.tertiaryAccent
                                : Colors.transparent,
                            width: 1.5,
                          ),
                          boxShadow:
                              ClayShadows.elevated(isDark: isDark, scale: 0.35),
                        ),
                        child: Text(
                          cat.name,
                          style: ClayTypography.labelSm(color: onSurface),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 14.0),
              TextField(
                key: const Key('budget_amount_field'),
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: ClayTypography.bodyMd(color: onSurface),
                decoration: InputDecoration(
                  labelText: 'Batas Anggaran Bulanan (IDR)',
                  labelStyle: ClayTypography.bodyMd(color: mutedText),
                  filled: true,
                  fillColor: inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.0),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
              ),
              const SizedBox(height: 10.0),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: _quickPresets.map((preset) {
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _amountController.text = preset.toString();
                        _errorText = null;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 6.0,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? ClayColors.surfaceContainerDarkHigh
                            : ClayColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        CurrencyFormatter.formatCompactRupiah(
                          preset,
                          prefix: 'Rp ',
                        ),
                        style: ClayTypography.labelSm(color: onSurface),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12.0),
              TextField(
                key: const Key('budget_rollover_cap_field'),
                controller: _capController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: ClayTypography.bodyMd(color: onSurface),
                decoration: InputDecoration(
                  labelText: 'Batas Maks Surplus Rollover (Opsional)',
                  hintText: 'Kosongkan untuk tanpa batas',
                  labelStyle: ClayTypography.bodyMd(color: mutedText),
                  hintStyle: ClayTypography.bodySm(color: mutedText),
                  filled: true,
                  fillColor: inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.0),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 10.0),
                Text(
                  _errorText ?? '',
                  style: ClayTypography.bodySm(color: ClayColors.error),
                ),
              ],
              const SizedBox(height: 16.0),
              ClayButton(
                key: const Key('budget_save_button'),
                width: double.infinity,
                height: 50.0,
                color: ClayColors.tertiaryAccent,
                borderRadius: BorderRadius.circular(25.0),
                semanticLabel: 'Simpan Anggaran',
                onTap: () => _onSaveBudget(context),
                child: Center(
                  child: Text(
                    'Simpan Anggaran',
                    style: ClayTypography.headlineSm(color: ClayColors.onPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
              ClayButton(
                key: const Key('budget_apply_rollover_button'),
                width: double.infinity,
                height: 48.0,
                color: isDark
                    ? ClayColors.surfaceContainerDark
                    : ClayColors.secondaryContainer,
                borderRadius: BorderRadius.circular(24.0),
                semanticLabel: 'Terapkan Rollover Bulan Lalu',
                onTap: () => _onApplyRollover(context),
                child: Center(
                  child: Text(
                    'Terapkan Rollover Bulan Lalu',
                    style: ClayTypography.labelLg(
                      color: isDark
                          ? ClayColors.secondaryFixed
                          : ClayColors.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
