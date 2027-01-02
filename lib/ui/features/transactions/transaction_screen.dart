import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/core/utils/export_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_filter_bar.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_list_item.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_quick_filters.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_summary_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() {
    // BR-16: reset pencarian saat akun berganti.
    ref.watch(currentUserIdProvider);
    return '';
  }

  void setQuery(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

class TransactionScreen extends ConsumerWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsStreamProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);

    final isLoading =
        transactionsAsync.isLoading ||
        categoriesAsync.isLoading ||
        walletsAsync.isLoading;
    final hasError =
        !isLoading &&
        (transactionsAsync.hasError ||
            categoriesAsync.hasError ||
            walletsAsync.hasError);

    final transactions = isLoading
        ? _dummyTransactions()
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
    final wallets = isLoading
        ? [
            Wallet(
              id: 'dummy_wallet_id',
              userId: 'dummy',
              name: 'Loading...',
              initialBalance: 0,
              type: WalletType.cash,
              isActive: true,
              createdAt: DateTime.now(),
            ),
          ]
        : walletsAsync.asData?.value ?? const <Wallet>[];

    final categoryMap = {for (final c in categories) c.id: c};
    final walletMap = {for (final w in wallets) w.id: w};

    // Pencarian diterapkan di sini agar daftar & ekspor (BR-08) memakai data sama.
    final searchQuery = ref.watch(searchQueryProvider).trim().toLowerCase();
    final visibleTransactions = searchQuery.isEmpty
        ? transactions
        : transactions.where((trx) {
            final category = categoryMap[trx.categoryId];
            return (trx.description?.toLowerCase().contains(searchQuery) ??
                    false) ||
                (category?.name.toLowerCase().contains(searchQuery) ?? false);
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transaksi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            key: const ValueKey('transactions_import_csv_button'),
            tooltip: 'Import CSV',
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () => context.push('/import_csv'),
          ),
          if (!isLoading && visibleTransactions.isNotEmpty)
            _ExportButton(
              transactions: visibleTransactions,
              categoryMap: categoryMap,
            ),
        ],
      ),
      body: Column(
        children: [
          TransactionFilterBar(
            query: ref.watch(searchQueryProvider),
            onQueryChanged: (value) =>
                ref.read(searchQueryProvider.notifier).setQuery(value),
          ),
          const TransactionQuickFilters(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(filteredTransactionsStreamProvider);
                ref.invalidate(categoriesStreamProvider);
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: hasError
                  ? _ErrorState(
                      onRetry: () {
                        ref.invalidate(filteredTransactionsStreamProvider);
                        ref.invalidate(categoriesStreamProvider);
                        ref.invalidate(walletsStreamProvider);
                      },
                    )
                  : Skeletonizer(
                      enabled: isLoading,
                      child: _FilteredTransactionList(
                        transactions: visibleTransactions,
                        categoryMap: categoryMap,
                        walletMap: walletMap,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  List<t.Transaction> _dummyTransactions() => List.generate(
    6,
    (index) => t.Transaction(
      id: 'dummy_$index',
      userId: 'dummy',
      categoryId: 0,
      amount: 50000 * (index + 1).toDouble(),
      transactionDate: DateTime.now(),
      type: index.isEven ? t.TransactionType.income : t.TransactionType.expense,
      sourceType: t.SourceType.app,
      description: 'Loading Transaction...',
      walletId: 'dummy_wallet_id',
    ),
  );
}

class _ExportButton extends StatelessWidget {
  const _ExportButton({required this.transactions, required this.categoryMap});

  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return PopupMenuButton<String>(
      tooltip: 'Export laporan',
      icon: const Icon(Icons.download_rounded),
      onSelected: (value) async {
        if (value == 'csv') {
          await ExportHelper.exportToCsv(transactions, categoryMap);
        } else if (value == 'pdf') {
          await ExportHelper.exportToPdf(transactions, categoryMap);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'csv',
          child: Row(
            children: [
              Icon(Icons.description_rounded, color: colors.income),
              const SizedBox(width: AppSpacing.sm),
              const Text('Export CSV'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'pdf',
          child: Row(
            children: [
              Icon(Icons.picture_as_pdf_rounded, color: colors.expense),
              const SizedBox(width: AppSpacing.sm),
              const Text('Export PDF'),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilteredTransactionList extends StatelessWidget {
  const _FilteredTransactionList({
    required this.transactions,
    required this.categoryMap,
    required this.walletMap,
  });

  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;
  final Map<String, Wallet> walletMap;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const _EmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TransactionSummaryStrip(transactions: transactions),
        Expanded(
          child: GroupedListView<t.Transaction, DateTime>(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            elements: transactions,
            groupBy: (trx) {
              final d = trx.transactionDate;
              return DateTime(d.year, d.month, d.day);
            },
            groupSeparatorBuilder: (date) => _ListHeader(date: date),
            itemBuilder: (context, trx) => TransactionListItem(
              transaction: trx,
              category: categoryMap[trx.categoryId],
              wallet: walletMap[trx.walletId],
            ),
            order: GroupedListOrder.DESC,
            useStickyGroupSeparators: true,
            floatingHeader: false,
          ),
        ),
      ],
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.date});

  final DateTime date;

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final day = DateTime(date.year, date.month, date.day);
    if (day == today) return 'Hari Ini';
    if (day == yesterday) return 'Kemarin';
    return DateFormat.yMMMMd('id_ID').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return Container(
      width: double.infinity,
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        _formatDate(date),
        style: AppTypography.cardTitle(context, color: colors.subtleText),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Gagal memuat transaksi.'),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: colors.subtleText,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Belum ada transaksi nih',
                style: AppTypography.sectionTitle(context),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Ketuk tombol + di tengah bawah untuk mencatat.',
                style: AppTypography.caption(context, color: colors.subtleText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
