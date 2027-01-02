import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/budget_calculator.dart';
import 'package:duwitku/domain/use_cases/budget_progress_calculator.dart';

/// Label bulan singkat Bahasa Indonesia, indeks 0 = Jan ... 11 = Des.
const List<String> kShortMonthLabelsId = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String shortMonthLabel(DateTime month) => kShortMonthLabelsId[month.month - 1];

/// Ringkasan aktivitas anggaran untuk satu bulan kalender pada histori 6 bulan.
class BudgetMonthlyActivity {
  const BudgetMonthlyActivity({
    required this.month,
    required this.totalLimit,
    required this.spent,
    required this.totalExpense,
  });

  final DateTime month;
  final double totalLimit;
  final double spent;
  final double totalExpense;

  bool get hasBudget => totalLimit > 0;

  double get remaining => hasBudget ? totalLimit - spent : 0.0;

  bool get isOverBudget => hasBudget && spent > totalLimit;

  double get ratio => hasBudget ? spent / totalLimit : 0.0;

  BudgetHealthStatus? get status =>
      hasBudget ? BudgetProgressCalculator.statusForRatio(ratio) : null;
}

/// Kalkulator murni histori aktivitas anggaran N bulan terakhir.
class BudgetHistoryCalculator {
  const BudgetHistoryCalculator._();

  /// Rentang tanggal inklusif untuk [monthCount] bulan berakhir di [anchorMonth].
  static ({DateTime start, DateTime end}) windowRange(
    DateTime anchorMonth, {
    int monthCount = 6,
  }) {
    final start = DateTime(
      anchorMonth.year,
      anchorMonth.month - (monthCount - 1),
      1,
    );
    final end = DateTime(
      anchorMonth.year,
      anchorMonth.month + 1,
      0,
      23,
      59,
      59,
    );
    return (start: start, end: end);
  }

  /// Menghitung ringkasan kronologis (terlama -> terbaru) tanpa memutasi input.
  static List<BudgetMonthlyActivity> calculateMonthlyActivity({
    required DateTime anchorMonth,
    required Iterable<Budget> budgets,
    required Iterable<Transaction> transactions,
    int monthCount = 6,
  }) {
    final budgetList = budgets.toList();
    final txList = transactions.toList();
    final results = <BudgetMonthlyActivity>[];

    for (var i = monthCount - 1; i >= 0; i--) {
      final month = DateTime(anchorMonth.year, anchorMonth.month - i, 1);
      final monthEnd = BudgetCalculator.lastDayOfMonth(month);

      final overlappingBudgets = budgetList.where(
        (b) => BudgetCalculator.rangesOverlap(
          startA: b.startDate,
          endA: b.endDate,
          startB: month,
          endB: monthEnd,
        ),
      );

      final totalLimit = overlappingBudgets.fold<double>(
        0.0,
        (sum, b) => sum + b.amountLimit,
      );
      final budgetedCategoryIds = overlappingBudgets
          .map((b) => b.categoryId)
          .toSet();

      var totalExpense = 0.0;
      var budgetedSpent = 0.0;
      for (final tx in txList) {
        if (tx.type != TransactionType.expense) continue;
        if (tx.transactionDate.year != month.year ||
            tx.transactionDate.month != month.month) {
          continue;
        }
        totalExpense += tx.amount;
        if (budgetedCategoryIds.contains(tx.categoryId)) {
          budgetedSpent += tx.amount;
        }
      }

      results.add(
        BudgetMonthlyActivity(
          month: month,
          totalLimit: totalLimit,
          spent: totalLimit > 0 ? budgetedSpent : totalExpense,
          totalExpense: totalExpense,
        ),
      );
    }

    return results;
  }
}
