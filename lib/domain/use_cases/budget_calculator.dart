/// Kalkulasi murni terkait anggaran (tanpa dependensi Flutter/Supabase).
class BudgetCalculator {
  const BudgetCalculator._();

  /// Sisa hari hingga [endDate] berdasarkan tanggal kalender saja (jam
  /// diabaikan, BR-15). Pada hari terakhir hasilnya 0; setelahnya negatif.
  static int daysRemaining({
    required DateTime endDate,
    required DateTime today,
  }) {
    final end = DateTime.utc(endDate.year, endDate.month, endDate.day);
    final now = DateTime.utc(today.year, today.month, today.day);
    return end.difference(now).inDays;
  }

  /// Hari terakhir pada bulan [month].
  static DateTime lastDayOfMonth(DateTime month) =>
      DateTime(month.year, month.month + 1, 0);

  /// Overlap inklusif dua rentang tanggal kalender (BR-15).
  static bool rangesOverlap({
    required DateTime startA,
    required DateTime endA,
    required DateTime startB,
    required DateTime endB,
  }) {
    DateTime d(DateTime x) => DateTime(x.year, x.month, x.day);
    return !d(startA).isAfter(d(endB)) && !d(endA).isBefore(d(startB));
  }
}
