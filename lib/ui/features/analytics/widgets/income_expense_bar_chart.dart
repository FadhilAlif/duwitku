import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Grafik batang tren pemasukan vs pengeluaran (harian atau mingguan).
class IncomeExpenseBarChart extends StatelessWidget {
  const IncomeExpenseBarChart({
    super.key,
    required this.transactions,
    required this.granularity,
    required this.selectedMonth,
  });

  final List<Transaction> transactions;
  final AnalyticsGranularity granularity;
  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final colorScheme = Theme.of(context).colorScheme;
    final points = AnalyticsCalculator.calculateTrendPoints(
      transactions,
      granularity: granularity,
      selectedMonth: selectedMonth,
    );

    if (points.isEmpty) {
      return DuwitkuCard(
        child: SizedBox(
          height: 220,
          child: Center(
            child: Text(
              'Belum ada transaksi pada bulan ini.',
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
          ),
        ),
      );
    }

    final maxVal = points.fold<double>(0.0, (prev, point) {
      final localMax = point.income > point.expense
          ? point.income
          : point.expense;
      return localMax > prev ? localMax : prev;
    });
    final maxY = maxVal <= 0 ? 10.0 : maxVal * 1.2;

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LegendDot(color: colors.income, label: 'Pemasukan'),
              const SizedBox(width: AppSpacing.lg),
              _LegendDot(color: colors.expense, label: 'Pengeluaran'),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 230,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => colorScheme.inverseSurface,
                    tooltipPadding: const EdgeInsets.all(AppSpacing.sm),
                    getTooltipItem: (_, __, rod, ___) => BarTooltipItem(
                      CurrencyText.format(rod.toY),
                      TextStyle(
                        color: colorScheme.onInverseSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        final date = points[idx].date;
                        final label = granularity == AnalyticsGranularity.daily
                            ? DateFormat('d').format(date)
                            : 'M${AnalyticsCalculator.weekOfMonth(date)}';
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            label,
                            style: AppTypography.caption(
                              context,
                              color: colors.subtleText,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: points.asMap().entries.map((entry) {
                  final point = entry.value;
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: point.income,
                        color: colors.income,
                        width: 8,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppSpacing.xs),
                        ),
                      ),
                      BarChartRodData(
                        toY: point.expense,
                        color: colors.expense,
                        width: 8,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppSpacing.xs),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Text(
          label,
          style: AppTypography.caption(
            context,
            color: context.duwitkuColors.subtleText,
          ),
        ),
      ],
    );
  }
}
