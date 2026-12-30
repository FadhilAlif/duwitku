import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter/material.dart';

/// Hero Card ringkasan anggaran bulanan Deep Emerald dengan indikator batas aman harian.
class BudgetHeroCard extends StatelessWidget {
  const BudgetHeroCard({
    super.key,
    required this.totalLimit,
    required this.totalSpent,
    required this.daysRemaining,
    required this.isCurrentMonth,
  });

  final double totalLimit;
  final double totalSpent;
  final int daysRemaining;
  final bool isCurrentMonth;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final onHero = colors.onHero;
    final percentage = totalLimit > 0 ? (totalSpent / totalLimit) : 0.0;
    final remaining = totalLimit - totalSpent;

    final statusLabel = percentage < 0.75
        ? 'Aman'
        : percentage <= 1.0
        ? 'Waspada'
        : 'Overbudget!';
    final statusIcon = percentage < 0.75
        ? Icons.check_circle_rounded
        : percentage <= 1.0
        ? Icons.warning_amber_rounded
        : Icons.error_rounded;

    final showDailyTip = isCurrentMonth && daysRemaining > 0 && remaining > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors.heroGradientStart, colors.heroGradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -32,
                right: -24,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onHero.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg + 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Anggaran Bulan Ini',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: onHero.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: onHero.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 13, color: onHero),
                              const SizedBox(width: 4),
                              Text(
                                statusLabel,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: onHero,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: CurrencyText(
                            totalLimit,
                            style: AppTypography.heroAmount(
                              context,
                              color: onHero,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: onHero.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Text(
                            '${(percentage * 100).toStringAsFixed(0)}% terpakai',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: onHero,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      child: LinearProgressIndicator(
                        value: percentage.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: onHero.withValues(alpha: 0.24),
                        valueColor: AlwaysStoppedAnimation<Color>(onHero),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm + 2,
                      ),
                      decoration: BoxDecoration(
                        color: onHero.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusLg,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniMetric(
                              label: 'Terpakai',
                              amount: totalSpent,
                              color: onHero,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: onHero.withValues(alpha: 0.25),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _MiniMetric(
                              label: remaining < 0 ? 'Melebihi' : 'Sisa',
                              amount: remaining.abs(),
                              color: onHero,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (showDailyTip) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 14,
                            color: onHero.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Batas aman harian: ${CurrencyText.format(remaining / daysRemaining)} / hari',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: onHero.withValues(alpha: 0.90),
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: 0.82),
          ),
        ),
        const SizedBox(height: 1),
        CurrencyText(
          amount,
          style: AppTypography.amount(context, color: color, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
