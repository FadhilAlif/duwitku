import 'package:duwitku/domain/use_cases/budget_history_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter/material.dart';

/// Satu baris rincian aktivitas anggaran bulanan pada kartu 6 bulan terakhir.
class BudgetSixMonthRow extends StatelessWidget {
  const BudgetSixMonthRow({
    super.key,
    required this.activity,
    required this.isSelected,
    required this.onTap,
  });

  final BudgetMonthlyActivity activity;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    final String pillText;
    final Color pillBg;
    final Color pillFg;
    if (!activity.hasBudget) {
      pillText = 'Tanpa batas';
      pillBg = colors.surfaceMuted;
      pillFg = colors.subtleText;
    } else if (activity.isOverBudget) {
      pillText =
          'Melebihi ${CurrencyText.formatShort(activity.remaining.abs(), maxDecimals: 2)}';
      pillBg = colors.expenseContainer;
      pillFg = colors.expense;
    } else {
      pillText =
          'Sisa ${CurrencyText.formatShort(activity.remaining, maxDecimals: 2)}';
      pillBg = colors.incomeContainer;
      pillFg = colors.income;
    }

    final spentLabel = CurrencyText.formatShort(activity.spent, maxDecimals: 2);
    final limitLabel = CurrencyText.formatShort(
      activity.totalLimit,
      maxDecimals: 2,
    );

    return Material(
      color: isSelected
          ? colorScheme.primaryContainer.withValues(alpha: 0.45)
          : colorScheme.surface.withValues(alpha: 0),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey(
          'budget_6m_row_${activity.month.year}_${activity.month.month}',
        ),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  shortMonthLabel(activity.month),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.hasBudget
                          ? '$spentLabel / $limitLabel'
                          : spentLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.amount(
                        context,
                        color: colorScheme.onSurface,
                        fontSize: 12.5,
                      ),
                    ),
                    if (!activity.hasBudget)
                      Text(
                        'Belum ada anggaran',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ).copyWith(fontSize: 11),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  pillText,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: pillFg,
                    fontWeight: FontWeight.w700,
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
