import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/domain/use_cases/budget_progress_calculator.dart';
import 'package:duwitku/domain/use_cases/wallet_assets_calculator.dart';

/// Menyusun ringkasan konteks keuangan bebas PII untuk dikirim ke AI
/// (Asisten, Audit, maupun Roasting) tanpa memerlukan dependensi locale/Flutter.
class FinancialContextBuilder {
  const FinancialContextBuilder._();

  static const int maxLength = 3500;

  static String buildContext({
    required List<Wallet> wallets,
    required List<Transaction> monthTransactions,
    required List<Transaction> recentTransactions,
    required List<Budget> budgets,
    required List<Category> categories,
    DateTime? referenceMonth,
  }) {
    final now = referenceMonth ?? DateTime.now();
    final period = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final categoryNames = {for (final c in categories) c.id: c.name};

    final buffer = StringBuffer()..writeln('Periode: $period');

    // 1. Total Aset Aktif (BR-06) + max 10 dompet aktif.
    final activeWallets = wallets.where((w) => w.isActive).toList();
    final totalAssets = WalletAssetsCalculator.calculateTotalActiveAssets(
      wallets,
    );
    buffer.writeln('Total Aset Aktif: ${_rp(totalAssets)}');
    if (activeWallets.isNotEmpty) {
      buffer.writeln('Dompet Aktif:');
      for (final wallet in activeWallets.take(10)) {
        buffer.writeln(
          '- ${wallet.name} (${wallet.type.name}): ${_rp(wallet.initialBalance)}',
        );
      }
    } else {
      buffer.writeln('Dompet Aktif: belum ada.');
    }

    // 2. Ringkasan arus kas bulan ini.
    final totals = AnalyticsCalculator.calculateTotals(monthTransactions);
    buffer
      ..writeln('')
      ..writeln('Arus Kas Bulan $period:')
      ..writeln('- Pemasukan: ${_rp(totals.totalIncome)}')
      ..writeln('- Pengeluaran: ${_rp(totals.totalExpense)}')
      ..writeln('- Arus Kas Bersih: ${_rp(totals.netCashflow)}')
      ..writeln('- Rasio Tabungan: ${totals.savingsRate.toStringAsFixed(1)}%');

    // 3. Top 5 kategori pengeluaran.
    final topExpenses = AnalyticsCalculator.calculateCategoryBreakdown(
      monthTransactions,
      type: TransactionType.expense,
      categoryNames: categoryNames,
      maxCategories: 5,
    );
    if (topExpenses.isNotEmpty) {
      buffer
        ..writeln('')
        ..writeln('Top Kategori Pengeluaran:');
      for (final item in topExpenses) {
        buffer.writeln(
          '- ${item.name}: ${_rp(item.amount)} (${item.percentage.toStringAsFixed(1)}%)',
        );
      }
    }

    // 4. Status anggaran (BR-15).
    if (budgets.isNotEmpty) {
      final overall = BudgetProgressCalculator.calculateOverall(
        budgets: budgets,
        transactions: monthTransactions,
      );
      buffer
        ..writeln('')
        ..writeln(
          'Status Anggaran: ${_rp(overall.totalSpent)} / ${_rp(overall.totalLimit)} '
          '(${(overall.ratio * 100).toStringAsFixed(1)}% - ${_budgetLabel(overall.status)})',
        );
      for (final item in overall.items.take(8)) {
        final name = categoryNames[item.budget.categoryId] ?? 'Kategori';
        buffer.writeln(
          '- $name: ${_rp(item.spent)} / ${_rp(item.budget.amountLimit)} '
          '(${_budgetLabel(item.status)})',
        );
      }
    }

    // 5. Hingga 15 transaksi terkini (urut terbaru).
    if (recentTransactions.isNotEmpty) {
      final sorted = recentTransactions.toList()
        ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
      buffer
        ..writeln('')
        ..writeln('Transaksi Terkini (maks 15):');
      for (final trx in sorted.take(15)) {
        final d = trx.transactionDate;
        final dateStr =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        final kind = trx.type == TransactionType.income ? 'masuk' : 'keluar';
        final catName = categoryNames[trx.categoryId] ?? 'Lainnya';
        final desc = (trx.description ?? '').trim();
        final cleanDesc = desc.isEmpty ? '-' : desc.replaceAll('\n', ' ');
        buffer.writeln(
          '- $dateStr | $kind | $catName | $cleanDesc | ${_rp(trx.amount)}',
        );
      }
    }

    final result = buffer.toString().trim();
    if (result.length <= maxLength) return result;
    return '${result.substring(0, maxLength - 3)}...';
  }

  static String _budgetLabel(BudgetHealthStatus status) => switch (status) {
    BudgetHealthStatus.safe => 'aman',
    BudgetHealthStatus.warning => 'waspada',
    BudgetHealthStatus.overbudget => 'melebihi batas',
  };

  /// Format rupiah integer tanpa ketergantungan inisialisasi locale intl.
  static String _rp(double value) {
    final rounded = value.round();
    final isNegative = rounded < 0;
    final digits = rounded.abs().toString();
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      out.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        out.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp $out';
  }
}
