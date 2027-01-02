import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/data/repositories/budget_repository.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/budget_cycle_mode.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/budget_history_calculator.dart';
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

/// Mode siklus anggaran (berulang tiap bulan vs mulai dari awal), persisten lokal.
class BudgetCycleModeNotifier extends Notifier<BudgetCycleMode> {
  @override
  BudgetCycleMode build() {
    ref.watch(currentUserIdProvider);
    final service = ref.watch(localPrefsServiceProvider);
    return service?.getBudgetCycleMode() ?? BudgetCycleMode.startFresh;
  }

  Future<void> setMode(BudgetCycleMode mode) async {
    state = mode;
    await ref.read(localPrefsServiceProvider)?.setBudgetCycleMode(mode);
  }
}

final budgetCycleModeProvider =
    NotifierProvider<BudgetCycleModeNotifier, BudgetCycleMode>(
      BudgetCycleModeNotifier.new,
    );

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

/// Stream anggaran 6 bulan terakhir berakhir di [budgetMonthProvider].
final budgetSixMonthBudgetsProvider = StreamProvider.autoDispose<List<Budget>>((
  ref,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const <Budget>[]);

  final selectedMonth = ref.watch(budgetMonthProvider);
  final range = BudgetHistoryCalculator.windowRange(selectedMonth);
  return ref
      .watch(budgetRepositoryProvider)
      .streamBudgetsInRange(startDate: range.start, endDate: range.end);
});

/// Stream transaksi 6 bulan terakhir berakhir di [budgetMonthProvider].
final budgetSixMonthTransactionsProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      final selectedMonth = ref.watch(budgetMonthProvider);
      final range = BudgetHistoryCalculator.windowRange(selectedMonth);
      return ref
          .watch(transactionRepositoryProvider)
          .getTransactionsStream(startDate: range.start, endDate: range.end);
    });

/// Orkestrasi rollover otomatis & aksi cepat siklus anggaran dengan anti-duplikat.
class BudgetRolloverController {
  BudgetRolloverController(this._ref);

  final Ref _ref;
  final Set<String> _inFlightKeys = <String>{};

  String _yearMonthKey(DateTime month) =>
      '${month.year}-${month.month.toString().padLeft(2, '0')}';

  bool _isSameCalendarMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  void _invalidateBudgetStreams() {
    _ref.invalidate(budgetsStreamProvider);
    _ref.invalidate(budgetSixMonthBudgetsProvider);
  }

  /// Menyalin otomatis anggaran bulan sebelumnya bila mode berulang aktif
  /// pada bulan berjalan dan belum pernah di-rollover untuk bulan ini.
  Future<int> maybeAutoRollover({
    required DateTime month,
    DateTime? now,
  }) async {
    final userId = _ref.read(currentUserIdProvider);
    if (userId == null) return 0;

    final mode = _ref.read(budgetCycleModeProvider);
    if (mode != BudgetCycleMode.recurringMonthly) return 0;

    final current = now ?? DateTime.now();
    if (!_isSameCalendarMonth(month, current)) return 0;

    final ymKey = _yearMonthKey(month);
    final prefs = _ref.read(localPrefsServiceProvider);
    if (prefs?.getLastBudgetRolloverMonth(userId) == ymKey) return 0;

    final flightKey = '$userId:$ymKey';
    if (!_inFlightKeys.add(flightKey)) return 0;

    try {
      final copied = await _ref
          .read(budgetRepositoryProvider)
          .copyLatestBudgetsToMonth(month);
      await prefs?.setLastBudgetRolloverMonth(userId, ymKey);
      if (copied > 0) {
        _invalidateBudgetStreams();
      }
      return copied;
    } finally {
      _inFlightKeys.remove(flightKey);
    }
  }

  Future<int> copyFromPreviousMonth(DateTime targetMonth) async {
    final copied = await _ref
        .read(budgetRepositoryProvider)
        .copyLatestBudgetsToMonth(targetMonth);
    if (copied > 0) {
      _invalidateBudgetStreams();
    }
    return copied;
  }

  Future<int> clearMonthBudgets(DateTime targetMonth, {DateTime? now}) async {
    final userId = _ref.read(currentUserIdProvider);
    final deleted = await _ref
        .read(budgetRepositoryProvider)
        .deleteBudgetsForMonth(targetMonth);
    final current = now ?? DateTime.now();
    if (userId != null && _isSameCalendarMonth(targetMonth, current)) {
      await _ref
          .read(localPrefsServiceProvider)
          ?.setLastBudgetRolloverMonth(userId, _yearMonthKey(targetMonth));
    }
    if (deleted > 0) {
      _invalidateBudgetStreams();
    }
    return deleted;
  }
}

final budgetRolloverControllerProvider = Provider<BudgetRolloverController>((
  ref,
) {
  ref.watch(currentUserIdProvider);
  return BudgetRolloverController(ref);
});
