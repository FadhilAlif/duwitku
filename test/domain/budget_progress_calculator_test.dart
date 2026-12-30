import 'package:duwitku/domain/use_cases/budget_progress_calculator.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Budget _budget({
  required int id,
  required int categoryId,
  required double limit,
}) {
  return Budget(
    id: id,
    userId: 'user-1',
    categoryId: categoryId,
    amountLimit: limit,
    startDate: DateTime(2026, 12, 1),
    endDate: DateTime(2026, 12, 31),
  );
}

Transaction _tx({
  required String id,
  required int categoryId,
  required double amount,
  required TransactionType type,
}) {
  return Transaction(
    id: id,
    userId: 'user-1',
    categoryId: categoryId,
    amount: amount,
    transactionDate: DateTime(2026, 12, 10),
    type: type,
    sourceType: SourceType.app,
    walletId: 'w-1',
  );
}

void main() {
  group('BudgetProgressCalculator.statusForRatio', () {
    test('classifies safe, warning, and overbudget boundaries accurately', () {
      expect(
        BudgetProgressCalculator.statusForRatio(0.0),
        BudgetHealthStatus.safe,
      );
      expect(
        BudgetProgressCalculator.statusForRatio(0.79),
        BudgetHealthStatus.safe,
      );
      expect(
        BudgetProgressCalculator.statusForRatio(0.8),
        BudgetHealthStatus.warning,
      );
      expect(
        BudgetProgressCalculator.statusForRatio(1.0),
        BudgetHealthStatus.warning,
      );
      expect(
        BudgetProgressCalculator.statusForRatio(1.01),
        BudgetHealthStatus.overbudget,
      );
    });
  });

  group('BudgetProgressCalculator.calculateItemProgress', () {
    test('sums only matching-category expenses and ignores income', () {
      final budget = _budget(id: 1, categoryId: 10, limit: 500000);
      final txs = [
        _tx(
          id: '1',
          categoryId: 10,
          amount: 200000,
          type: TransactionType.expense,
        ),
        _tx(
          id: '2',
          categoryId: 10,
          amount: 300000,
          type: TransactionType.income,
        ),
        _tx(
          id: '3',
          categoryId: 20,
          amount: 150000,
          type: TransactionType.expense,
        ),
        _tx(
          id: '4',
          categoryId: 10,
          amount: 250000,
          type: TransactionType.expense,
        ),
      ];

      final progress = BudgetProgressCalculator.calculateItemProgress(
        budget: budget,
        transactions: txs,
      );

      expect(progress.spent, 450000);
      expect(progress.remaining, 50000);
      expect(progress.ratio, closeTo(0.9, 1e-9));
      expect(progress.status, BudgetHealthStatus.warning);
    });

    test('handles zero limit and overbudget negative remaining', () {
      final zeroBudget = _budget(id: 1, categoryId: 10, limit: 0);
      final zeroResult = BudgetProgressCalculator.calculateItemProgress(
        budget: zeroBudget,
        transactions: [
          _tx(
            id: '1',
            categoryId: 10,
            amount: 10000,
            type: TransactionType.expense,
          ),
        ],
      );
      expect(zeroResult.ratio, 0.0);
      expect(zeroResult.remaining, -10000);
      expect(zeroResult.status, BudgetHealthStatus.safe);

      final overBudget = _budget(id: 2, categoryId: 10, limit: 100000);
      final overResult = BudgetProgressCalculator.calculateItemProgress(
        budget: overBudget,
        transactions: [
          _tx(
            id: '1',
            categoryId: 10,
            amount: 125000,
            type: TransactionType.expense,
          ),
        ],
      );
      expect(overResult.remaining, -25000);
      expect(overResult.ratio, closeTo(1.25, 1e-9));
      expect(overResult.status, BudgetHealthStatus.overbudget);
    });
  });

  group('BudgetProgressCalculator.calculateOverall', () {
    test('aggregates multiple budgets without mutating input list', () {
      final budgets = [
        _budget(id: 1, categoryId: 10, limit: 300000),
        _budget(id: 5, categoryId: 20, limit: 200000),
        _budget(id: 3, categoryId: 30, limit: 500000),
      ];
      final txs = [
        _tx(
          id: '1',
          categoryId: 10,
          amount: 150000,
          type: TransactionType.expense,
        ),
        _tx(
          id: '2',
          categoryId: 20,
          amount: 200000,
          type: TransactionType.expense,
        ),
        _tx(
          id: '3',
          categoryId: 30,
          amount: 100000,
          type: TransactionType.expense,
        ),
        _tx(
          id: '4',
          categoryId: 99,
          amount: 400000,
          type: TransactionType.expense,
        ),
      ];

      final overall = BudgetProgressCalculator.calculateOverall(
        budgets: budgets,
        transactions: txs,
      );

      // Input order must remain untouched.
      expect(budgets.map((b) => b.id).toList(), [1, 5, 3]);
      // Output items sorted descending by budget id.
      expect(overall.items.map((i) => i.budget.id).toList(), [5, 3, 1]);
      expect(overall.totalLimit, 1000000);
      expect(overall.totalSpent, 450000);
      expect(overall.remaining, 550000);
      expect(overall.ratio, closeTo(0.45, 1e-9));
      expect(overall.status, BudgetHealthStatus.safe);
    });

    test('returns safe zeroed result when budgets list is empty', () {
      final overall = BudgetProgressCalculator.calculateOverall(
        budgets: const [],
        transactions: const [],
      );
      expect(overall.totalLimit, 0.0);
      expect(overall.totalSpent, 0.0);
      expect(overall.remaining, 0.0);
      expect(overall.ratio, 0.0);
      expect(overall.status, BudgetHealthStatus.safe);
      expect(overall.items, isEmpty);
    });
  });
}
