import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/budget_cycle_mode.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/use_cases/budget_calculator.dart';
import 'package:duwitku/domain/use_cases/budget_history_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/month_selector.dart';
import 'package:duwitku/ui/features/budget/widgets/budget_category_card.dart';
import 'package:duwitku/ui/features/budget/widgets/budget_form_sheet.dart';
import 'package:duwitku/ui/features/budget/widgets/budget_hero_card.dart';
import 'package:duwitku/ui/features/budget/widgets/budget_six_month_activity_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Layar Anggaran bulanan modular v4.1 (tanpa hardcoded color).
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(budgetMonthProvider);
    final monthNotifier = ref.read(budgetMonthProvider.notifier);
    final cycleMode = ref.watch(budgetCycleModeProvider);
    final budgetsAsync = ref.watch(budgetsStreamProvider);
    final transactionsAsync = ref.watch(budgetTransactionsStreamProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final sixMonthBudgetsAsync = ref.watch(budgetSixMonthBudgetsProvider);
    final sixMonthTxAsync = ref.watch(budgetSixMonthTransactionsProvider);

    final now = DateTime.now();
    final daysRemaining = BudgetCalculator.daysRemaining(
      endDate: BudgetCalculator.lastDayOfMonth(selectedMonth),
      today: now,
    );
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;

    final isLoading =
        budgetsAsync.isLoading ||
        transactionsAsync.isLoading ||
        categoriesAsync.isLoading;

    final budgets = isLoading
        ? List.generate(
            3,
            (index) => Budget(
              id: index,
              userId: 'dummy',
              categoryId: 0,
              amountLimit: 1000000,
              startDate: now,
              endDate: now,
            ),
          )
        : budgetsAsync.asData?.value ?? const <Budget>[];
    final transactions = isLoading
        ? const <t.Transaction>[]
        : transactionsAsync.asData?.value ?? const <t.Transaction>[];
    final categories = isLoading
        ? [
            Category(
              id: 0,
              name: 'Loading Category',
              type: CategoryType.expense,
              iconName: 'help_outline',
            ),
          ]
        : categoriesAsync.asData?.value ?? const <Category>[];

    if (cycleMode == BudgetCycleMode.recurringMonthly &&
        isCurrentMonth &&
        !isLoading &&
        !budgetsAsync.hasError &&
        budgets.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!context.mounted) return;
        try {
          final copied = await ref
              .read(budgetRolloverControllerProvider)
              .maybeAutoRollover(month: selectedMonth, now: now);
          if (copied > 0 && context.mounted) {
            ref.invalidate(homeMonthBudgetsProvider);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '$copied anggaran bulan lalu otomatis disalin ke bulan ini.',
                ),
              ),
            );
          }
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyalin anggaran otomatis: $e')),
          );
        }
      });
    }

    // Salin sebelum sort: list milik provider tidak boleh dimutasi di build().
    final sortedBudgets = [...budgets]..sort((a, b) => b.id.compareTo(a.id));
    final categoryMap = {for (final c in categories) c.id: c};
    final totalLimit = sortedBudgets.fold<double>(
      0,
      (sum, b) => sum + b.amountLimit,
    );

    double spentForCategory(int categoryId) => transactions
        .where(
          (trx) =>
              trx.categoryId == categoryId &&
              trx.type == t.TransactionType.expense,
        )
        .fold<double>(0, (sum, trx) => sum + trx.amount);

    final totalSpent = sortedBudgets.fold<double>(
      0,
      (sum, b) => sum + spentForCategory(b.categoryId),
    );

    final sixMonthBudgets =
        sixMonthBudgetsAsync.asData?.value ?? const <Budget>[];
    final sixMonthTransactions =
        sixMonthTxAsync.asData?.value ?? const <t.Transaction>[];
    final sixMonthHistory = BudgetHistoryCalculator.calculateMonthlyActivity(
      anchorMonth: selectedMonth,
      budgets: sixMonthBudgets,
      transactions: sixMonthTransactions,
    );

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(budgetsStreamProvider);
          ref.invalidate(budgetTransactionsStreamProvider);
          ref.invalidate(categoriesStreamProvider);
          ref.invalidate(budgetSixMonthBudgetsProvider);
          ref.invalidate(budgetSixMonthTransactionsProvider);
          await Future<void>.delayed(const Duration(milliseconds: 400));
        },
        child: Skeletonizer(
          enabled: isLoading,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.xl,
            ),
            children: [
              MonthSelector(
                selectedMonth: selectedMonth,
                onPrevious: monthNotifier.previousMonth,
                onNext: monthNotifier.nextMonth,
                subtitle: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.center,
                  children: [
                    if (isCurrentMonth && daysRemaining >= 0)
                      _DaysRemainingPill(daysRemaining: daysRemaining),
                    _CycleModeChip(
                      mode: cycleMode,
                      onTap: () =>
                          GoRouter.maybeOf(context)?.push('/budget_settings'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (sortedBudgets.isEmpty && !isLoading)
                const _EmptyBudgetState()
              else ...[
                BudgetHeroCard(
                  totalLimit: totalLimit,
                  totalSpent: totalSpent,
                  daysRemaining: daysRemaining,
                  isCurrentMonth: isCurrentMonth,
                ),
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Text(
                    'Anggaran per Kategori',
                    style: AppTypography.sectionTitle(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final budget in sortedBudgets)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: BudgetCategoryCard(
                      budget: budget,
                      category: categoryMap[budget.categoryId],
                      spent: spentForCategory(budget.categoryId),
                      onTap: () =>
                          BudgetFormSheet.show(context, budget: budget),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: FilledButton.icon(
                    onPressed: () => BudgetFormSheet.show(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Buat Budget Baru'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              BudgetSixMonthActivityCard(
                history: sixMonthHistory,
                isLoading:
                    sixMonthBudgetsAsync.isLoading || sixMonthTxAsync.isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CycleModeChip extends StatelessWidget {
  const _CycleModeChip({required this.mode, required this.onTap});

  final BudgetCycleMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final isRecurring = mode == BudgetCycleMode.recurringMonthly;

    return InkWell(
      key: const ValueKey('budget_cycle_mode_chip'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRecurring ? Icons.autorenew_rounded : Icons.restart_alt_rounded,
              size: 14,
              color: isRecurring ? colorScheme.primary : colors.subtleText,
            ),
            const SizedBox(width: 6),
            Text(
              mode.shortLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isRecurring ? colorScheme.primary : colors.subtleText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaysRemainingPill extends StatelessWidget {
  const _DaysRemainingPill({required this.daysRemaining});

  final int daysRemaining;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final urgent = daysRemaining <= 5;
    final bg = urgent ? colors.warningContainer : colorScheme.primaryContainer;
    final fg = urgent ? colors.warning : colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            urgent ? Icons.warning_amber_rounded : Icons.schedule_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 6),
          Text(
            daysRemaining == 0
                ? 'Hari terakhir bulan ini!'
                : 'Sisa $daysRemaining hari lagi bulan ini',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBudgetState extends StatelessWidget {
  const _EmptyBudgetState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.donut_large_rounded,
              size: 56,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Belum Ada Budget',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Buat budget pertama Anda untuk memantau pengeluaran lebih rapi.',
            textAlign: TextAlign.center,
            style: AppTypography.caption(context, color: colors.subtleText),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton.icon(
            onPressed: () => BudgetFormSheet.show(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Buat Budget Baru'),
          ),
        ],
      ),
    );
  }
}
