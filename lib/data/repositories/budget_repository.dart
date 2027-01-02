import 'dart:async';

import 'package:duwitku/core/utils/supabase_realtime_stream.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BudgetRepository {
  BudgetRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String _formatDateOnly(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Stream<List<Budget>> streamBudgets(DateTime month) {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final monthStart = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0);
    final monthStartIso = _formatDateOnly(monthStart);
    final monthEndIso = _formatDateOnly(monthEnd);

    // Overlap inklusif di sisi server (BR-15), aman untuk kolom DATE maupun TIMESTAMPTZ.
    return createRealtimeQueryStream<List<Budget>>(
      client: _client,
      channelName: 'budgets_${userId}_$monthStartIso',
      subscriptions: [
        RealtimeTableSubscription(
          table: 'budgets',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
        ),
      ],
      fetcher: () async {
        final response = await _client
            .from('budgets')
            .select()
            .eq('user_id', userId)
            .lte('start_date', '${monthEndIso}T23:59:59.999Z')
            .gte('end_date', monthStartIso);

        return (response as List)
            .map((map) => Budget.fromJson(map as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Stream anggaran yang beririsan dengan rentang [startDate]..[endDate] (BR-15).
  Stream<List<Budget>> streamBudgetsInRange({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final startIso = _formatDateOnly(startDate);
    final endIso = _formatDateOnly(endDate);

    return createRealtimeQueryStream<List<Budget>>(
      client: _client,
      channelName: 'budgets_range_${userId}_${startIso}_$endIso',
      subscriptions: [
        RealtimeTableSubscription(
          table: 'budgets',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
        ),
      ],
      fetcher: () async {
        final response = await _client
            .from('budgets')
            .select()
            .eq('user_id', userId)
            .lte('start_date', '${endIso}T23:59:59.999Z')
            .gte('end_date', startIso);

        return (response as List)
            .map((map) => Budget.fromJson(map as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<List<Budget>> _fetchBudgetsOverlappingMonth(
    String userId,
    DateTime month,
  ) async {
    final monthStartIso = _formatDateOnly(DateTime(month.year, month.month, 1));
    final monthEndIso = _formatDateOnly(
      DateTime(month.year, month.month + 1, 0),
    );
    final response = await _client
        .from('budgets')
        .select()
        .eq('user_id', userId)
        .lte('start_date', '${monthEndIso}T23:59:59.999Z')
        .gte('end_date', monthStartIso);

    return (response as List)
        .map((map) => Budget.fromJson(map as Map<String, dynamic>))
        .toList();
  }

  /// Menyalin anggaran dari bulan terakhir sebelumnya ke [targetMonth],
  /// melewati kategori yang sudah memiliki anggaran pada [targetMonth].
  Future<int> copyLatestBudgetsToMonth(DateTime targetMonth) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final targetStart = DateTime(targetMonth.year, targetMonth.month, 1);
    final targetEnd = DateTime(targetMonth.year, targetMonth.month + 1, 0);
    final targetStartIso = _formatDateOnly(targetStart);
    final targetEndIso = _formatDateOnly(targetEnd);

    final existing = await _fetchBudgetsOverlappingMonth(userId, targetMonth);
    final existingCategoryIds = existing.map((b) => b.categoryId).toSet();

    final prevDay = targetStart.subtract(const Duration(days: 1));
    final prevDayIso = _formatDateOnly(prevDay);
    final priorResponse = await _client
        .from('budgets')
        .select()
        .eq('user_id', userId)
        .lte('end_date', '${prevDayIso}T23:59:59.999Z')
        .order('end_date', ascending: false);

    final priorBudgets = (priorResponse as List)
        .map((map) => Budget.fromJson(map as Map<String, dynamic>))
        .toList();
    if (priorBudgets.isEmpty) return 0;

    final latest = priorBudgets.first;
    final latestYear = latest.endDate.year;
    final latestMonth = latest.endDate.month;

    final seenCategories = <int>{...existingCategoryIds};
    final payloads = <Map<String, dynamic>>[];

    for (final budget in priorBudgets) {
      if (budget.endDate.year != latestYear ||
          budget.endDate.month != latestMonth) {
        continue;
      }
      if (!seenCategories.add(budget.categoryId)) continue;

      payloads.add({
        'user_id': userId,
        'category_id': budget.categoryId,
        'amount_limit': budget.amountLimit,
        'start_date': targetStartIso,
        'end_date': targetEndIso,
      });
    }

    if (payloads.isEmpty) return 0;

    await _client.from('budgets').insert(payloads);
    return payloads.length;
  }

  /// Menghapus seluruh anggaran yang beririsan dengan [month].
  Future<int> deleteBudgetsForMonth(DateTime month) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final existing = await _fetchBudgetsOverlappingMonth(userId, month);
    final ids = existing.map((b) => b.id).toList();
    if (ids.isEmpty) return 0;

    await _client
        .from('budgets')
        .delete()
        .eq('user_id', userId)
        .inFilter('id', ids);
    return ids.length;
  }

  Future<void> createBudget(Budget budget) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final data = budget.toJson();
    data['user_id'] = userId;
    await _client.from('budgets').insert(data);
  }

  Future<void> updateBudget(Budget budget) async {
    final data = budget.toJson();
    await _client.from('budgets').update(data).eq('id', budget.id);
  }

  Future<void> deleteBudget(int id) async {
    await _client.from('budgets').delete().eq('id', id);
  }
}
