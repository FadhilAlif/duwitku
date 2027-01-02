import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/use_cases/daily_summary_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/analytics/widgets/smart_overview_pie_chart.dart';
import 'package:duwitku/ui/features/home/widgets/home_activity_chart.dart';
import 'package:duwitku/ui/features/home/widgets/home_budget_summary_card.dart';
import 'package:duwitku/ui/features/home/widgets/home_quick_actions.dart';
import 'package:duwitku/ui/features/home/widgets/home_recent_transactions.dart';
import 'package:duwitku/ui/features/home/widgets/home_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _refreshAll(WidgetRef ref) {
    ref.invalidate(homeMonthTransactionsProvider);
    ref.invalidate(homeMonthBudgetsProvider);
    ref.invalidate(homePreviousMonthTransactionsProvider);
    ref.invalidate(homeLast7DaysTransactionsProvider);
    ref.invalidate(homeRecentTransactionsProvider);
    ref.invalidate(categoriesStreamProvider);
    ref.invalidate(walletsStreamProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(homeSelectedMonthProvider);
    final monthAsync = ref.watch(homeMonthTransactionsProvider);
    final budgetsAsync = ref.watch(homeMonthBudgetsProvider);
    final previousAsync = ref.watch(homePreviousMonthTransactionsProvider);
    final last7Async = ref.watch(homeLast7DaysTransactionsProvider);
    final recentAsync = ref.watch(homeRecentTransactionsProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);
    final totalAssetsAsync = ref.watch(totalAssetsProvider);
    final isBalanceVisible = ref.watch(isBalanceVisibleProvider);

    final all = [
      monthAsync,
      budgetsAsync,
      previousAsync,
      last7Async,
      recentAsync,
      categoriesAsync,
      walletsAsync,
      totalAssetsAsync,
    ];
    final firstError = all.where((a) => a.hasError).firstOrNull;
    final isLoading = all.any((a) => a.isLoading && !a.hasValue);

    final Widget content;
    if (firstError != null && !isLoading) {
      content = _HomeErrorState(
        message: 'Gagal memuat data beranda.',
        onRetry: () => _refreshAll(ref),
      );
    } else {
      final categories = categoriesAsync.asData?.value ?? const <Category>[];
      final wallets = walletsAsync.asData?.value ?? const <Wallet>[];
      final budgets = budgetsAsync.asData?.value ?? const <Budget>[];
      final monthTransactions =
          monthAsync.asData?.value ?? const <t.Transaction>[];
      final previousTransactions =
          previousAsync.asData?.value ?? const <t.Transaction>[];
      final last7 = last7Async.asData?.value ?? const <t.Transaction>[];
      final rawRecent = isLoading
          ? _dummyTransactions()
          : (recentAsync.asData?.value ?? const <t.Transaction>[]);
      final recent = rawRecent.take(kHomeRecentTransactionsLimit).toList();

      content = Skeletonizer(
        enabled: isLoading,
        child: RefreshIndicator(
          onRefresh: () async {
            _refreshAll(ref);
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: _HomeContent(
            selectedMonth: selectedMonth,
            monthTransactions: monthTransactions,
            budgets: budgets,
            categories: categories,
            previousTransactions: previousTransactions,
            last7DaysTransactions: last7,
            recentTransactions: recent,
            categoryMap: {for (final c in categories) c.id: c},
            walletMap: {for (final w in wallets) w.id: w},
            isBalanceVisible: isBalanceVisible,
            totalAssets: totalAssetsAsync.asData?.value ?? 0,
          ),
        ),
      );
    }

    return Scaffold(body: SafeArea(child: content));
  }

  List<t.Transaction> _dummyTransactions() => List.generate(
    3,
    (index) => t.Transaction(
      id: 'dummy_$index',
      userId: 'dummy',
      categoryId: 0,
      amount: 100000,
      transactionDate: DateTime.now(),
      type: index.isEven ? t.TransactionType.income : t.TransactionType.expense,
      sourceType: t.SourceType.app,
      description: 'Loading Transaction...',
      walletId: 'dummy_wallet_id',
    ),
  );
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final profile = ref.watch(profileStreamProvider).asData?.value;
    final fullName = profile?.displayName?.trim() ?? '';
    final firstName = fullName.isEmpty
        ? 'Sahabat'
        : fullName.split(RegExp(r'\s+')).first;
    final initial = firstName.isEmpty ? 'D' : firstName[0].toUpperCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting(),
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
                Text(
                  'Halo, $firstName',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('home_ai_assistant_button'),
            tooltip: 'Asisten AI',
            icon: Icon(Icons.auto_awesome_rounded, color: colorScheme.primary),
            onPressed: () => context.push('/chat_prompt'),
          ),
          const SizedBox(width: AppSpacing.xs),
          InkWell(
            onTap: () => context.push('/edit_profile'),
            customBorder: const CircleBorder(),
            child: CircleAvatar(
              radius: 21,
              backgroundColor: colorScheme.primaryContainer,
              child: Text(
                initial,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({
    required this.selectedMonth,
    required this.monthTransactions,
    required this.budgets,
    required this.categories,
    required this.previousTransactions,
    required this.last7DaysTransactions,
    required this.recentTransactions,
    required this.categoryMap,
    required this.walletMap,
    required this.isBalanceVisible,
    required this.totalAssets,
  });

  final DateTime selectedMonth;
  final List<t.Transaction> monthTransactions;
  final List<Budget> budgets;
  final List<Category> categories;
  final List<t.Transaction> previousTransactions;
  final List<t.Transaction> last7DaysTransactions;
  final List<t.Transaction> recentTransactions;
  final Map<int, Category> categoryMap;
  final Map<String, Wallet> walletMap;
  final bool isBalanceVisible;
  final double totalAssets;

  static double _sum(List<t.Transaction> list, t.TransactionType type) => list
      .where((trx) => trx.type == type)
      .fold(0.0, (sum, item) => sum + item.amount);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalIncome = _sum(monthTransactions, t.TransactionType.income);
    final totalExpense = _sum(monthTransactions, t.TransactionType.expense);
    final prevExpense = _sum(previousTransactions, t.TransactionType.expense);

    double percentageChange = 0;
    if (prevExpense > 0) {
      percentageChange = ((totalExpense - prevExpense) / prevExpense) * 100;
    } else if (totalExpense > 0) {
      percentageChange = 100;
    }

    final dailySummary = calculateDailySummaries(
      last7DaysTransactions,
      today: DateTime.now(),
    );

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          const _HomeHeader(),
          const SizedBox(height: AppSpacing.sm),
          const HomeMonthSelector(),
          const SizedBox(height: AppSpacing.md),
          HomeSummaryCard(
            totalAssets: totalAssets,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            percentageChange: percentageChange,
            isVisible: isBalanceVisible,
            onToggleVisibility: () =>
                ref.read(isBalanceVisibleProvider.notifier).toggle(),
          ),
          const SizedBox(height: AppSpacing.lg),
          const HomeQuickActions(),
          const SizedBox(height: AppSpacing.lg),
          HomeBudgetSummaryCard(
            budgets: budgets,
            monthTransactions: monthTransactions,
            categoryMap: categoryMap,
            selectedMonth: selectedMonth,
            onViewAll: () {
              ref.read(budgetMonthProvider.notifier).setMonth(selectedMonth);
              ref
                  .read(financeHubTabProvider.notifier)
                  .selectTab(FinanceHubTab.budget);
              context.go('/finance');
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          HomeActivityChart(dailySummary: dailySummary),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transaksi Terkini',
                  style: AppTypography.sectionTitle(context),
                ),
                TextButton(
                  onPressed: () => context.go('/transactions'),
                  child: const Text('Lihat semua'),
                ),
              ],
            ),
          ),
          HomeRecentTransactions(
            transactions: recentTransactions,
            categoryMap: categoryMap,
            walletMap: walletMap,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Smart Overview',
                  style: AppTypography.sectionTitle(context),
                ),
                TextButton(
                  key: const ValueKey('home_smart_overview_view_all'),
                  onPressed: () {
                    ref
                        .read(financeHubTabProvider.notifier)
                        .selectTab(FinanceHubTab.analytics);
                    context.go('/finance');
                  },
                  child: const Text('Lihat laporan'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SmartOverviewPieChart(
              transactions: monthTransactions,
              categories: categories,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _HomeErrorState extends StatelessWidget {
  const _HomeErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
