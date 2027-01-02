import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/use_cases/budget_progress_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Ringkasan anggaran bulanan pada Beranda dengan filler bar, sisa aman harian,
/// pintasan "Lihat semua", dan 3 anggaran yang paling banyak digunakan.
class HomeBudgetSummaryCard extends StatelessWidget {
  const HomeBudgetSummaryCard({
    super.key,
    required this.budgets,
    required this.monthTransactions,
    required this.categoryMap,
    required this.selectedMonth,
    required this.onViewAll,
    this.today,
  });

  final List<Budget> budgets;
  final List<t.Transaction> monthTransactions;
  final Map<int, Category> categoryMap;
  final DateTime selectedMonth;
  final VoidCallback onViewAll;
  final DateTime? today;

  Color _colorForStatus(BuildContext context, BudgetHealthStatus status) {
    final colors = context.duwitkuColors;
    return switch (status) {
      BudgetHealthStatus.safe => colors.income,
      BudgetHealthStatus.warning => colors.warning,
      BudgetHealthStatus.overbudget => colors.expense,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Anggaran', style: AppTypography.sectionTitle(context)),
              TextButton(
                key: const ValueKey('home_budget_view_all'),
                onPressed: onViewAll,
                child: const Text('Lihat semua'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: budgets.isEmpty
              ? DuwitkuCard(
                  onTap: onViewAll,
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Icon(
                          Icons.donut_large_rounded,
                          color: colorScheme.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Belum ada anggaran bulan ini',
                              style: AppTypography.cardTitle(context),
                            ),
                            Text(
                              'Pantau batas pengeluaran agar lebih terkendali.',
                              style: AppTypography.caption(
                                context,
                                color: colors.subtleText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: onViewAll,
                        child: const Text('Buat'),
                      ),
                    ],
                  ),
                )
              : _buildSummaryContent(context),
        ),
      ],
    );
  }

  Widget _buildSummaryContent(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final overall = BudgetProgressCalculator.calculateOverall(
      budgets: budgets,
      transactions: monthTransactions,
    );
    final top3 = BudgetProgressCalculator.topUsedItems(overall.items, limit: 3);
    final dailySafe = BudgetProgressCalculator.dailySafeAllowance(
      remaining: overall.remaining,
      month: selectedMonth,
      today: today ?? DateTime.now(),
    );
    final statusColor = _colorForStatus(context, overall.status);

    final String statusText;
    final Color statusBg;
    final Color statusFg;
    if (overall.remaining < 0) {
      statusText =
          'Melebihi ${CurrencyText.formatShort(overall.remaining.abs())}';
      statusBg = colors.expenseContainer;
      statusFg = colors.expense;
    } else if (dailySafe != null) {
      statusText = 'Sisa ${CurrencyText.formatShort(dailySafe)}/hari';
      statusBg = colors.incomeContainer;
      statusFg = colors.income;
    } else {
      statusText = 'Sisa ${CurrencyText.formatShort(overall.remaining)}';
      statusBg = colors.surfaceMuted;
      statusFg = colors.subtleText;
    }

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: CurrencyText.formatShort(overall.totalSpent),
                        style: AppTypography.amount(
                          context,
                          color: colorScheme.onSurface,
                          fontSize: 16,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(
                        text:
                            ' dari ${CurrencyText.formatShort(overall.totalLimit)}',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${(overall.ratio * 100).round()}%',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              statusText,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: statusFg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _BudgetFillerBar(
            ratio: overall.ratio,
            hasSpent: overall.totalSpent > 0,
            color: statusColor,
            height: 14,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Anggaran Terbanyak Digunakan',
            style: AppTypography.caption(
              context,
              color: colors.subtleText,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < top3.length; i++) ...[
            _TopBudgetItemRow(
              item: top3[i],
              category: categoryMap[top3[i].budget.categoryId],
              color: _colorForStatus(context, top3[i].status),
              onTap: onViewAll,
            ),
            if (i < top3.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _BudgetFillerBar extends StatelessWidget {
  const _BudgetFillerBar({
    required this.ratio,
    required this.hasSpent,
    required this.color,
    required this.height,
  });

  final double ratio;
  final bool hasSpent;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final clamped = ratio.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: Container(
        height: height,
        width: double.infinity,
        color: colors.surfaceMuted,
        child: LayoutBuilder(
          builder: (context, constraints) {
            var fillWidth = constraints.maxWidth * clamped;
            if (hasSpent && fillWidth < 6) {
              fillWidth = 6;
            }
            return Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                height: height,
                width: fillWidth,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.72)],
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBudgetItemRow extends StatelessWidget {
  const _TopBudgetItemRow({
    required this.item,
    required this.category,
    required this.color,
    required this.onTap,
  });

  final BudgetItemProgress item;
  final Category? category;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final name = category?.name ?? 'Tanpa Kategori';

    return InkWell(
      key: ValueKey('home_budget_top_item_${item.budget.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(
                IconHelper.getIcon(category?.iconName),
                color: color,
                size: 18,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${CurrencyText.formatShort(item.spent)} / ${CurrencyText.formatShort(item.budget.amountLimit)}',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  _BudgetFillerBar(
                    ratio: item.ratio,
                    hasSpent: item.spent > 0,
                    color: color,
                    height: 6,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
