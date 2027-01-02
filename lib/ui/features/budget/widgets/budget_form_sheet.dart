import 'package:collection/collection.dart';
import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/category_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Modal form tambah / ubah / hapus anggaran dengan preset nominal & guard BR-11/BR-12.
class BudgetFormSheet extends ConsumerStatefulWidget {
  const BudgetFormSheet({super.key, this.budget});

  final Budget? budget;

  static Future<void> show(BuildContext context, {Budget? budget}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: BudgetFormSheet(budget: budget),
      ),
    );
  }

  @override
  ConsumerState<BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<BudgetFormSheet> {
  static const _presets = <({String label, int amount})>[
    (label: 'Rp 250rb', amount: 250000),
    (label: 'Rp 500rb', amount: 500000),
    (label: 'Rp 1jt', amount: 1000000),
    (label: 'Rp 2jt', amount: 2000000),
  ];

  final _formKey = GlobalKey<FormState>();
  Category? _selectedCategory;
  late final TextEditingController _amountController;
  bool _isEditMode = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.budget != null;
    _amountController = TextEditingController(
      text: _isEditMode
          ? NumberFormat.decimalPattern(
              'id_ID',
            ).format(widget.budget!.amountLimit.round())
          : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _applyPreset(int amount) {
    final formatted = NumberFormat.decimalPattern('id_ID').format(amount);
    _amountController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return; // BR-11
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori terlebih dahulu.')),
      );
      return;
    }

    final amount =
        double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Batas anggaran harus lebih dari nol.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final repo = ref.read(budgetRepositoryProvider);
    final selectedMonth = ref.read(budgetMonthProvider);

    try {
      if (_isEditMode) {
        await repo.updateBudget(
          Budget(
            id: widget.budget!.id,
            userId: widget.budget!.userId,
            categoryId: _selectedCategory!.id,
            amountLimit: amount,
            startDate: widget.budget!.startDate,
            endDate: widget.budget!.endDate,
          ),
        );
      } else {
        await repo.createBudget(
          Budget(
            id: 0,
            userId: '',
            categoryId: _selectedCategory!.id,
            amountLimit: amount,
            startDate: DateTime(selectedMonth.year, selectedMonth.month, 1),
            endDate: DateTime(selectedMonth.year, selectedMonth.month + 1, 0),
          ),
        );
      }
      ref.invalidate(budgetsStreamProvider);
      ref.invalidate(budgetSixMonthBudgetsProvider);
      ref.invalidate(homeMonthBudgetsProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan budget: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _delete() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Anggaran'),
        content: Text(
          _selectedCategory == null
              ? 'Apakah Anda yakin ingin menghapus anggaran ini?'
              : 'Hapus anggaran kategori "${_selectedCategory!.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isLoading = true);

    try {
      await ref.read(budgetRepositoryProvider).deleteBudget(widget.budget!.id);
      ref.invalidate(budgetsStreamProvider);
      ref.invalidate(budgetSixMonthBudgetsProvider);
      ref.invalidate(homeMonthBudgetsProvider);
      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus anggaran: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final budgetsAsync = ref.watch(budgetsStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _isEditMode ? 'Ubah Anggaran' : 'Anggaran Baru',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.lg),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  categoriesAsync.when(
                    data: (categories) => budgetsAsync.when(
                      data: (budgets) {
                        if (_isEditMode && _selectedCategory == null) {
                          final initial = categories.firstWhereOrNull(
                            (c) => c.id == widget.budget!.categoryId,
                          );
                          if (initial != null) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (!mounted || _selectedCategory != null) return;
                              setState(() => _selectedCategory = initial);
                            });
                          }
                        }

                        final budgetedIds = budgets
                            .map((b) => b.categoryId)
                            .toSet();
                        final available = categories.where((c) {
                          if (_isEditMode &&
                              c.id == widget.budget!.categoryId) {
                            return true;
                          }
                          return !budgetedIds.contains(c.id) &&
                              c.type == CategoryType.expense;
                        }).toList();

                        return DropdownButtonFormField<Category>(
                          initialValue: _selectedCategory,
                          hint: const Text('Pilih Kategori'),
                          isExpanded: true,
                          dropdownColor: colors.surfaceElevated,
                          items: available
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Row(
                                    children: [
                                      CategoryIconBadge(
                                        iconName: c.iconName,
                                        categoryName: c.name,
                                        size: 24,
                                        showShadow: false,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          c.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: _isEditMode
                              ? null
                              : (cat) =>
                                    setState(() => _selectedCategory = cat),
                          validator: (v) =>
                              v == null ? 'Kategori wajib diisi' : null,
                          decoration: const InputDecoration(
                            labelText: 'Kategori Pengeluaran',
                          ),
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const Text('Gagal memuat budget.'),
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Text('Gagal memuat kategori.'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      CurrencyInputFormatter(
                        thousandSeparator: ThousandSeparator.Period,
                        mantissaLength: 0,
                      ),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Limit',
                      prefixText: 'Rp ',
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(
                        (v ?? '').replaceAll('.', ''),
                      );
                      if (parsed == null || parsed <= 0) {
                        return 'Jumlah tidak boleh nol';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < _presets.length; i++) ...[
                          ActionChip(
                            label: Text(_presets[i].label),
                            backgroundColor: colors.surfaceMuted,
                            side: BorderSide(color: colors.cardBorder),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _applyPreset(_presets[i].amount),
                          ),
                          if (i < _presets.length - 1)
                            const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Row(
                children: [
                  if (_isEditMode)
                    TextButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Hapus'),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.error,
                      ),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(onPressed: _submit, child: const Text('Simpan')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
