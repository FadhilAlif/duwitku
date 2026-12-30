import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/domain/use_cases/daily_summary_calculator.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/ui/features/home/widgets/home_activity_chart.dart';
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
    ref.invalidate(homePreviousMonthTransactionsProvider);
    ref.invalidate(homeLast7DaysTransactionsProvider);
    ref.invalidate(homeRecentTransactionsProvider);
    ref.invalidate(categoriesStreamProvider);
    ref.invalidate(walletsStreamProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthAsync = ref.watch(homeMonthTransactionsProvider);
    final previousAsync = ref.watch(homePreviousMonthTransactionsProvider);
    final last7Async = ref.watch(homeLast7DaysTransactionsProvider);
    final recentAsync = ref.watch(homeRecentTransactionsProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);
    final totalAssetsAsync = ref.watch(totalAssetsProvider);
    final isBalanceVisible = ref.watch(isBalanceVisibleProvider);

    final all = [
      monthAsync,
      previousAsync,
      last7Async,
      recentAsync,
      categoriesAsync,
      walletsAsync,
      totalAssetsAsync,
    ];
    final firstError = all.where((a) => a.hasError).firstOrNull;
    final isLoading = all.any((a) => a.isLoading && !a.hasValue);

    final Widget body;
    if (firstError != null && !isLoading) {
      body = _HomeErrorState(
        message: 'Gagal memuat data beranda.',
        onRetry: () => _refreshAll(ref),
      );
    } else {
      final categories = categoriesAsync.asData?.value ?? const <Category>[];
      final wallets = walletsAsync.asData?.value ?? const <Wallet>[];
      final monthTransactions =
          monthAsync.asData?.value ?? const <t.Transaction>[];
      final previousTransactions =
          previousAsync.asData?.value ?? const <t.Transaction>[];
      final last7 = last7Async.asData?.value ?? const <t.Transaction>[];
      final recent = isLoading
          ? _dummyTransactions()
          : (recentAsync.asData?.value ?? const <t.Transaction>[]);

      body = Skeletonizer(
        enabled: isLoading,
        child: RefreshIndicator(
          onRefresh: () async {
            _refreshAll(ref);
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: _HomeContent(
            monthTransactions: monthTransactions,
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Profil',
          icon: const Icon(Icons.settings),
          onPressed: () => context.push('/edit_profile'),
        ),
        title: const Text(
          'Beranda',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context, ref),
          ),
        ],
      ),
      body: body,
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authRepositoryProvider).signOut();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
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

class _HomeContent extends ConsumerWidget {
  const _HomeContent({
    required this.monthTransactions,
    required this.previousTransactions,
    required this.last7DaysTransactions,
    required this.recentTransactions,
    required this.categoryMap,
    required this.walletMap,
    required this.isBalanceVisible,
    required this.totalAssets,
  });

  final List<t.Transaction> monthTransactions;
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
          const HomeMonthSelector(),
          HomeSummaryCard(
            totalAssets: totalAssets,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            percentageChange: percentageChange,
            isVisible: isBalanceVisible,
            onToggleVisibility: () =>
                ref.read(isBalanceVisibleProvider.notifier).toggle(),
          ),
          HomeActivityChart(dailySummary: dailySummary),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Transaksi Terkini',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
          const SizedBox(height: 16),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
