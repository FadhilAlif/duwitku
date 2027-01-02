import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/category_icon_badge.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Bottom sheet filter transaksi dengan kategori dikelompokkan berdasarkan tipe
/// (mencegah duplikasi visual kategori bernama sama seperti "Duwitku Bot").
class TransactionFilterSheet extends ConsumerStatefulWidget {
  const TransactionFilterSheet({super.key});

  @override
  ConsumerState<TransactionFilterSheet> createState() =>
      _TransactionFilterSheetState();
}

class _TransactionFilterSheetState
    extends ConsumerState<TransactionFilterSheet> {
  late DateTimeRange _dateRange;
  List<int> _selectedCategoryIds = [];
  RangeValues? _amountRange;
  List<TransactionType> _selectedTypes = [];

  @override
  void initState() {
    super.initState();
    final filterState = ref.read(transactionFilterProvider);
    _dateRange = filterState.dateRange;
    _selectedCategoryIds = List.from(filterState.selectedCategoryIds);
    _amountRange = filterState.amountRange;
    _selectedTypes = List.from(filterState.selectedTypes);
  }

  void _toggleCategory(int id, bool selected) {
    setState(() {
      if (selected) {
        _selectedCategoryIds.add(id);
      } else {
        _selectedCategoryIds.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final maxAmountAsync = ref.watch(maxTransactionAmountProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      height: MediaQuery.of(context).size.height * 0.85,
      child: SafeArea(
        top: false,
        child: Column(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Transaksi',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                TextButton(
                  onPressed: () {
                    ref.read(transactionFilterProvider.notifier).reset();
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView(
                children: [
                  const _SectionTitle('Tanggal'),
                  DuwitkuCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    color: colors.surfaceMuted,
                    onTap: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        initialDateRange: _dateRange,
                      );
                      if (picked != null && mounted) {
                        setState(() => _dateRange = picked);
                      }
                    },
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            '${DateFormat('dd MMM yyyy').format(_dateRange.start)} - ${DateFormat('dd MMM yyyy').format(_dateRange.end)}',
                            style: AppTypography.cardTitle(context),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.subtleText,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Tipe Transaksi'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: TransactionType.values.map((type) {
                      final isSelected = _selectedTypes.contains(type);
                      return FilterChip(
                        label: Text(
                          type == TransactionType.income
                              ? 'Pemasukan'
                              : 'Pengeluaran',
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedTypes.add(type);
                            } else {
                              _selectedTypes.remove(type);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Kategori'),
                  categoriesAsync.when(
                    data: (categories) {
                      final expenseCats = categories
                          .where((c) => c.type == CategoryType.expense)
                          .toList();
                      final incomeCats = categories
                          .where((c) => c.type == CategoryType.income)
                          .toList();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (expenseCats.isNotEmpty) ...[
                            _CategoryGroupLabel(
                              label: 'Pengeluaran',
                              color: colors.expense,
                            ),
                            _CategoryChipWrap(
                              categories: expenseCats,
                              selectedIds: _selectedCategoryIds,
                              onToggle: _toggleCategory,
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          if (incomeCats.isNotEmpty) ...[
                            _CategoryGroupLabel(
                              label: 'Pemasukan',
                              color: colors.income,
                            ),
                            _CategoryChipWrap(
                              categories: incomeCats,
                              selectedIds: _selectedCategoryIds,
                              onToggle: _toggleCategory,
                            ),
                          ],
                        ],
                      );
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (_, __) => const Text('Gagal memuat kategori'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _SectionTitle('Rentang Jumlah'),
                      if (_amountRange != null)
                        TextButton(
                          onPressed: () => setState(() => _amountRange = null),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Reset Rentang'),
                        ),
                    ],
                  ),
                  maxAmountAsync.when(
                    data: (maxData) {
                      final maxAmount = maxData > 0 ? maxData : 10000000.0;
                      var start = _amountRange?.start ?? 0;
                      var end = _amountRange?.end ?? maxAmount;
                      if (end > maxAmount) end = maxAmount;
                      if (start > end) start = 0;
                      final currentRange = RangeValues(start, end);

                      return Column(
                        children: [
                          RangeSlider(
                            values: currentRange,
                            min: 0,
                            max: maxAmount,
                            divisions: 100,
                            labels: RangeLabels(
                              CurrencyText.format(
                                currentRange.start,
                                compact: true,
                              ),
                              CurrencyText.format(
                                currentRange.end,
                                compact: true,
                              ),
                            ),
                            onChanged: (values) {
                              setState(() {
                                if (values.start <= 0 &&
                                    values.end >= maxAmount) {
                                  _amountRange = null;
                                } else {
                                  _amountRange = values;
                                }
                              });
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CurrencyText(
                                currentRange.start,
                                style: AppTypography.amount(
                                  context,
                                  color: colors.subtleText,
                                  fontSize: 13,
                                ),
                              ),
                              CurrencyText(
                                currentRange.end,
                                style: AppTypography.amount(
                                  context,
                                  color: colors.subtleText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Text('Error: $err'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final notifier = ref.read(transactionFilterProvider.notifier);
                  notifier.setDateRange(_dateRange);
                  notifier.setCategoryIds(_selectedCategoryIds);
                  notifier.setAmountRange(_amountRange);
                  notifier.setTypes(_selectedTypes);
                  Navigator.pop(context);
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('Terapkan Filter'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(title, style: AppTypography.sectionTitle(context)),
    );
  }
}

class _CategoryGroupLabel extends StatelessWidget {
  const _CategoryGroupLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CategoryChipWrap extends StatelessWidget {
  const _CategoryChipWrap({
    required this.categories,
    required this.selectedIds,
    required this.onToggle,
  });

  final List<Category> categories;
  final List<int> selectedIds;
  final void Function(int id, bool selected) onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: categories.map((category) {
        return FilterChip(
          avatar: CategoryIconBadge.chipAvatar(
            iconName: category.iconName,
            categoryName: category.name,
          ),
          label: Text(category.name),
          selected: selectedIds.contains(category.id),
          onSelected: (selected) => onToggle(category.id, selected),
        );
      }).toList(),
    );
  }
}
