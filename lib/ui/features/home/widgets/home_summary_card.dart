import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/month_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pemilih bulan Beranda berbentuk pill compact. Independen dari filter Transaksi (BR-07).
class HomeMonthSelector extends ConsumerWidget {
  const HomeMonthSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(homeSelectedMonthProvider);
    final notifier = ref.read(homeSelectedMonthProvider.notifier);

    return MonthSelector(
      selectedMonth: selectedMonth,
      onPrevious: notifier.previousMonth,
      onNext: notifier.nextMonth,
    );
  }
}

/// Hero Card Total Aset bergaya Finora Deep Emerald dengan ringkasan masuk/keluar kontras tinggi.
class HomeSummaryCard extends StatelessWidget {
  const HomeSummaryCard({
    super.key,
    required this.totalAssets,
    required this.totalIncome,
    required this.totalExpense,
    required this.percentageChange,
    required this.isVisible,
    required this.onToggleVisibility,
  });

  final double totalAssets;
  final double totalIncome;
  final double totalExpense;
  final double percentageChange;
  final bool isVisible;
  final VoidCallback onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final onHero = colors.onHero;
    final isExpenseUp = percentageChange > 0;
    final deltaLabel =
        '${percentageChange.abs().toStringAsFixed(1)}% vs bln lalu';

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
                top: -36,
                right: -28,
                child: _DecorCircle(
                  size: 132,
                  color: onHero.withValues(alpha: 0.08),
                ),
              ),
              Positioned(
                bottom: -44,
                left: -24,
                child: _DecorCircle(
                  size: 112,
                  color: onHero.withValues(alpha: 0.06),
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
                        Row(
                          children: [
                            Text(
                              'Total Aset',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: onHero.withValues(alpha: 0.85),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            IconButton(
                              tooltip: isVisible
                                  ? 'Sembunyikan saldo'
                                  : 'Tampilkan saldo',
                              icon: Icon(
                                isVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: onHero.withValues(alpha: 0.90),
                                size: 18,
                              ),
                              onPressed: onToggleVisibility,
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.all(4),
                              constraints: const BoxConstraints(),
                            ),
                          ],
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
                              Icon(
                                isExpenseUp
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_down_rounded,
                                color: onHero,
                                size: 13,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                deltaLabel,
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
                    CurrencyText(
                      totalAssets,
                      isVisible: isVisible,
                      style: AppTypography.heroAmount(context, color: onHero),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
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
                            child: _CashflowMiniItem(
                              icon: Icons.arrow_downward_rounded,
                              label: 'Pemasukan',
                              amount: totalIncome,
                              isVisible: isVisible,
                              onHero: onHero,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 32,
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            color: onHero.withValues(alpha: 0.25),
                          ),
                          Expanded(
                            child: _CashflowMiniItem(
                              icon: Icons.arrow_upward_rounded,
                              label: 'Pengeluaran',
                              amount: totalExpense,
                              isVisible: isVisible,
                              onHero: onHero,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _CashflowMiniItem extends StatelessWidget {
  const _CashflowMiniItem({
    required this.icon,
    required this.label,
    required this.amount,
    required this.isVisible,
    required this.onHero,
  });

  final IconData icon;
  final String label;
  final double amount;
  final bool isVisible;
  final Color onHero;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: onHero.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Icon(icon, color: onHero, size: 16),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: onHero.withValues(alpha: 0.85),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 1),
              CurrencyText(
                amount,
                isVisible: isVisible,
                maskedText: '••••••',
                style: AppTypography.amount(
                  context,
                  color: onHero,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
