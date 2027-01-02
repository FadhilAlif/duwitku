import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/budget_cycle_mode.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/budget_history_calculator.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter_test/flutter_test.dart';

Budget _budget({
  required int id,
  required int categoryId,
  required double limit,
  required DateTime start,
  required DateTime end,
}) {
  return Budget(
    id: id,
    userId: 'user-1',
    categoryId: categoryId,
    amountLimit: limit,
    startDate: start,
    endDate: end,
  );
}

Transaction _tx({
  required String id,
  required int categoryId,
  required double amount,
  required DateTime date,
  TransactionType type = TransactionType.expense,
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
  group('BudgetCycleMode', () {
    test('parses storage values with startFresh fallback', () {
      expect(
        BudgetCycleMode.fromStorage('recurring_monthly'),
        BudgetCycleMode.recurringMonthly,
      );
      expect(
        BudgetCycleMode.fromStorage('start_fresh'),
        BudgetCycleMode.startFresh,
      );
      expect(BudgetCycleMode.fromStorage(null), BudgetCycleMode.startFresh);
      expect(
        BudgetCycleMode.fromStorage('unknown'),
        BudgetCycleMode.startFresh,
      );
    });
  });

  group('CurrencyText.formatShort with maxDecimals', () {
    test('supports 2-decimal Indonesian compact formatting cleanly', () {
      expect(CurrencyText.formatShort(5660000, maxDecimals: 2), 'Rp 5,66jt');
      expect(CurrencyText.formatShort(6500000, maxDecimals: 2), 'Rp 6,5jt');
      expect(CurrencyText.formatShort(6000000, maxDecimals: 2), 'Rp 6jt');
      expect(CurrencyText.formatShort(840000, maxDecimals: 2), 'Rp 840rb');
      // Default remains maxDecimals = 1.
      expect(CurrencyText.formatShort(5660000), 'Rp 5,7jt');
    });
  });

  group('BudgetHistoryCalculator', () {
    test('windowRange spans exactly 6 calendar months inclusively', () {
      final range = BudgetHistoryCalculator.windowRange(DateTime(2027, 1, 15));
      expect(range.start, DateTime(2026, 8, 1));
      expect(range.end, DateTime(2027, 1, 31, 23, 59, 59));
    });

    test(
      'calculates chronological 6-month activity with overlap, over-budget, unbudgeted, and income exclusion',
      () {
        final budgets = [
          // Agu..Sep cross-month budget (BR-15)
          _budget(
            id: 1,
            categoryId: 10,
            limit: 3000000,
            start: DateTime(2026, 8, 15),
            end: DateTime(2026, 9, 15),
          ),
          // Okt: overbudget (spent 4,8jt vs 4jt)
          _budget(
            id: 2,
            categoryId: 10,
            limit: 4000000,
            start: DateTime(2026, 10, 1),
            end: DateTime(2026, 10, 31),
          ),
          // Nov: 5,66jt vs 6,5jt => sisa 840rb
          _budget(
            id: 3,
            categoryId: 10,
            limit: 6500000,
            start: DateTime(2026, 11, 1),
            end: DateTime(2026, 11, 30),
          ),
        ];

        final transactions = [
          // Agu (cross-month)
          _tx(
            id: 't1',
            categoryId: 10,
            amount: 1200000,
            date: DateTime(2026, 8, 20),
          ),
          // Okt (overbudget + unbudgeted category + income)
          _tx(
            id: 't2',
            categoryId: 10,
            amount: 4800000,
            date: DateTime(2026, 10, 5),
          ),
          _tx(
            id: 't3',
            categoryId: 99,
            amount: 500000,
            date: DateTime(2026, 10, 10),
          ),
          _tx(
            id: 't4',
            categoryId: 10,
            amount: 9000000,
            date: DateTime(2026, 10, 12),
            type: TransactionType.income,
          ),
          // Nov (exact user example: 5,66jt / 6,5jt => sisa 840rb)
          _tx(
            id: 't5',
            categoryId: 10,
            amount: 5660000,
            date: DateTime(2026, 11, 18),
          ),
          // Des (no budget, falls back to totalExpense)
          _tx(
            id: 't6',
            categoryId: 42,
            amount: 750000,
            date: DateTime(2026, 12, 3),
          ),
        ];

        final originalBudgetIds = budgets.map((b) => b.id).toList();
        final originalTxIds = transactions.map((t) => t.id).toList();

        final result = BudgetHistoryCalculator.calculateMonthlyActivity(
          anchorMonth: DateTime(2027, 1),
          budgets: budgets,
          transactions: transactions,
        );

        expect(result, hasLength(6));
        expect(budgets.map((b) => b.id).toList(), originalBudgetIds);
        expect(transactions.map((t) => t.id).toList(), originalTxIds);

        expect(result.map((r) => shortMonthLabel(r.month)).toList(), [
          'Agu',
          'Sep',
          'Okt',
          'Nov',
          'Des',
          'Jan',
        ]);

        // Agu: cross-month budget included
        expect(result[0].hasBudget, isTrue);
        expect(result[0].totalLimit, 3000000);
        expect(result[0].spent, 1200000);
        expect(result[0].remaining, 1800000);

        // Sep: cross-month budget included, zero spent
        expect(result[1].hasBudget, isTrue);
        expect(result[1].totalLimit, 3000000);
        expect(result[1].spent, 0);
        expect(result[1].remaining, 3000000);

        // Okt: overbudget, ignores unbudgeted category and income
        expect(result[2].isOverBudget, isTrue);
        expect(result[2].spent, 4800000);
        expect(result[2].totalExpense, 5300000);
        expect(result[2].remaining, -800000);

        // Nov: 5,66jt vs 6,5jt => sisa 840rb
        expect(result[3].hasBudget, isTrue);
        expect(result[3].isOverBudget, isFalse);
        expect(result[3].spent, 5660000);
        expect(result[3].totalLimit, 6500000);
        expect(result[3].remaining, 840000);

        // Des: unbudgeted uses totalExpense
        expect(result[4].hasBudget, isFalse);
        expect(result[4].spent, 750000);
        expect(result[4].remaining, 0);

        // Jan: empty
        expect(result[5].hasBudget, isFalse);
        expect(result[5].spent, 0);
      },
    );
  });
}
