import 'package:duwitku/domain/models/transaction.dart';

/// Granularitas grafik tren pada Analitik.
enum AnalyticsGranularity { daily, weekly }

/// Ringkasan total pemasukan, pengeluaran, arus kas bersih, dan rasio tabungan.
class AnalyticsPeriodTotals {
  const AnalyticsPeriodTotals({
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashflow,
    required this.savingsRate,
  });

  final double totalIncome;
  final double totalExpense;
  final double netCashflow;
  final double savingsRate;
}

/// Titik data grafik tren harian atau mingguan.
class AnalyticsChartPoint {
  const AnalyticsChartPoint({
    required this.date,
    required this.income,
    required this.expense,
  });

  final DateTime date;
  final double income;
  final double expense;
}

/// Item distribusi kategori untuk grafik donat/pie Analitik.
class CategoryBreakdownItem {
  const CategoryBreakdownItem({
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.percentage,
    this.isOthers = false,
  });

  final int? categoryId;
  final String name;
  final double amount;
  final double percentage;
  final bool isOthers;
}

/// Kalkulasi murni metrik Analitik tanpa dependensi Flutter/Supabase.
class AnalyticsCalculator {
  const AnalyticsCalculator._();

  static AnalyticsPeriodTotals calculateTotals(
    Iterable<Transaction> transactions,
  ) {
    var totalIncome = 0.0;
    var totalExpense = 0.0;

    for (final trx in transactions) {
      if (trx.type == TransactionType.income) {
        totalIncome += trx.amount;
      } else {
        totalExpense += trx.amount;
      }
    }

    final netCashflow = totalIncome - totalExpense;
    final savingsRate = totalIncome > 0
        ? (netCashflow / totalIncome) * 100
        : 0.0;

    return AnalyticsPeriodTotals(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      netCashflow: netCashflow,
      savingsRate: savingsRate,
    );
  }

  /// Nomor minggu dalam bulan (1–7 => minggu 1, 8–14 => minggu 2, dst.).
  static int weekOfMonth(DateTime date) => ((date.day - 1) ~/ 7) + 1;

  static List<AnalyticsChartPoint> calculateTrendPoints(
    Iterable<Transaction> transactions, {
    required AnalyticsGranularity granularity,
    required DateTime selectedMonth,
  }) {
    if (transactions.isEmpty) return const [];

    final sorted = transactions.toList()
      ..sort((a, b) => a.transactionDate.compareTo(b.transactionDate));

    final incomeByKey = <DateTime, double>{};
    final expenseByKey = <DateTime, double>{};

    for (final trx in sorted) {
      final d = trx.transactionDate;
      final key = granularity == AnalyticsGranularity.daily
          ? DateTime(d.year, d.month, d.day)
          : DateTime(
              selectedMonth.year,
              selectedMonth.month,
              (weekOfMonth(d) - 1) * 7 + 1,
            );

      if (trx.type == TransactionType.income) {
        incomeByKey[key] = (incomeByKey[key] ?? 0.0) + trx.amount;
      } else {
        expenseByKey[key] = (expenseByKey[key] ?? 0.0) + trx.amount;
      }
    }

    final keys = <DateTime>{...incomeByKey.keys, ...expenseByKey.keys}.toList()
      ..sort((a, b) => a.compareTo(b));

    return keys
        .map(
          (key) => AnalyticsChartPoint(
            date: key,
            income: incomeByKey[key] ?? 0.0,
            expense: expenseByKey[key] ?? 0.0,
          ),
        )
        .toList();
  }

  static List<CategoryBreakdownItem> calculateCategoryBreakdown(
    Iterable<Transaction> transactions, {
    required TransactionType type,
    required Map<int, String> categoryNames,
    int maxCategories = 5,
  }) {
    final totalsByCategory = <int, double>{};
    var grandTotal = 0.0;

    for (final trx in transactions) {
      if (trx.type != type) continue;
      totalsByCategory[trx.categoryId] =
          (totalsByCategory[trx.categoryId] ?? 0.0) + trx.amount;
      grandTotal += trx.amount;
    }

    if (grandTotal <= 0) return const [];

    final sortedEntries = totalsByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedEntries.length <= maxCategories) {
      return sortedEntries
          .map(
            (entry) => CategoryBreakdownItem(
              categoryId: entry.key,
              name: categoryNames[entry.key] ?? 'Lainnya',
              amount: entry.value,
              percentage: (entry.value / grandTotal) * 100,
            ),
          )
          .toList();
    }

    final topEntries = sortedEntries.take(maxCategories).toList();
    final othersAmount = sortedEntries
        .skip(maxCategories)
        .fold<double>(0.0, (sum, entry) => sum + entry.value);

    return [
      ...topEntries.map(
        (entry) => CategoryBreakdownItem(
          categoryId: entry.key,
          name: categoryNames[entry.key] ?? 'Lainnya',
          amount: entry.value,
          percentage: (entry.value / grandTotal) * 100,
        ),
      ),
      CategoryBreakdownItem(
        categoryId: null,
        name: 'Lainnya',
        amount: othersAmount,
        percentage: (othersAmount / grandTotal) * 100,
        isOthers: true,
      ),
    ];
  }

  static List<Transaction> topTransactions(
    Iterable<Transaction> transactions, {
    required TransactionType type,
    int limit = 3,
  }) {
    final filtered = transactions.where((trx) => trx.type == type).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return filtered.take(limit).toList();
  }
}
