import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction _tx({
  required String id,
  required int categoryId,
  required double amount,
  required TransactionType type,
  required DateTime date,
}) {
  return Transaction(
    id: id,
    userId: 'user-1',
    categoryId: categoryId,
    amount: amount,
    transactionDate: date,
    type: type,
    sourceType: SourceType.app,
    walletId: 'w-1',
  );
}

void main() {
  group('AnalyticsCalculator.calculateTotals', () {
    test('calculates positive cashflow and savings rate', () {
      final totals = AnalyticsCalculator.calculateTotals([
        _tx(
          id: '1',
          categoryId: 1,
          amount: 1000000,
          type: TransactionType.income,
          date: DateTime(2026, 12, 1),
        ),
        _tx(
          id: '2',
          categoryId: 2,
          amount: 250000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 2),
        ),
      ]);

      expect(totals.totalIncome, 1000000);
      expect(totals.totalExpense, 250000);
      expect(totals.netCashflow, 750000);
      expect(totals.savingsRate, closeTo(75.0, 1e-9));
    });

    test('returns negative cashflow and zero savingsRate when income is 0', () {
      final totals = AnalyticsCalculator.calculateTotals([
        _tx(
          id: '1',
          categoryId: 2,
          amount: 50000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 2),
        ),
      ]);

      expect(totals.totalIncome, 0);
      expect(totals.totalExpense, 50000);
      expect(totals.netCashflow, -50000);
      expect(totals.savingsRate, 0.0);
    });
  });

  group('AnalyticsCalculator.weekOfMonth', () {
    test('maps day of month to 1-based week buckets', () {
      expect(AnalyticsCalculator.weekOfMonth(DateTime(2026, 12, 1)), 1);
      expect(AnalyticsCalculator.weekOfMonth(DateTime(2026, 12, 7)), 1);
      expect(AnalyticsCalculator.weekOfMonth(DateTime(2026, 12, 8)), 2);
      expect(AnalyticsCalculator.weekOfMonth(DateTime(2026, 12, 14)), 2);
      expect(AnalyticsCalculator.weekOfMonth(DateTime(2026, 12, 29)), 5);
    });
  });

  group('AnalyticsCalculator.calculateTrendPoints', () {
    test('groups chronologically for daily and weekly without mutation', () {
      final input = [
        _tx(
          id: '1',
          categoryId: 1,
          amount: 100000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 10, 18, 0),
        ),
        _tx(
          id: '2',
          categoryId: 2,
          amount: 500000,
          type: TransactionType.income,
          date: DateTime(2026, 12, 2, 9, 0),
        ),
        _tx(
          id: '3',
          categoryId: 1,
          amount: 50000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 2, 20, 0),
        ),
        _tx(
          id: '4',
          categoryId: 1,
          amount: 25000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 12, 12, 0),
        ),
      ];

      final daily = AnalyticsCalculator.calculateTrendPoints(
        input,
        granularity: AnalyticsGranularity.daily,
        selectedMonth: DateTime(2026, 12, 1),
      );
      expect(input.map((t) => t.id).toList(), ['1', '2', '3', '4']);
      expect(daily.map((p) => p.date).toList(), [
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 10),
        DateTime(2026, 12, 12),
      ]);
      expect(daily[0].income, 500000);
      expect(daily[0].expense, 50000);

      final weekly = AnalyticsCalculator.calculateTrendPoints(
        input,
        granularity: AnalyticsGranularity.weekly,
        selectedMonth: DateTime(2026, 12, 1),
      );
      expect(weekly.map((p) => p.date).toList(), [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 8),
      ]);
      expect(weekly[0].income, 500000);
      expect(weekly[0].expense, 50000);
      expect(weekly[1].income, 0);
      expect(weekly[1].expense, 125000);
    });
  });

  group('AnalyticsCalculator.calculateCategoryBreakdown', () {
    test('rolls up categories beyond top 5 into Lainnya summing to 100%', () {
      final txs = [
        for (var i = 1; i <= 7; i++)
          _tx(
            id: '$i',
            categoryId: i,
            amount: i * 10000,
            type: TransactionType.expense,
            date: DateTime(2026, 12, 5),
          ),
        // Income must be ignored when asking for expense breakdown.
        _tx(
          id: 'inc',
          categoryId: 99,
          amount: 500000,
          type: TransactionType.income,
          date: DateTime(2026, 12, 5),
        ),
      ];
      final names = {for (var i = 1; i <= 7; i++) i: 'Cat $i'};

      final breakdown = AnalyticsCalculator.calculateCategoryBreakdown(
        txs,
        type: TransactionType.expense,
        categoryNames: names,
      );

      expect(breakdown, hasLength(6));
      expect(breakdown.first.categoryId, 7);
      expect(breakdown.first.name, 'Cat 7');
      expect(breakdown.last.isOthers, isTrue);
      expect(breakdown.last.name, 'Lainnya');
      expect(breakdown.last.amount, 30000); // Cat 1 (10k) + Cat 2 (20k)

      final totalPct = breakdown.fold<double>(
        0.0,
        (sum, item) => sum + item.percentage,
      );
      expect(totalPct, closeTo(100.0, 1e-9));
    });

    test('returns empty list when no matching transactions exist', () {
      final breakdown = AnalyticsCalculator.calculateCategoryBreakdown(
        const [],
        type: TransactionType.expense,
        categoryNames: const {},
      );
      expect(breakdown, isEmpty);
    });
  });

  group('AnalyticsCalculator.topTransactions', () {
    test('filters by type, sorts descending, limits, without mutation', () {
      final txs = [
        _tx(
          id: 'e1',
          categoryId: 1,
          amount: 10000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 1),
        ),
        _tx(
          id: 'i1',
          categoryId: 2,
          amount: 900000,
          type: TransactionType.income,
          date: DateTime(2026, 12, 1),
        ),
        _tx(
          id: 'e2',
          categoryId: 1,
          amount: 80000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 1),
        ),
        _tx(
          id: 'e3',
          categoryId: 1,
          amount: 30000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 1),
        ),
        _tx(
          id: 'e4',
          categoryId: 1,
          amount: 50000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 1),
        ),
      ];

      final topExpenses = AnalyticsCalculator.topTransactions(
        txs,
        type: TransactionType.expense,
      );
      expect(txs.map((t) => t.id).toList(), ['e1', 'i1', 'e2', 'e3', 'e4']);
      expect(topExpenses.map((t) => t.id).toList(), ['e2', 'e4', 'e3']);

      final topIncomes = AnalyticsCalculator.topTransactions(
        txs,
        type: TransactionType.income,
      );
      expect(topIncomes.map((t) => t.id).toList(), ['i1']);
    });
  });
}
