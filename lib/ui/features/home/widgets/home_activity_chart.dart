import 'package:duwitku/domain/use_cases/daily_summary_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Grafik batang aktivitas 7 hari terakhir (lintas batas bulan) bergaya kapsul.
class HomeActivityChart extends StatelessWidget {
  const HomeActivityChart({super.key, required this.dailySummary});

  final List<DailySummary> dailySummary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final lastIndex = dailySummary.length - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: DuwitkuCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Aktivitas 7 Hari',
                  style: AppTypography.sectionTitle(context),
                ),
                Row(
                  children: [
                    _LegendDot(color: colors.income, label: 'Masuk'),
                    const SizedBox(width: AppSpacing.md),
                    _LegendDot(color: colors.expense, label: 'Keluar'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 150,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _calculateMaxY(dailySummary),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => colorScheme.inverseSurface,
                      tooltipPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 6,
                      ),
                      tooltipMargin: AppSpacing.sm,
                      tooltipBorderRadius: BorderRadius.circular(
                        AppSpacing.radiusSm,
                      ),
                      getTooltipItem: (_, __, rod, ___) => BarTooltipItem(
                        CurrencyText.format(rod.toY),
                        TextStyle(
                          color: colorScheme.onInverseSurface,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 26,
                        getTitlesWidget: (double value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= dailySummary.length) {
                            return const SizedBox.shrink();
                          }
                          final isToday = idx == lastIndex;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              shortDayLabel(dailySummary[idx].day),
                              style:
                                  AppTypography.caption(
                                    context,
                                    color: isToday
                                        ? colorScheme.primary
                                        : colors.subtleText,
                                  ).copyWith(
                                    fontWeight: isToday
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: colors.cardBorder,
                      strokeWidth: 1,
                      dashArray: const [4, 4],
                    ),
                  ),
                  barGroups: dailySummary.asMap().entries.map((entry) {
                    final summary = entry.value;
                    return BarChartGroupData(
                      x: entry.key,
                      barsSpace: 3,
                      barRods: [
                        BarChartRodData(
                          toY: summary.income,
                          color: colors.income,
                          width: 9,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        BarChartRodData(
                          toY: summary.expense,
                          color: colors.expense,
                          width: 9,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateMaxY(List<DailySummary> summaries) {
    if (summaries.isEmpty) return 10;
    final maxIncome = summaries
        .map((s) => s.income)
        .reduce((a, b) => a > b ? a : b);
    final maxExpense = summaries
        .map((s) => s.expense)
        .reduce((a, b) => a > b ? a : b);
    final maxVal = maxIncome > maxExpense ? maxIncome : maxExpense;
    return maxVal <= 0 ? 10 : maxVal * 1.25;
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.caption(context, color: colors.subtleText),
        ),
      ],
    );
  }
}
