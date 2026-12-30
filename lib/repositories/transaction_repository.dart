import 'dart:async';

import 'package:duwitku/models/transaction.dart';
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

    // Workaround: Filter client-side if the analyzer has issues with Supabase builder methods.
    return _client
        .from('transactions')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('transaction_date', ascending: false)
        .map((maps) {
          final transactions = maps
              .map((map) => Transaction.fromJson(map))
              .toList();
          return transactions.where((trx) {
            return !trx.transactionDate.isBefore(startDate) &&
                !trx.transactionDate.isAfter(endDate);
          }).toList();
        });
  }

  Stream<List<Transaction>> getTransactionsByWalletStream(String walletId) {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    return _client
        .from('transactions')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('transaction_date', ascending: false)
        .map((maps) {
          final transactions = maps
              .map((map) => Transaction.fromJson(map))
              .toList();
          return transactions.where((t) => t.walletId == walletId).toList();
        });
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
