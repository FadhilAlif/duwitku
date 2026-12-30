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
