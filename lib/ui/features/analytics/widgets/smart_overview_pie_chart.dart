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

/// Diagram donat & daftar distribusi kategori berbasis `AnalyticsCalculator`.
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

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _showByIncome
                    ? 'Pemasukan per Kategori'
                    : 'Pengeluaran per Kategori',
                style: AppTypography.cardTitle(context),
              ),
              DropdownButton<bool>(
                value: _showByIncome,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: false, child: Text('Pengeluaran')),
                  DropdownMenuItem(value: true, child: Text('Pemasukan')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _showByIncome = value;
                      _touchedIndex = -1;
                    });
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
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
              height: 200,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 48,
                  sectionsSpace: 2,
                  pieTouchData: PieTouchData(
                    touchCallback: (_, response) {
                      setState(() {
                        _touchedIndex =
                            response?.touchedSection?.touchedSectionIndex ?? -1;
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
                      radius: isTouched ? 60 : 52,
                      title: '${item.percentage.toStringAsFixed(0)}%',
                      titleStyle: AppTypography.caption(
                        context,
                        color: colors.onHero,
                      ).copyWith(fontWeight: FontWeight.bold),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ...items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final dotColor = palette[index % palette.length];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        item.name,
                        style: Theme.of(context).textTheme.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${item.percentage.toStringAsFixed(1)}%',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    CurrencyText(
                      item.amount,
                      style: AppTypography.amount(context),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
