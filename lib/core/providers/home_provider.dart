import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Jumlah transaksi terbaru yang ditampilkan pada "Transaksi Terkini".
const int kHomeRecentTransactionsLimit = 5;

/// Bulan yang dipilih pada Beranda (selalu tanggal 1, jam 00:00).
///
/// Dipisahkan dari `transactionFilterProvider` agar filter layar Transaksi
/// tidak memengaruhi metrik Beranda (BR-07). Di-reset saat akun berganti (BR-16).
class HomeSelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    ref.watch(currentUserIdProvider);
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previousMonth() => state = DateTime(state.year, state.month - 1);

  void nextMonth() => state = DateTime(state.year, state.month + 1);
}

final homeSelectedMonthProvider =
    NotifierProvider<HomeSelectedMonthNotifier, DateTime>(
      HomeSelectedMonthNotifier.new,
    );

DateTime _monthStart(DateTime month) => DateTime(month.year, month.month);

DateTime _monthEnd(DateTime month) => DateTime(
  month.year,
  month.month + 1,
).subtract(const Duration(milliseconds: 1));

/// Transaksi pada bulan yang dipilih di Beranda.
final homeMonthTransactionsProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      final month = ref.watch(homeSelectedMonthProvider);
      return ref
          .watch(transactionRepositoryProvider)
          .getTransactionsStream(
            startDate: _monthStart(month),
            endDate: _monthEnd(month),
          );
    });

/// Anggaran aktif yang beririsan dengan bulan yang dipilih di Beranda (BR-07, BR-15, BR-16).
final homeMonthBudgetsProvider = StreamProvider.autoDispose<List<Budget>>((
  ref,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const <Budget>[]);

  final month = ref.watch(homeSelectedMonthProvider);
  return ref.watch(budgetRepositoryProvider).streamBudgets(month);
});

/// Transaksi bulan sebelum bulan terpilih (untuk persentase naik/turun).
final homePreviousMonthTransactionsProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      final month = ref.watch(homeSelectedMonthProvider);
      final previous = DateTime(month.year, month.month - 1);
      return ref
          .watch(transactionRepositoryProvider)
          .getTransactionsStream(
            startDate: _monthStart(previous),
            endDate: _monthEnd(previous),
          );
    });

/// Transaksi 7 hari terakhir (termasuk hari ini), lintas batas bulan.
final homeLast7DaysTransactionsProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day - 6);
      final end = DateTime(
        now.year,
        now.month,
        now.day + 1,
      ).subtract(const Duration(milliseconds: 1));
      return ref
          .watch(transactionRepositoryProvider)
          .getTransactionsStream(startDate: start, endDate: end);
    });

/// Transaksi terbaru (tanpa batas bulan) untuk daftar "Transaksi Terkini".
final homeRecentTransactionsProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      return ref
          .watch(transactionRepositoryProvider)
          .getRecentTransactionsStream(limit: kHomeRecentTransactionsLimit);
    });

/// Transaksi pada bulan kalender berjalan (tidak terpengaruh filter apa pun).
/// Dipakai indikator perubahan bulanan pada kartu dompet.
final currentMonthTransactionsProvider =
    StreamProvider.autoDispose<List<Transaction>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      final now = DateTime.now();
      final month = DateTime(now.year, now.month);
      return ref
          .watch(transactionRepositoryProvider)
          .getTransactionsStream(
            startDate: _monthStart(month),
            endDate: _monthEnd(month),
          );
    });
