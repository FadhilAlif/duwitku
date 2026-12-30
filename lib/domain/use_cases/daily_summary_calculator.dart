import 'package:duwitku/domain/models/transaction.dart';

/// Ringkasan pemasukan & pengeluaran untuk satu hari kalender.
class DailySummary {
  const DailySummary({
    required this.day,
    required this.income,
    required this.expense,
  });

  final DateTime day;
  final double income;
  final double expense;
}

/// Label hari singkat Bahasa Indonesia, indeks 0 = Senin ... 6 = Minggu.
const List<String> kShortDayLabelsId = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

String shortDayLabel(DateTime day) => kShortDayLabelsId[day.weekday - 1];

/// Menghitung ringkasan harian untuk [days] hari terakhir (termasuk hari ini),
/// diurutkan dari yang terlama ke terbaru. Melintasi batas bulan dengan benar
/// karena hanya bergantung pada tanggal kalender, bukan bulan terpilih.
List<DailySummary> calculateDailySummaries(
  List<Transaction> transactions, {
  required DateTime today,
  int days = 7,
}) {
  final base = DateTime(today.year, today.month, today.day);
  final incomeByDay = <DateTime, double>{};
  final expenseByDay = <DateTime, double>{};

  for (final trx in transactions) {
    final d = trx.transactionDate;
    final key = DateTime(d.year, d.month, d.day);
    if (trx.type == TransactionType.income) {
      incomeByDay[key] = (incomeByDay[key] ?? 0) + trx.amount;
    } else {
      expenseByDay[key] = (expenseByDay[key] ?? 0) + trx.amount;
    }
  }

  return List.generate(days, (index) {
    final day = DateTime(base.year, base.month, base.day - (days - 1 - index));
    return DailySummary(
      day: day,
      income: incomeByDay[day] ?? 0,
      expense: expenseByDay[day] ?? 0,
    );
  });
}
