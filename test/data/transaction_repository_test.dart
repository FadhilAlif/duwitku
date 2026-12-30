import 'dart:async';

import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/data/repositories/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/mock_supabase.dart';

Map<String, dynamic> _txRow({
  required String id,
  String walletId = 'w-1',
  double amount = 25000,
  String type = 'expense',
  String sourceType = 'app',
  String date = '2026-12-20T10:00:00.000Z',
}) {
  return {
    'id': id,
    'user_id': 'user-1',
    'category_id': 2,
    'amount': amount,
    'transaction_date': date,
    'type': type,
    'description': 'Transaksi $id',
    'source_type': sourceType,
    'receipt_image_url': null,
    'wallet_id': walletId,
  };
}

Transaction _tx({
  String id = 'tx-1',
  String walletId = 'w-1',
  double amount = 50000,
  TransactionType type = TransactionType.expense,
  SourceType sourceType = SourceType.receiptScan,
}) {
  return Transaction(
    id: id,
    userId: 'user-1',
    categoryId: 2,
    amount: amount,
    transactionDate: DateTime.utc(2026, 12, 20, 10, 0, 0, 123, 456),
    type: type,
    description: 'Makan siang',
    sourceType: sourceType,
    receiptImageUrl: 'https://example.com/r.jpg',
    walletId: walletId,
  );
}

void main() {
  late SupabaseTestHarness harness;
  late TransactionRepository repository;

  setUp(() {
    harness = SupabaseTestHarness();
    repository = TransactionRepository(client: harness.client);
  });

  group('TransactionRepository authentication guards', () {
    setUp(() => harness.setUnauthenticated());

    test(
      'throws on authenticated operations and returns 0 for max amount',
      () async {
        final start = DateTime(2026, 12, 1);
        final end = DateTime(2026, 12, 31);

        expect(
          () =>
              repository.getTransactionsStream(startDate: start, endDate: end),
          throwsException,
        );
        expect(() => repository.getRecentTransactionsStream(), throwsException);
        expect(
          () => repository.getTransactionsByWalletStream('w-1'),
          throwsException,
        );
        expect(() => repository.addTransaction(_tx()), throwsException);
        expect(() => repository.addTransactions([_tx()]), throwsException);
        expect(() => repository.updateTransaction(_tx()), throwsException);
        expect(() => repository.deleteTransaction('tx-1'), throwsException);
        expect(await repository.getMaxTransactionAmount(), 0.0);
      },
    );
  });

  group('TransactionRepository atomic RPC mutations', () {
    setUp(() => harness.setAuthenticated('user-1'));

    test(
      'addTransaction invokes create_transaction_atomic with exact params',
      () async {
        Map<String, dynamic>? captured;
        harness.stubRpc('create_transaction_atomic', (params) async {
          captured = params;
          return null;
        });

        await repository.addTransaction(_tx());

        expect(captured, {
          'p_id': 'tx-1',
          'p_category_id': 2,
          'p_wallet_id': 'w-1',
          'p_amount': 50000.0,
          'p_transaction_date': '2026-12-20T10:00:00.123Z',
          'p_type': 'expense',
          'p_description': 'Makan siang',
          'p_source_type': 'receipt_scan',
          'p_receipt_image_url': 'https://example.com/r.jpg',
        });
      },
    );

    test(
      'addTransactions skips RPC on empty list and batches non-empty list',
      () async {
        var calls = 0;
        Map<String, dynamic>? captured;
        harness.stubRpc('create_transactions_batch_atomic', (params) async {
          calls++;
          captured = params;
          return null;
        });

        await repository.addTransactions(const []);
        expect(calls, 0);

        await repository.addTransactions([_tx(id: 'a'), _tx(id: '')]);
        expect(calls, 1);
        final items = captured!['p_items'] as List;
        expect(items, hasLength(2));
        expect((items[0] as Map)['id'], 'a');
        expect((items[1] as Map)['id'], isNull);
      },
    );

    test('updateTransaction and deleteTransaction call atomic RPCs', () async {
      Map<String, dynamic>? updateParams;
      Map<String, dynamic>? deleteParams;
      harness.stubRpc('update_transaction_atomic', (params) async {
        updateParams = params;
        return null;
      });
      harness.stubRpc('delete_transaction_atomic', (params) async {
        deleteParams = params;
        return null;
      });

      await repository.updateTransaction(_tx(id: 'tx-9', amount: 75000));
      await repository.deleteTransaction('tx-9');

      expect(updateParams!['p_id'], 'tx-9');
      expect(updateParams!['p_amount'], 75000.0);
      expect(deleteParams, {'p_id': 'tx-9'});
    });
  });

  group('TransactionRepository server-filtered realtime streams', () {
    setUp(() => harness.setAuthenticated('user-1'));

    test(
      'getTransactionsStream filters date range, listens to DELETE, refetches, and cleans up',
      () async {
        final table = FakeSupabaseQueryBuilder(
          selectResult: [
            _txRow(id: '1'),
            _txRow(id: '2', sourceType: 'whatsapp'),
          ],
        );
        harness.stubTable('transactions', table);

        final stream = repository.getTransactionsStream(
          startDate: DateTime.utc(2026, 12, 1),
          endDate: DateTime.utc(2026, 12, 31, 23, 59, 59),
        );

        final received = <List<Transaction>>[];
        final sub = stream.listen(received.add);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(received, hasLength(1));
        expect(received.first.map((t) => t.id).toList(), ['1', '2']);
        expect(received.first.last.sourceType, SourceType.whatsapp);

        final query = table.queries.single;
        expect(query.filters, contains('eq:user_id=user-1'));
        expect(
          query.filters,
          contains('gte:transaction_date=2026-12-01T00:00:00.000Z'),
        );
        expect(
          query.filters,
          contains('lte:transaction_date=2026-12-31T23:59:59.000Z'),
        );
        expect(query.orders, ['transaction_date:desc']);

        // Harus ada langganan filtered ALL dan unfiltered DELETE.
        expect(harness.channel.subscribed, isTrue);
        expect(
          harness.channel.subscriptions.any(
            (s) => s.event == PostgresChangeEvent.all && s.filter != null,
          ),
          isTrue,
        );
        expect(
          harness.channel.subscriptions.any(
            (s) => s.event == PostgresChangeEvent.delete && s.filter == null,
          ),
          isTrue,
        );

        // Simulasikan perubahan realtime DELETE -> debounce 150ms -> refetch.
        table.selectResult = [_txRow(id: '1')];
        harness.channel.triggerChange(event: PostgresChangeEvent.delete);
        await Future<void>.delayed(const Duration(milliseconds: 250));

        expect(received.length, greaterThanOrEqualTo(2));
        expect(received.last.map((t) => t.id).toList(), ['1']);

        await sub.cancel();
        verify(() => harness.client.removeChannel(harness.channel)).called(1);
      },
    );

    test('getRecentTransactionsStream applies server-side limit', () async {
      final table = FakeSupabaseQueryBuilder(
        selectResult: [_txRow(id: 'recent')],
      );
      harness.stubTable('transactions', table);

      final result = await repository
          .getRecentTransactionsStream(limit: 5)
          .first;

      expect(result, hasLength(1));
      expect(table.queries.single.limitValue, 5);
      expect(table.queries.single.orders, ['transaction_date:desc']);
    });

    test('getTransactionsByWalletStream filters by wallet_id', () async {
      final table = FakeSupabaseQueryBuilder(
        selectResult: [_txRow(id: 'w-tx', walletId: 'wallet-abc')],
      );
      harness.stubTable('transactions', table);

      final result = await repository
          .getTransactionsByWalletStream('wallet-abc')
          .first;

      expect(result.single.walletId, 'wallet-abc');
      expect(table.queries.single.filters, contains('eq:wallet_id=wallet-abc'));
    });

    test(
      'getMaxTransactionAmount returns parsed value, 0 on null, 0 on error',
      () async {
        final withRow = FakeSupabaseQueryBuilder(
          maybeSingleResult: {'amount': 450000},
          hasMaybeSingleResult: true,
        );
        harness.stubTable('transactions', withRow);
        expect(await repository.getMaxTransactionAmount(), 450000.0);

        final empty = FakeSupabaseQueryBuilder(
          maybeSingleResult: null,
          hasMaybeSingleResult: true,
        );
        harness.stubTable('transactions', empty);
        expect(await repository.getMaxTransactionAmount(), 0.0);

        final failing = FakeSupabaseQueryBuilder(
          selectError: Exception('boom'),
        );
        harness.stubTable('transactions', failing);
        expect(await repository.getMaxTransactionAmount(), 0.0);
      },
    );
  });
}
