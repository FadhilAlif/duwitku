import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Kartu progres anggaran per kategori berbasis token Design System v4.1.
class BudgetCategoryCard extends StatelessWidget {
  const BudgetCategoryCard({
    super.key,
    required this.budget,
    required this.spent,
    required this.onTap,
    this.category,
  });

  final Budget budget;
  final Category? category;
  final double spent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final percentage = budget.amountLimit > 0
        ? (spent / budget.amountLimit)
        : 0.0;
    final remaining = budget.amountLimit - spent;

    final Color barColor;
    if (percentage < 0.75) {
      barColor = colors.income;
    } else if (percentage <= 1.0) {
      barColor = colors.warning;
    } else {
      barColor = colors.expense;
    }

    return DuwitkuCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  IconHelper.getIcon(category?.iconName),
                  color: barColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category?.name ?? 'Tanpa Kategori',
                      style: AppTypography.cardTitle(context),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      remaining < 0 ? 'Melebihi anggaran' : 'Dalam batas aman',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${(percentage * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: barColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: LinearProgressIndicator(
              value: percentage.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: colors.surfaceMuted,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _CardMetric(
                  label: 'Terpakai',
                  amount: spent,
                  color: barColor,
                  alignment: CrossAxisAlignment.start,
                ),
              ),
              Expanded(
                child: _CardMetric(
                  label: 'Limit',
                  amount: budget.amountLimit,
                  color: Theme.of(context).colorScheme.onSurface,
                  alignment: CrossAxisAlignment.center,
                ),
              ),
              Expanded(
                child: _CardMetric(
                  label: remaining < 0 ? 'Kurang' : 'Sisa',
                  amount: remaining.abs(),
                  color: remaining < 0
                      ? colors.expense
                      : Theme.of(context).colorScheme.onSurface,
                  alignment: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardMetric extends StatelessWidget {
  const _CardMetric({
    required this.label,
    required this.amount,
    required this.color,
    required this.alignment,
  });

  final String label;
  final double amount;
  final Color color;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: AppTypography.caption(
            context,
            color: colors.subtleText,
          ).copyWith(fontSize: 11),
        ),
        const SizedBox(height: 2),
        CurrencyText(
          amount,
          compact: amount >= 100000000,
          style: AppTypography.amount(context, color: color, fontSize: 12),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
