import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/data/repositories/budget_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for the BudgetRepository
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(client: ref.watch(supabaseClientProvider));
});

// State Notifier for the selected month
class BudgetMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    // BR-16: reset bulan terpilih saat akun berganti.
    ref.watch(currentUserIdProvider);
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void setMonth(DateTime month) {
    state = month;
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1, 1);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1, 1);
  }
}

final budgetMonthProvider = NotifierProvider<BudgetMonthNotifier, DateTime>(() {
  return BudgetMonthNotifier();
});

// StreamProvider for budgets based on the selected month
final budgetsStreamProvider = StreamProvider.autoDispose<List<Budget>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const <Budget>[]);

  final budgetRepository = ref.watch(budgetRepositoryProvider);
  final selectedMonth = ref.watch(budgetMonthProvider);
  return budgetRepository.streamBudgets(selectedMonth);
});

// StreamProvider for transactions based on the selected budget month
final budgetTransactionsStreamProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      final transactionRepository = ref.watch(transactionRepositoryProvider);
      final selectedMonth = ref.watch(budgetMonthProvider);

      final startDate = DateTime(selectedMonth.year, selectedMonth.month, 1);
      final endDate = DateTime(
        selectedMonth.year,
        selectedMonth.month + 1,
        0,
        23,
        59,
        59,
      );

      return transactionRepository.getTransactionsStream(
        startDate: startDate,
        endDate: endDate,
      );
    });
