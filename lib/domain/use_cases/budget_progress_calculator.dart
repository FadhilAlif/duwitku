import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/budget_calculator.dart';

/// Status kesehatan anggaran berdasarkan rasio pemakaian.
enum BudgetHealthStatus { safe, warning, overbudget }

/// Progres satu item anggaran terhadap transaksi pengeluaran kategorinya.
class BudgetItemProgress {
  const BudgetItemProgress({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.ratio,
    required this.status,
  });

  final Budget budget;
  final double spent;
  final double remaining;
  final double ratio;
  final BudgetHealthStatus status;
}

/// Ringkasan progres keseluruhan seluruh anggaran aktif pada satu periode.
class OverallBudgetProgress {
  const OverallBudgetProgress({
    required this.totalLimit,
    required this.totalSpent,
    required this.remaining,
    required this.ratio,
    required this.status,
    required this.items,
  });

  final double totalLimit;
  final double totalSpent;
  final double remaining;
  final double ratio;
  final BudgetHealthStatus status;
  final List<BudgetItemProgress> items;
}

/// Kalkulasi murni progres anggaran tanpa dependensi Flutter/Supabase.
class BudgetProgressCalculator {
  const BudgetProgressCalculator._();

  static BudgetHealthStatus statusForRatio(double ratio) {
    if (ratio < 0.8) return BudgetHealthStatus.safe;
    if (ratio <= 1.0) return BudgetHealthStatus.warning;
    return BudgetHealthStatus.overbudget;
  }

  static BudgetItemProgress calculateItemProgress({
    required Budget budget,
    required Iterable<Transaction> transactions,
  }) {
    final spent = transactions
        .where(
          (trx) =>
              trx.categoryId == budget.categoryId &&
              trx.type == TransactionType.expense,
        )
        .fold<double>(0.0, (sum, trx) => sum + trx.amount);

    final remaining = budget.amountLimit - spent;
    final ratio = budget.amountLimit > 0 ? spent / budget.amountLimit : 0.0;

    return BudgetItemProgress(
      budget: budget,
      spent: spent,
      remaining: remaining,
      ratio: ratio,
      status: statusForRatio(ratio),
    );
  }

  static OverallBudgetProgress calculateOverall({
    required Iterable<Budget> budgets,
    required Iterable<Transaction> transactions,
  }) {
    // Salin sebelum sort agar list input milik provider tidak ikut termutasi.
    final sortedBudgets = budgets.toList()
      ..sort((a, b) => b.id.compareTo(a.id));

    final items = sortedBudgets
        .map(
          (budget) =>
              calculateItemProgress(budget: budget, transactions: transactions),
        )
        .toList();

    final totalLimit = sortedBudgets.fold<double>(
      0.0,
      (sum, budget) => sum + budget.amountLimit,
    );
    final totalSpent = items.fold<double>(0.0, (sum, item) => sum + item.spent);
    final remaining = totalLimit - totalSpent;
    final ratio = totalLimit > 0 ? totalSpent / totalLimit : 0.0;

    return OverallBudgetProgress(
      totalLimit: totalLimit,
      totalSpent: totalSpent,
      remaining: remaining,
      ratio: ratio,
      status: statusForRatio(ratio),
      items: items,
    );
  }

  /// Mengambil hingga [limit] anggaran dengan nominal pemakaian terbesar tanpa memutasi input.
  static List<BudgetItemProgress> topUsedItems(
    Iterable<BudgetItemProgress> items, {
    int limit = 3,
  }) {
    final sorted = items.toList()
      ..sort((a, b) {
        final bySpent = b.spent.compareTo(a.spent);
        if (bySpent != 0) return bySpent;
        final byRatio = b.ratio.compareTo(a.ratio);
        if (byRatio != 0) return byRatio;
        return b.budget.amountLimit.compareTo(a.budget.amountLimit);
      });
    return sorted.take(limit).toList();
  }

  /// Sisa aman harian untuk bulan berjalan (inklusif hari ini, BR-15).
  /// Mengembalikan `null` bila [month] bukan bulan berjalan.
  static double? dailySafeAllowance({
    required double remaining,
    required DateTime month,
    required DateTime today,
  }) {
    if (month.year != today.year || month.month != today.month) {
      return null;
    }
    if (remaining <= 0) return 0.0;
    final daysLeftInclusive =
        BudgetCalculator.daysRemaining(
          endDate: BudgetCalculator.lastDayOfMonth(month),
          today: today,
        ) +
        1;
    if (daysLeftInclusive <= 0) return null;
    return remaining / daysLeftInclusive;
  }
}
