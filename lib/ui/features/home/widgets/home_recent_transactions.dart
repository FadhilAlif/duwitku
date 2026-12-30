import 'package:collection/collection.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Daftar transaksi terbaru (bukan hanya hari ini), dikelompokkan per tanggal.
class HomeRecentTransactions extends StatelessWidget {
  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;
  final Map<String, Wallet> walletMap;

  const HomeRecentTransactions({
    super.key,
    required this.transactions,
    required this.categoryMap,
    required this.walletMap,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: Text('Belum ada transaksi.')),
      );
    }

    final groupedTransactions = groupBy(
      transactions,
      (t.Transaction trx) =>
          DateFormat('yyyy-MM-dd').format(trx.transactionDate),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          for (final entry in groupedTransactions.entries)
            _TransactionGroup(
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

class _TransactionGroup extends StatelessWidget {
  final DateTime date;
  final List<t.Transaction> transactions;
  final Map<int, Category> categoryMap;
  final Map<String, Wallet> walletMap;

  const _TransactionGroup({
    required this.date,
    required this.transactions,
    required this.categoryMap,
    required this.walletMap,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(date),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  _calculateDayTotal(transactions, currencyFormatter),
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...transactions.map((transaction) {
            final category = categoryMap[transaction.categoryId];
            final wallet = walletMap[transaction.walletId];
            final isIncome = transaction.type == t.TransactionType.income;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: isIncome
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                child: Icon(
                  IconHelper.getIcon(category?.iconName),
                  color: isIncome ? Colors.green : Colors.red,
                  size: 20,
                ),
              ),
              title: Text(
                transaction.description ?? category?.name ?? 'T/A',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category?.name ?? 'Tanpa Kategori'),
                  if (wallet != null)
                    Row(
                      children: [
                        Icon(
                          _getWalletIcon(wallet.type),
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          wallet.name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              trailing: Text(
                '${isIncome ? '+' : '-'} ${currencyFormatter.format(transaction.amount)}',
                style: TextStyle(
                  color: isIncome ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) {
      return 'Hari Ini';
    } else if (date == yesterday) {
      return 'Kemarin';
    } else {
      return DateFormat.yMMMMd('id_ID').format(date);
    }
  }

  String _calculateDayTotal(
    List<t.Transaction> transactions,
    NumberFormat formatter,
  ) {
    final income = transactions
        .where((trx) => trx.type == t.TransactionType.income)
        .fold(0.0, (sum, trx) => sum + trx.amount);
    final expense = transactions
        .where((trx) => trx.type == t.TransactionType.expense)
        .fold(0.0, (sum, trx) => sum + trx.amount);

    final total = income - expense;

    if (total > 0) {
      return '+${formatter.format(total)}';
    } else {
      return formatter.format(total);
    }
  }

  IconData _getWalletIcon(WalletType type) {
    switch (type) {
      case WalletType.bank:
        return Icons.account_balance_rounded;
      case WalletType.cash:
        return Icons.payments_rounded;
      case WalletType.eWallet:
        return Icons.account_balance_wallet_rounded;
      case WalletType.investment:
        return Icons.trending_up_rounded;
      case WalletType.other:
        return Icons.category_rounded;
    }
  }
}
