import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/core/utils/export_helper.dart';
import 'package:duwitku/ui/features/transactions/transaction_filter_sheet.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        ? List.generate(
            6,
            (index) => t.Transaction(
              id: 'dummy_$index',
              userId: 'dummy',
              categoryId: 0,
              amount: 50000 * (index + 1).toDouble(),
              transactionDate: DateTime.now(),
              type: index % 2 == 0
                  ? t.TransactionType.income
                  : t.TransactionType.expense,
              sourceType: t.SourceType.app,
              description: 'Loading Transaction...',
              walletId: 'dummy_wallet_id',
            ),
          )
        : transactionsAsync.asData?.value ?? [];

    final categories = isLoading
        ? [
            Category(
              id: 0,
              name: 'Loading Category',
              type: CategoryType.expense,
              iconName: 'help_outline',
            ),
          ]
        : categoriesAsync.asData?.value ?? [];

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
        : walletsAsync.asData?.value ?? [];

    final categoryMap = {for (var c in categories) c.id: c};
    final walletMap = {for (var w in wallets) w.id: w};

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
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          if (!isLoading && visibleTransactions.isNotEmpty)
            _ExportButton(
              transactions: visibleTransactions,
              categoryMap: categoryMap,
            ),
        ],
      ),
      body: Column(
        children: [
          const _FilterBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(filteredTransactionsStreamProvider);
                ref.invalidate(categoriesStreamProvider);
                // Wait a bit for the providers to refresh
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
}

class _ExportButton extends StatelessWidget {
  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;

  const _ExportButton({required this.transactions, required this.categoryMap});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.download),
      onSelected: (value) async {
        if (value == 'csv') {
          await ExportHelper.exportToCsv(transactions, categoryMap);
        } else if (value == 'pdf') {
          await ExportHelper.exportToPdf(transactions, categoryMap);
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'csv',
          child: Row(
            children: [
              Icon(Icons.description, color: Colors.green),
              SizedBox(width: 8),
              Text('Export CSV'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'pdf',
          child: Row(
            children: [
              Icon(Icons.picture_as_pdf, color: Colors.red),
              SizedBox(width: 8),
              Text('Export PDF'),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends ConsumerStatefulWidget {
  const _FilterBar();

  @override
  ConsumerState<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<_FilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(searchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sinkronkan field dengan provider bila query diubah dari luar (mis. reset).
    ref.listen<String>(searchQueryProvider, (_, next) {
      if (_searchController.text != next) {
        _searchController.text = next;
      }
    });
    final query = ref.watch(searchQueryProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) =>
                  ref.read(searchQueryProvider.notifier).setQuery(value),
              decoration: InputDecoration(
                hintText: 'Cari transaksi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () =>
                            ref.read(searchQueryProvider.notifier).setQuery(''),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(16.0),
                  ),
                ),
                builder: (context) => const TransactionFilterSheet(),
              );
            },
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(12),
            ),
            child: const Icon(Icons.tune),
          ),
        ],
      ),
    );
  }
}

class _FilteredTransactionList extends ConsumerWidget {
  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;
  final Map<String, Wallet> walletMap;

  const _FilteredTransactionList({
    required this.transactions,
    required this.categoryMap,
    required this.walletMap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredTransactions = transactions;

    if (filteredTransactions.isEmpty) {
      return const _EmptyState();
    }

    final totalAmount = filteredTransactions.fold<double>(0.0, (sum, trx) {
      if (trx.type == t.TransactionType.income) {
        return sum + trx.amount;
      } else {
        return sum - trx.amount;
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'Menampilkan ${filteredTransactions.length} Transaksi: Total ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(totalAmount)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: GroupedListView<t.Transaction, DateTime>(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(
              bottom: 80,
            ), // Add padding to avoid FAB
            elements: filteredTransactions,
            groupBy: (trx) {
              // Ensure we group by date only (ignoring time)
              final date = trx.transactionDate;
              return DateTime(date.year, date.month, date.day);
            },
            groupSeparatorBuilder: (DateTime date) => _ListHeader(date: date),
            itemBuilder: (context, trx) {
              final category = categoryMap[trx.categoryId];
              final wallet = walletMap[trx.walletId];
              return TransactionListItem(
                transaction: trx,
                category: category,
                wallet: wallet,
              );
            },
            order: GroupedListOrder.DESC,
            useStickyGroupSeparators: true,
            floatingHeader: true,
          ),
        ),
      ],
    );
  }
}

class _ListHeader extends StatelessWidget {
  final DateTime date;
  const _ListHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        DateFormat.yMMMMd('id_ID').format(date),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          const Text('Gagal memuat transaksi.'),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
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
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada transaksi nih',
                style: Theme.of(context).textTheme.titleMedium,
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
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
