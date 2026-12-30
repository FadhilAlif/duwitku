import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Diagram donat & distribusi kategori dengan total terpusat di tengah lingkaran.
class SmartOverviewPieChart extends StatefulWidget {
  const SmartOverviewPieChart({
    super.key,
    required this.transactions,
    required this.categories,
  });

  final List<Transaction> transactions;
  final List<Category> categories;

  @override
  State<SmartOverviewPieChart> createState() => _SmartOverviewPieChartState();
}

class _SmartOverviewPieChartState extends State<SmartOverviewPieChart> {
  bool _showByIncome = false;
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final palette = colors.chartPalette;
    final type = _showByIncome
        ? TransactionType.income
        : TransactionType.expense;
    final categoryNames = {for (final c in widget.categories) c.id: c.name};

    final items = AnalyticsCalculator.calculateCategoryBreakdown(
      widget.transactions,
      type: type,
      categoryNames: categoryNames,
    );
    final totalAmount = items.fold<double>(0, (sum, item) => sum + item.amount);
    final touchedItem = (_touchedIndex >= 0 && _touchedIndex < items.length)
        ? items[_touchedIndex]
        : null;

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Row(
              children: [
                for (final option in const [
                  (value: false, label: 'Pengeluaran'),
                  (value: true, label: 'Pemasukan'),
                ])
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() {
                        _showByIncome = option.value;
                        _touchedIndex = -1;
                      }),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _showByIncome == option.value
                              ? colorScheme.primary
                              : colors.surfaceMuted.withAlpha(0),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: Text(
                          option.label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: _showByIncome == option.value
                                    ? colorScheme.onPrimary
                                    : colors.subtleText,
                                fontWeight: _showByIncome == option.value
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(
                child: Text(
                  'Belum ada data kategori pada bulan ini.',
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 210,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      centerSpaceRadius: 62,
                      sectionsSpace: 3,
                      pieTouchData: PieTouchData(
                        touchCallback: (_, response) {
                          setState(() {
                            _touchedIndex =
                                response?.touchedSection?.touchedSectionIndex ??
                                -1;
                          });
                        },
                      ),
                      sections: items.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        final isTouched = index == _touchedIndex;
                        return PieChartSectionData(
                          value: item.amount,
                          color: palette[index % palette.length],
                          radius: isTouched ? 36 : 28,
                          showTitle: false,
                        );
                      }).toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 72),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          touchedItem?.name ?? 'Total',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(
                            context,
                            color: colors.subtleText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        CurrencyText(
                          touchedItem?.amount ?? totalAmount,
                          compact: true,
                          style: AppTypography.amount(context, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: palette[i % palette.length],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        items[i].name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: i == _touchedIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        '${items[i].percentage.toStringAsFixed(0)}%',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    CurrencyText(
                      items[i].amount,
                      style: AppTypography.amount(context),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
