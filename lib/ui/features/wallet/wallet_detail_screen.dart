import 'package:collection/collection.dart';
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
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_list_item.dart';
import 'package:duwitku/ui/features/wallet/widgets/wallet_type_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Detail dompet reaktif (`walletId`) dengan Hero Card Deep Emerald & shortcut Transfer.
class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({super.key, required Wallet wallet})
    : initialWallet = wallet;

  final Wallet initialWallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletsAsync = ref.watch(walletsStreamProvider);
    final wallets = walletsAsync.asData?.value;
    final Wallet? liveWallet = wallets == null
        ? initialWallet
        : wallets.firstWhereOrNull((w) => w.id == initialWallet.id);

    if (liveWallet == null) {
      return Scaffold(
        appBar: AppBar(title: Text(initialWallet.name)),
        body: const Center(child: Text('Dompet tidak ditemukan.')),
      );
    }
    final wallet = liveWallet;

    final transactionsAsync = ref.watch(
      walletTransactionsStreamProvider(wallet.id),
    );
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final isLoading = transactionsAsync.isLoading || categoriesAsync.isLoading;

    final transactions = isLoading
        ? List.generate(
            5,
            (index) => t.Transaction(
              id: 'dummy_$index',
              userId: 'dummy',
              categoryId: 0,
              amount: 100000,
              transactionDate: DateTime.now(),
              type: index.isEven
                  ? t.TransactionType.income
                  : t.TransactionType.expense,
              sourceType: t.SourceType.app,
              description: 'Loading Transaction...',
              walletId: wallet.id,
            ),
          )
        : transactionsAsync.asData?.value ?? const <t.Transaction>[];
    final categories = isLoading
        ? [
            Category(
              id: 0,
              name: 'Loading...',
              type: CategoryType.expense,
              iconName: 'help_outline',
            ),
          ]
        : categoriesAsync.asData?.value ?? const <Category>[];
    final categoryMap = {for (final c in categories) c.id: c};

    return Scaffold(
      appBar: AppBar(
        title: Text(
          wallet.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (!isLoading && transactions.isNotEmpty)
            _ExportButton(transactions: transactions, categoryMap: categoryMap),
        ],
      ),
      body: Column(
        children: [
          _WalletDetailHero(wallet: wallet),
          Expanded(
            child: Skeletonizer(
              enabled: isLoading,
              child: _WalletTransactionList(
                transactions: transactions,
                categoryMap: categoryMap,
                wallet: wallet,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletDetailHero extends StatelessWidget {
  const _WalletDetailHero({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final onHero = colors.onHero;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg + 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors.heroGradientStart, colors.heroGradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          walletTypeIcon(wallet.type),
                          color: onHero.withValues(alpha: 0.90),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          wallet.type.displayName,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: onHero.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    CurrencyText(
                      wallet.initialBalance,
                      style: AppTypography.heroAmount(context, color: onHero),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Material(
                color: onHero.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/transfer', extra: wallet),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_horiz_rounded, color: onHero, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          'Transfer',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: onHero,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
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

class _WalletTransactionList extends StatelessWidget {
  const _WalletTransactionList({
    required this.transactions,
    required this.categoryMap,
    required this.wallet,
  });

  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;
  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: colors.subtleText,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Belum ada transaksi di dompet ini',
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
          ],
        ),
      );
    }

    return GroupedListView<t.Transaction, DateTime>(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      elements: transactions,
      groupBy: (trx) => DateTime(
        trx.transactionDate.year,
        trx.transactionDate.month,
        trx.transactionDate.day,
      ),
      groupSeparatorBuilder: (date) => _ListHeader(date: date),
      itemBuilder: (context, trx) => TransactionListItem(
        transaction: trx,
        category: categoryMap[trx.categoryId],
        wallet: wallet,
      ),
      order: GroupedListOrder.DESC,
      useStickyGroupSeparators: true,
      floatingHeader: false,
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

class _ExportButton extends StatelessWidget {
  const _ExportButton({required this.transactions, required this.categoryMap});

  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return PopupMenuButton<String>(
      tooltip: 'Export transaksi dompet',
      icon: const Icon(Icons.download_rounded),
      onSelected: (value) async {
        if (value == 'csv') {
          await ExportHelper.exportToCsv(transactions, categoryMap);
        } else if (value == 'pdf') {
          await ExportHelper.exportToPdf(transactions, categoryMap);
        }
      },
      itemBuilder: (_) => [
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
