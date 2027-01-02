import 'package:duwitku/domain/use_cases/budget_history_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Banner sorotan bulan terpilih pada kartu aktivitas anggaran 6 bulan terakhir.
class BudgetSixMonthBanner extends StatelessWidget {
  const BudgetSixMonthBanner({super.key, required this.activity});

  final BudgetMonthlyActivity activity;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final monthTitle = DateFormat.yMMMM('id_ID').format(activity.month);
    final spentText = CurrencyText.formatShort(activity.spent, maxDecimals: 2);
    final limitText = CurrencyText.formatShort(
      activity.totalLimit,
      maxDecimals: 2,
    );

    final String statusLabel;
    final String summaryLine;
    final Color accent;
    final Color bg;
    if (!activity.hasBudget) {
      statusLabel = 'Tanpa anggaran';
      summaryLine = 'Pengeluaran tercatat $spentText';
      accent = colors.subtleText;
      bg = colors.surfaceMuted;
    } else if (activity.isOverBudget) {
      statusLabel = 'Melebihi batas';
      summaryLine =
          'Melebihi ${CurrencyText.formatShort(activity.remaining.abs(), maxDecimals: 2)}';
      accent = colors.expense;
      bg = colors.expenseContainer.withValues(alpha: 0.7);
    } else {
      statusLabel = 'Dalam batas';
      summaryLine =
          'Sisa ${CurrencyText.formatShort(activity.remaining, maxDecimals: 2)}';
      accent = colors.income;
      bg = colors.incomeContainer.withValues(alpha: 0.7);
    }

    return Container(
      key: const ValueKey('budget_6m_selected_banner'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                monthTitle,
                style: AppTypography.cardTitle(
                  context,
                ).copyWith(fontSize: 13.5),
              ),
              Text(
                statusLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                activity.hasBudget
                    ? 'Terpakai $spentText / $limitText'
                    : summaryLine,
                style: AppTypography.amount(
                  context,
                  color: colorScheme.onSurface,
                  fontSize: 13,
                ),
              ),
              if (activity.hasBudget)
                Text(
                  '• $summaryLine',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Item legenda warna pada grafik aktivitas anggaran 6 bulan terakhir.
class BudgetSixMonthLegendItem extends StatelessWidget {
  const BudgetSixMonthLegendItem({
    super.key,
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: colors.cardBorder, width: 0.6),
          ),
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
