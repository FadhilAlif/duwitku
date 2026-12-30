import 'package:collection/collection.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/core/widgets/transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Daftar transaksi terbaru (dikelompokkan per tanggal) memakai shared [TransactionTile].
class HomeRecentTransactions extends StatelessWidget {
  const HomeRecentTransactions({
    super.key,
    required this.transactions,
    required this.categoryMap,
    required this.walletMap,
  });

  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;
  final Map<String, Wallet> walletMap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;

    if (transactions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: DuwitkuCard(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xl,
            horizontal: AppSpacing.lg,
          ),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 36,
                  color: colors.subtleText,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Belum ada transaksi tercatat.',
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final grouped = groupBy(
      transactions,
      (t.Transaction trx) =>
          DateFormat('yyyy-MM-dd').format(trx.transactionDate),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          for (final entry in grouped.entries)
            _RecentTransactionGroup(
              date: DateTime.parse(entry.key),
              transactions: entry.value,
              categoryMap: categoryMap,
              walletMap: walletMap,
            ),
        ],
      ),
    );
  }
}

class _RecentTransactionGroup extends StatelessWidget {
  const _RecentTransactionGroup({
    required this.date,
    required this.transactions,
    required this.categoryMap,
    required this.walletMap,
  });

  final DateTime date;
  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;
  final Map<String, Wallet> walletMap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final net = _dayNet(transactions);
    final netColor = net > 0
        ? colors.income
        : net < 0
        ? colors.expense
        : colors.subtleText;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DuwitkuCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(date),
                    style: AppTypography.cardTitle(context),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: netColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: CurrencyText(
                      net,
                      showSign: net != 0,
                      style: AppTypography.amount(
                        context,
                        color: netColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            for (var i = 0; i < transactions.length; i++) ...[
              TransactionTile(
                transaction: transactions[i],
                category: categoryMap[transactions[i].categoryId],
                wallet: walletMap[transactions[i].walletId],
                onTap: () =>
                    context.push('/transaction_form', extra: transactions[i]),
              ),
              if (i < transactions.length - 1)
                const Divider(
                  height: 1,
                  indent: AppSpacing.lg + 44 + AppSpacing.md,
                  endIndent: AppSpacing.lg,
                ),
            ],
          ],
        ),
      ),
    );
  }

  double _dayNet(List<t.Transaction> list) {
    var total = 0.0;
    for (final trx in list) {
      total += trx.type == t.TransactionType.income ? trx.amount : -trx.amount;
    }
    return total;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final day = DateTime(date.year, date.month, date.day);

    if (day == today) return 'Hari Ini';
    if (day == yesterday) return 'Kemarin';
    return DateFormat.yMMMMd('id_ID').format(date);
  }
}
