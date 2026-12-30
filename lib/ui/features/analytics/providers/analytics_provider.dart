import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Filter granularitas tren Analitik (harian / mingguan), reset saat ganti akun (BR-16).
class AnalyticsGranularityNotifier extends Notifier<AnalyticsGranularity> {
  @override
  AnalyticsGranularity build() {
    ref.watch(currentUserIdProvider);
    return AnalyticsGranularity.daily;
  }

  void setGranularity(AnalyticsGranularity granularity) => state = granularity;
}

final analyticsGranularityProvider =
    NotifierProvider<AnalyticsGranularityNotifier, AnalyticsGranularity>(
      AnalyticsGranularityNotifier.new,
    );

/// Bulan yang dipilih pada tab Analitik, reset saat ganti akun (BR-16).
class AnalyticsDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    ref.watch(currentUserIdProvider);
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void setMonth(DateTime month) => state = DateTime(month.year, month.month);

  void previousMonth() => state = DateTime(state.year, state.month - 1);

  void nextMonth() => state = DateTime(state.year, state.month + 1);
}

final analyticsDateProvider = NotifierProvider<AnalyticsDateNotifier, DateTime>(
  AnalyticsDateNotifier.new,
);

/// Transaksi server-filtered berdasarkan rentang tanggal Analitik.
final analyticsTransactionsProvider = StreamProvider.family
    .autoDispose<List<Transaction>, DateTimeRange>((ref, range) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <Transaction>[]);

      return ref
          .watch(transactionRepositoryProvider)
          .getTransactionsStream(startDate: range.start, endDate: range.end);
    });
