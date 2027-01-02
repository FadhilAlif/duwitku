import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/home_quick_shortcut.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/budget_progress_calculator.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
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

  group('BudgetProgressCalculator.topUsedItems & dailySafeAllowance', () {
    test('sorts top used budgets descending without mutating input', () {
      final items = [
        BudgetItemProgress(
          budget: _budget(id: 1, categoryId: 1, limit: 500000),
          spent: 50000,
          remaining: 450000,
          ratio: 0.1,
          status: BudgetHealthStatus.safe,
        ),
        BudgetItemProgress(
          budget: _budget(id: 2, categoryId: 2, limit: 300000),
          spent: 250000,
          remaining: 50000,
          ratio: 0.83,
          status: BudgetHealthStatus.warning,
        ),
        BudgetItemProgress(
          budget: _budget(id: 3, categoryId: 3, limit: 200000),
          spent: 180000,
          remaining: 20000,
          ratio: 0.9,
          status: BudgetHealthStatus.warning,
        ),
        BudgetItemProgress(
          budget: _budget(id: 4, categoryId: 4, limit: 1000000),
          spent: 400000,
          remaining: 600000,
          ratio: 0.4,
          status: BudgetHealthStatus.safe,
        ),
      ];

      final top3 = BudgetProgressCalculator.topUsedItems(items, limit: 3);

      expect(items.map((i) => i.budget.id).toList(), [1, 2, 3, 4]);
      expect(top3.map((i) => i.budget.id).toList(), [4, 2, 3]);
    });

    test('computes inclusive daily safe allowance for current month only', () {
      final allowance = BudgetProgressCalculator.dailySafeAllowance(
        remaining: 6500000 - 57000,
        month: DateTime(2027, 1),
        today: DateTime(2027, 1, 2),
      );
      expect(allowance, closeTo(6443000 / 30, 1e-6));

      expect(
        BudgetProgressCalculator.dailySafeAllowance(
          remaining: -10000,
          month: DateTime(2027, 1),
          today: DateTime(2027, 1, 2),
        ),
        0.0,
      );
      expect(
        BudgetProgressCalculator.dailySafeAllowance(
          remaining: 100000,
          month: DateTime(2026, 12),
          today: DateTime(2027, 1, 2),
        ),
        isNull,
      );
    });
  });

  group('CurrencyText.formatShort', () {
    test('formats Indonesian compact values cleanly across thresholds', () {
      expect(CurrencyText.formatShort(0), 'Rp 0');
      expect(CurrencyText.formatShort(57000), 'Rp 57rb');
      expect(CurrencyText.formatShort(6500000), 'Rp 6,5jt');
      expect(CurrencyText.formatShort(214767), 'Rp 215rb');
      expect(CurrencyText.formatShort(999600), 'Rp 1jt');
      expect(CurrencyText.formatShort(1500000000), 'Rp 1,5M');
      expect(CurrencyText.formatShort(-57000), '-Rp 57rb');
    });
  });

  group('HomeQuickShortcut.normalizePinnedIds', () {
    test('deduplicates valid IDs and pads missing slots with defaults', () {
      expect(
        HomeQuickShortcut.normalizePinnedIds([
          'categories',
          'unknown',
          'categories',
          'wallet',
        ]),
        const [
          HomeQuickShortcut.categories,
          HomeQuickShortcut.wallet,
          HomeQuickShortcut.addTransaction,
        ],
      );
      expect(
        HomeQuickShortcut.normalizePinnedIds(null),
        HomeQuickShortcut.defaultPinned,
      );
    });
  });
}
