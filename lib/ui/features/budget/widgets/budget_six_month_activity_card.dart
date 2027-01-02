import 'package:duwitku/domain/use_cases/budget_history_calculator.dart';
import 'package:duwitku/domain/use_cases/budget_progress_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/budget/widgets/budget_six_month_banner.dart';
import 'package:duwitku/ui/features/budget/widgets/budget_six_month_row.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Grafik aktivitas anggaran 6 bulan terakhir (realisasi vs batas + sisa/kelebihan).
class BudgetSixMonthActivityCard extends StatefulWidget {
  const BudgetSixMonthActivityCard({
    super.key,
    required this.history,
    this.isLoading = false,
  });

  final List<BudgetMonthlyActivity> history;
  final bool isLoading;

  @override
  State<BudgetSixMonthActivityCard> createState() =>
      _BudgetSixMonthActivityCardState();
}

class _BudgetSixMonthActivityCardState
    extends State<BudgetSixMonthActivityCard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _defaultIndex(widget.history);
  }

  @override
  void didUpdateWidget(covariant BudgetSixMonthActivityCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldAnchor = oldWidget.history.isEmpty
        ? null
        : oldWidget.history.last.month;
    final newAnchor = widget.history.isEmpty ? null : widget.history.last.month;
    if (oldAnchor != newAnchor ||
        _selectedIndex >= widget.history.length ||
        widget.history.isEmpty) {
      _selectedIndex = _defaultIndex(widget.history);
    }
  }

  int _defaultIndex(List<BudgetMonthlyActivity> items) {
    if (items.isEmpty) return 0;
    for (var i = items.length - 1; i >= 0; i--) {
      if (items[i].hasBudget || items[i].spent > 0) return i;
    }
    return items.length - 1;
  }

  double _calculateMaxY(List<BudgetMonthlyActivity> items) {
    var maxVal = 0.0;
    for (final item in items) {
      if (item.totalLimit > maxVal) maxVal = item.totalLimit;
      if (item.spent > maxVal) maxVal = item.spent;
    }
    return maxVal <= 0 ? 10.0 : maxVal * 1.2;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final items = widget.history;

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final safeIndex = _selectedIndex.clamp(0, items.length - 1);
    final selected = items[safeIndex];
    final overBudgetCount = items.where((i) => i.isOverBudget).length;
    final hasAnyBudget = items.any((i) => i.hasBudget);

    final String headerPillText;
    final Color headerPillBg;
    final Color headerPillFg;
    if (!hasAnyBudget) {
      headerPillText = 'Belum ada batas';
      headerPillBg = colors.surfaceMuted;
      headerPillFg = colors.subtleText;
    } else if (overBudgetCount > 0) {
      headerPillText = '$overBudgetCount bulan melebihi';
      headerPillBg = colors.expenseContainer;
      headerPillFg = colors.expense;
    } else {
      headerPillText = 'Semua dalam batas';
      headerPillBg = colors.incomeContainer;
      headerPillFg = colors.income;
    }

    final rangeLabel =
        '${shortMonthLabel(items.first.month)} ${items.first.month.year}'
        ' – '
        '${shortMonthLabel(items.last.month)} ${items.last.month.year}';

    final maxY = _calculateMaxY(items);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: DuwitkuCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Aktivitas 6 Bulan Terakhir',
                        style: AppTypography.sectionTitle(context),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rangeLabel,
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  key: const ValueKey('budget_6m_status_pill'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: headerPillBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    headerPillText,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: headerPillFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            BudgetSixMonthBanner(activity: selected),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 176,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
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
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchCallback: (event, response) {
                      if (!event.isInterestedForInteractions) return;
                      final idx = response?.spot?.touchedBarGroupIndex;
                      if (idx != null &&
                          idx >= 0 &&
                          idx < items.length &&
                          idx != _selectedIndex) {
                        setState(() => _selectedIndex = idx);
                      }
                    },
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => colorScheme.inverseSurface,
                      tooltipPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 6,
                      ),
                      tooltipBorderRadius: BorderRadius.circular(
                        AppSpacing.radiusSm,
                      ),
                      getTooltipItem: (group, _, __, ___) {
                        final item = items[group.x];
                        final spentShort = CurrencyText.formatShort(
                          item.spent,
                          maxDecimals: 2,
                        );
                        final detail = !item.hasBudget
                            ? 'Tanpa anggaran'
                            : item.isOverBudget
                            ? 'Melebihi ${CurrencyText.formatShort(item.remaining.abs(), maxDecimals: 2)}'
                            : 'Sisa ${CurrencyText.formatShort(item.remaining, maxDecimals: 2)}';
                        return BarTooltipItem(
                          '${shortMonthLabel(item.month)}: $spentShort\n$detail',
                          TextStyle(
                            color: colorScheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        );
                      },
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
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= items.length) {
                            return const SizedBox.shrink();
                          }
                          final isSelected = idx == safeIndex;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              shortMonthLabel(items[idx].month),
                              style:
                                  AppTypography.caption(
                                    context,
                                    color: isSelected
                                        ? colorScheme.primary
                                        : colors.subtleText,
                                  ).copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(items.length, (index) {
                    final item = items[index];
                    final rod = _buildRod(context, item, maxY);
                    return BarChartGroupData(x: index, barRods: [rod]);
                  }),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                BudgetSixMonthLegendItem(
                  color: colors.income,
                  label: 'Dalam batas',
                ),
                BudgetSixMonthLegendItem(
                  color: colors.expense,
                  label: 'Melebihi',
                ),
                BudgetSixMonthLegendItem(
                  color: colors.surfaceMuted,
                  label: 'Batas anggaran',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Divider(color: colors.cardBorder, height: 1),
            const SizedBox(height: AppSpacing.sm),
            for (var i = items.length - 1; i >= 0; i--)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: BudgetSixMonthRow(
                  activity: items[i],
                  isSelected: i == safeIndex,
                  onTap: () => setState(() => _selectedIndex = i),
                ),
              ),
          ],
        ),
      ),
    );
  }

  BarChartRodData _buildRod(
    BuildContext context,
    BudgetMonthlyActivity item,
    double maxY,
  ) {
    final colors = context.duwitkuColors;
    const width = 20.0;
    const radius = BorderRadius.vertical(top: Radius.circular(6));

    if (!item.hasBudget) {
      return BarChartRodData(
        toY: item.spent,
        width: width,
        color: colors.subtleText.withValues(alpha: 0.35),
        borderRadius: radius,
      );
    }

    if (item.isOverBudget) {
      return BarChartRodData(
        toY: item.spent,
        width: width,
        borderRadius: radius,
        rodStackItems: [
          BarChartRodStackItem(
            0,
            item.totalLimit,
            colors.expense.withValues(alpha: 0.45),
          ),
          BarChartRodStackItem(item.totalLimit, item.spent, colors.expense),
        ],
      );
    }

    final barColor = item.status == BudgetHealthStatus.warning
        ? colors.warning
        : colors.income;
    return BarChartRodData(
      toY: item.spent,
      width: width,
      color: barColor,
      borderRadius: radius,
      backDrawRodData: BackgroundBarChartRodData(
        show: true,
        toY: item.totalLimit.clamp(0.0, maxY),
        color: colors.surfaceMuted,
      ),
    );
  }
}
