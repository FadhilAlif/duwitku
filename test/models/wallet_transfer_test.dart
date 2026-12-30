import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet_transfer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WalletTransfer', () {
    final createdAtUtc = DateTime.utc(2026, 12, 30, 10, 30);

    test('fromJson and toJson preserve core fields and UTC timestamp', () {
      final json = {
        'id': 'tr-001',
        'user_id': 'user-001',
        'from_wallet_id': 'wallet-a',
        'to_wallet_id': 'wallet-b',
        'amount': 250000,
        'note': 'Top up e-wallet',
        'created_at': createdAtUtc.toIso8601String(),
      };

      final transfer = WalletTransfer.fromJson(json);

      expect(transfer.id, 'tr-001');
      expect(transfer.userId, 'user-001');
      expect(transfer.fromWalletId, 'wallet-a');
      expect(transfer.toWalletId, 'wallet-b');
      expect(transfer.amount, 250000.0);
      expect(transfer.note, 'Top up e-wallet');
      expect(transfer.createdAt.toUtc(), createdAtUtc);

      final output = transfer.toJson();
      expect(output['user_id'], 'user-001');
      expect(output['from_wallet_id'], 'wallet-a');
      expect(output['to_wallet_id'], 'wallet-b');
      expect(output['amount'], 250000.0);
      expect(output['note'], 'Top up e-wallet');
      expect(output['created_at'], createdAtUtc.toIso8601String());
    });

    test('copyWith allows clearing nullable note explicitly', () {
      final original = WalletTransfer(
        id: 'tr-002',
        userId: 'user-001',
        fromWalletId: 'wallet-a',
        toWalletId: 'wallet-b',
        amount: 50000,
        note: 'Catatan awal',
        createdAt: createdAtUtc.toLocal(),
      );

      final updatedAmount = original.copyWith(amount: 75000);
      expect(updatedAmount.note, 'Catatan awal');
      expect(updatedAmount.amount, 75000);

      final clearedNote = original.copyWith(note: null);
      expect(clearedNote.note, isNull);
    });

    test('equality and hashCode compare all fields by value', () {
      final localTime = createdAtUtc.toLocal();
      final a = WalletTransfer(
        id: 'tr-003',
        userId: 'user-001',
        fromWalletId: 'wallet-a',
        toWalletId: 'wallet-b',
        amount: 100000,
        note: 'Transfer tabungan',
        createdAt: localTime,
      );
      final b = WalletTransfer(
        id: 'tr-003',
        userId: 'user-001',
        fromWalletId: 'wallet-a',
        toWalletId: 'wallet-b',
        amount: 100000,
        note: 'Transfer tabungan',
        createdAt: localTime,
      );
      final c = b.copyWith(amount: 150000);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('ReceiptItem', () {
    test('fromJson parses income and nullable fields safely', () {
      final item = ReceiptItem.fromJson({
        'description': 'Bonus Freelance',
        'amount': 1500000,
        'type': 'income',
        'category_id': 7,
        'wallet_id': 'wallet-bca',
      });

      expect(item.description, 'Bonus Freelance');
      expect(item.amount, 1500000.0);
      expect(item.type, TransactionType.income);
      expect(item.categoryId, 7);
      expect(item.walletId, 'wallet-bca');
    });

    test('fromJson defaults unknown type to expense', () {
      final item = ReceiptItem.fromJson({
        'description': 'Kopi Susu',
        'amount': 18000,
        'type': 'other',
        'category_id': null,
        'wallet_id': null,
      });

      expect(item.type, TransactionType.expense);
      expect(item.categoryId, isNull);
      expect(item.walletId, isNull);
    });
  });
}
