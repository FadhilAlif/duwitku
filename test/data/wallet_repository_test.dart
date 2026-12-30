import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/data/repositories/wallet_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mock_supabase.dart';

Wallet _wallet({String id = 'w-1', double balance = 100000}) {
  return Wallet(
    id: id,
    userId: 'old-user',
    name: 'BCA',
    initialBalance: balance,
    type: WalletType.bank,
    isActive: true,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  late SupabaseTestHarness harness;
  late WalletRepository repository;

  setUp(() {
    harness = SupabaseTestHarness();
    repository = WalletRepository(client: harness.client);
  });

  group('WalletRepository authentication guards', () {
    setUp(() => harness.setUnauthenticated());

    test('throws when unauthenticated', () {
      expect(() => repository.getWalletsStream(), throwsException);
      expect(() => repository.getTransfersStream(), throwsException);
      expect(() => repository.addWallet(_wallet()), throwsException);
      expect(
        () => repository.transferFunds(
          fromWalletId: 'w-1',
          toWalletId: 'w-2',
          amount: 10000,
        ),
        throwsException,
      );
    });
  });

  group('WalletRepository CRUD and streams', () {
    setUp(() => harness.setAuthenticated('user-1'));

    test('getWalletsStream emits parsed wallets filtered by user_id', () async {
      final table = FakeSupabaseQueryBuilder(
        streamEvents: Stream.value([
          {
            'id': 'w-1',
            'user_id': 'user-1',
            'name': 'Dompet Utama',
            'initial_balance': 250000,
            'type': 'bank',
            'is_active': true,
            'created_at': '2026-01-01T00:00:00.000Z',
          },
        ]),
      );
      harness.stubTable('wallets', table);

      final wallets = await repository.getWalletsStream().first;
      expect(wallets, hasLength(1));
      expect(wallets.single.name, 'Dompet Utama');
      expect(table.queries.single.filters, contains('eq:user_id=user-1'));
      expect(table.queries.single.orders, ['created_at:asc']);
    });

    test(
      'getTransfersStream emits parsed transfers descending by created_at',
      () async {
        final table = FakeSupabaseQueryBuilder(
          streamEvents: Stream.value([
            {
              'id': 'tr-1',
              'user_id': 'user-1',
              'from_wallet_id': 'w-1',
              'to_wallet_id': 'w-2',
              'amount': 50000,
              'note': 'Top up',
              'created_at': '2026-12-30T08:00:00.000Z',
            },
          ]),
        );
        harness.stubTable('wallet_transfers', table);

        final transfers = await repository.getTransfersStream().first;
        expect(transfers.single.id, 'tr-1');
        expect(transfers.single.note, 'Top up');
        expect(table.queries.single.orders, ['created_at:desc']);
      },
    );

    test(
      'addWallet injects user_id, updateWallet strips user_id/created_at, deleteWallet filters id',
      () async {
        final table = FakeSupabaseQueryBuilder();
        harness.stubTable('wallets', table);

        await repository.addWallet(_wallet());
        await repository.updateWallet(_wallet(id: 'w-9'));
        await repository.deleteWallet('w-9');

        final inserted = table.insertedPayloads.single as Map<String, dynamic>;
        expect(inserted['user_id'], 'user-1');

        final updated = table.updatedPayloads.single;
        expect(updated.containsKey('user_id'), isFalse);
        expect(updated.containsKey('created_at'), isFalse);
        expect(table.queries[1].filters, contains('eq:id=w-9'));

        expect(table.deleteCount, 1);
        expect(table.queries[2].filters, contains('eq:id=w-9'));
      },
    );
  });

  group('WalletRepository.transferFunds (BR-05)', () {
    setUp(() => harness.setAuthenticated('user-1'));

    test(
      'rejects invalid amount or identical source/target without calling RPC',
      () async {
        await expectLater(
          repository.transferFunds(
            fromWalletId: 'w-1',
            toWalletId: 'w-2',
            amount: 0,
          ),
          throwsException,
        );
        await expectLater(
          repository.transferFunds(
            fromWalletId: 'w-1',
            toWalletId: 'w-1',
            amount: 50000,
          ),
          throwsException,
        );
        verifyNever(
          () => harness.client.rpc<dynamic>(
            any(),
            params: any(named: 'params'),
            get: any(named: 'get'),
          ),
        );
      },
    );

    test(
      'trims note, converts blank to null, calls RPC, and parses result',
      () async {
        Map<String, dynamic>? captured;
        harness.stubRpc('transfer_funds_atomic', (params) async {
          captured = params;
          return {
            'id': 'tr-10',
            'user_id': 'user-1',
            'from_wallet_id': 'w-1',
            'to_wallet_id': 'w-2',
            'amount': 120000,
            'note': null,
            'created_at': '2026-12-30T09:00:00.000Z',
          };
        });

        final transfer = await repository.transferFunds(
          fromWalletId: 'w-1',
          toWalletId: 'w-2',
          amount: 120000,
          note: '   ',
        );

        expect(captured, {
          'p_from_wallet_id': 'w-1',
          'p_to_wallet_id': 'w-2',
          'p_amount': 120000.0,
          'p_note': null,
        });
        expect(transfer.id, 'tr-10');
        expect(transfer.amount, 120000);
        expect(transfer.note, isNull);
      },
    );
  });
}
