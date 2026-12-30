import 'dart:async';

import 'package:duwitku/core/utils/supabase_realtime_stream.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionRepository {
  final SupabaseClient _client;

  TransactionRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  String _formatUtcMillis(DateTime date) {
    final utcDate = date.toUtc();
    return utcDate.toIso8601String().replaceAllMapped(
      RegExp(r'\.(\d{3})\d*Z$'),
      (match) => '.${match.group(1)}Z',
    );
  }

  Stream<List<Transaction>> getTransactionsStream({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final startIso = _formatUtcMillis(startDate);
    final endIso = _formatUtcMillis(endDate);

    return createRealtimeQueryStream<List<Transaction>>(
      client: _client,
      channelName: 'transactions_range_$userId',
      subscriptions: [
        RealtimeTableSubscription(
          table: 'transactions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
        ),
      ],
      fetcher: () async {
        final response = await _client
            .from('transactions')
            .select()
            .eq('user_id', userId)
            .gte('transaction_date', startIso)
            .lte('transaction_date', endIso)
            .order('transaction_date', ascending: false);

        return (response as List)
            .map((map) => Transaction.fromJson(map as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Stream [limit] transaksi terbaru (tanpa batas tanggal), difilter di server.
  Stream<List<Transaction>> getRecentTransactionsStream({int limit = 10}) {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    return createRealtimeQueryStream<List<Transaction>>(
      client: _client,
      channelName: 'transactions_recent_$userId',
      subscriptions: [
        RealtimeTableSubscription(
          table: 'transactions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
        ),
      ],
      fetcher: () async {
        final response = await _client
            .from('transactions')
            .select()
            .eq('user_id', userId)
            .order('transaction_date', ascending: false)
            .limit(limit);

        return (response as List)
            .map((map) => Transaction.fromJson(map as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Stream<List<Transaction>> getTransactionsByWalletStream(String walletId) {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    return createRealtimeQueryStream<List<Transaction>>(
      client: _client,
      channelName: 'transactions_wallet_${userId}_$walletId',
      subscriptions: [
        RealtimeTableSubscription(
          table: 'transactions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
        ),
      ],
      fetcher: () async {
        final response = await _client
            .from('transactions')
            .select()
            .eq('user_id', userId)
            .eq('wallet_id', walletId)
            .order('transaction_date', ascending: false);

        return (response as List)
            .map((map) => Transaction.fromJson(map as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<void> addTransaction(Transaction transaction) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    await _client.rpc(
      'create_transaction_atomic',
      params: {
        'p_id': transaction.id.isNotEmpty ? transaction.id : null,
        'p_category_id': transaction.categoryId,
        'p_wallet_id': transaction.walletId,
        'p_amount': transaction.amount,
        'p_transaction_date': _formatUtcMillis(transaction.transactionDate),
        'p_type': transaction.type.name,
        'p_description': transaction.description,
        'p_source_type': transaction.sourceType.toSnakeCase,
        'p_receipt_image_url': transaction.receiptImageUrl,
      },
    );
  }

  Future<void> addTransactions(List<Transaction> transactions) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    if (transactions.isEmpty) return;

    final items = transactions.map((trx) {
      return {
        'id': trx.id.isNotEmpty ? trx.id : null,
        'category_id': trx.categoryId,
        'wallet_id': trx.walletId,
        'amount': trx.amount,
        'transaction_date': _formatUtcMillis(trx.transactionDate),
        'type': trx.type.name,
        'description': trx.description,
        'source_type': trx.sourceType.toSnakeCase,
        'receipt_image_url': trx.receiptImageUrl,
      };
    }).toList();

    await _client.rpc(
      'create_transactions_batch_atomic',
      params: {'p_items': items},
    );
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    await _client.rpc(
      'update_transaction_atomic',
      params: {
        'p_id': transaction.id,
        'p_category_id': transaction.categoryId,
        'p_wallet_id': transaction.walletId,
        'p_amount': transaction.amount,
        'p_transaction_date': _formatUtcMillis(transaction.transactionDate),
        'p_type': transaction.type.name,
        'p_description': transaction.description,
        'p_source_type': transaction.sourceType.toSnakeCase,
        'p_receipt_image_url': transaction.receiptImageUrl,
      },
    );
  }

  Future<void> deleteTransaction(String id) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    await _client.rpc('delete_transaction_atomic', params: {'p_id': id});
  }

  Future<double> getMaxTransactionAmount() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 0;

    try {
      final response = await _client
          .from('transactions')
          .select('amount')
          .eq('user_id', userId)
          .order('amount', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return 0;
      return (response['amount'] as num).toDouble();
    } catch (e) {
      return 0;
    }
  }
}
