import 'package:duwitku/core/utils/phone_normalizer.dart';
import 'package:duwitku/domain/use_cases/budget_calculator.dart';
import 'package:duwitku/domain/use_cases/daily_summary_calculator.dart';
import 'package:duwitku/domain/use_cases/wallet_assets_calculator.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/transaction_filter_state.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/data/services/receipt_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Wallet _wallet({
  required String id,
  required double balance,
  required bool isActive,
}) {
  return Wallet(
    id: id,
    userId: 'user-1',
    name: 'Wallet $id',
    initialBalance: balance,
    type: WalletType.bank,
    isActive: isActive,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

Transaction _transaction({
  required String id,
  required TransactionType type,
  required double amount,
  required DateTime date,
}) {
  return Transaction(
    id: id,
    userId: 'user-1',
    categoryId: 1,
    amount: amount,
    transactionDate: date,
    type: type,
    sourceType: SourceType.app,
    walletId: 'w-1',
  );
}

void main() {
  group('PhoneNormalizer (BR-10)', () {
    test('normalizes common Indonesian phone formats to 628...', () {
      expect(PhoneNormalizer.normalize('0812-3456-789'), '628123456789');
      expect(PhoneNormalizer.normalize('+62 812 3456 789'), '628123456789');
      expect(PhoneNormalizer.normalize('8123456789'), '628123456789');
      expect(PhoneNormalizer.normalize('  '), '');
      expect(PhoneNormalizer.normalize('abc-def'), '');
    });

    test('validates Indonesian mobile numbers', () {
      expect(PhoneNormalizer.isValid('628123456789'), isTrue);
      expect(PhoneNormalizer.isValid('628123456789012'), isTrue);
      expect(PhoneNormalizer.isValid('6281234'), isFalse);
      expect(PhoneNormalizer.isValid('08123456789'), isFalse);
      expect(PhoneNormalizer.isValid('62211234567'), isFalse);
    });
  });

  group('Transaction SourceType parsing (BR-14)', () {
    Map<String, dynamic> baseJson(Object? sourceType) => {
      'id': 'tx-1',
      'user_id': 'user-1',
      'category_id': 1,
      'amount': 25000,
      'transaction_date': '2026-12-30T08:00:00.000Z',
      'type': 'expense',
      'description': 'Kopi',
      'source_type': sourceType,
      'receipt_image_url': null,
      'wallet_id': 'w-1',
    };

    test('parses whatsapp source type', () {
      final tx = Transaction.fromJson(baseJson('whatsapp'));
      expect(tx.sourceType, SourceType.whatsapp);
      expect(tx.sourceType.toSnakeCase, 'whatsapp');
    });

    test('falls back safely to app for unknown or null source type', () {
      expect(
        Transaction.fromJson(baseJson('telegram')).sourceType,
        SourceType.app,
      );
      expect(Transaction.fromJson(baseJson(null)).sourceType, SourceType.app);
    });
  });

  group('TransactionFilterState.copyWith', () {
    final range = DateTimeRange(
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31, 23, 59, 59),
    );

    test('retains amountRange when omitted and clears when null is passed', () {
      final initial = TransactionFilterState(
        dateRange: range,
        amountRange: const RangeValues(10000, 50000),
      );

      final kept = initial.copyWith(searchQuery: 'kopi');
      expect(kept.amountRange, const RangeValues(10000, 50000));
      expect(kept.searchQuery, 'kopi');

      final cleared = initial.copyWith(amountRange: null);
      expect(cleared.amountRange, isNull);
    });
  });

  group('WalletAssetsCalculator (BR-06)', () {
    test('sums only active wallets and returns 0 when empty', () {
      expect(WalletAssetsCalculator.calculateTotalActiveAssets([]), 0.0);

      final wallets = [
        _wallet(id: '1', balance: 500000, isActive: true),
        _wallet(id: '2', balance: 250000, isActive: false),
        _wallet(id: '3', balance: 150000, isActive: true),
      ];
      expect(
        WalletAssetsCalculator.calculateTotalActiveAssets(wallets),
        650000.0,
      );
    });
  });

  group('BudgetCalculator (BR-15)', () {
    test('computes daysRemaining using calendar dates without time-of-day', () {
      final endDate = DateTime(2026, 12, 31);
      expect(
        BudgetCalculator.daysRemaining(
          endDate: endDate,
          today: DateTime(2026, 12, 31, 23, 59),
        ),
        0,
      );
      expect(
        BudgetCalculator.daysRemaining(
          endDate: endDate,
          today: DateTime(2026, 12, 30, 23, 59),
        ),
        1,
      );
      expect(
        BudgetCalculator.daysRemaining(
          endDate: endDate,
          today: DateTime(2027, 1, 1, 0, 1),
        ),
        -1,
      );
    });

    test('checks inclusive calendar range overlap', () {
      expect(
        BudgetCalculator.rangesOverlap(
          startA: DateTime(2026, 12, 1),
          endA: DateTime(2026, 12, 15, 23, 59),
          startB: DateTime(2026, 12, 15),
          endB: DateTime(2026, 12, 31),
        ),
        isTrue,
      );
      expect(
        BudgetCalculator.rangesOverlap(
          startA: DateTime(2026, 12, 1),
          endA: DateTime(2026, 12, 10),
          startB: DateTime(2026, 12, 11),
          endB: DateTime(2026, 12, 31),
        ),
        isFalse,
      );
    });
  });

  group('calculateDailySummaries & shortDayLabel', () {
    test('spans month and year boundaries and aggregates totals per day', () {
      final today = DateTime(2026, 1, 2, 14, 30);
      final txs = [
        _transaction(
          id: '1',
          type: TransactionType.income,
          amount: 100000,
          date: DateTime(2025, 12, 27, 9, 0),
        ),
        _transaction(
          id: '2',
          type: TransactionType.expense,
          amount: 35000,
          date: DateTime(2025, 12, 31, 21, 0),
        ),
        _transaction(
          id: '3',
          type: TransactionType.expense,
          amount: 15000,
          date: DateTime(2025, 12, 31, 8, 0),
        ),
        _transaction(
          id: '4',
          type: TransactionType.expense,
          amount: 20000,
          date: DateTime(2026, 1, 2, 18, 0),
        ),
        _transaction(
          id: '5',
          type: TransactionType.income,
          amount: 999999,
          date: DateTime(2025, 12, 26, 23, 59),
        ),
      ];

      final summaries = calculateDailySummaries(txs, today: today);
      expect(summaries, hasLength(7));
      expect(summaries.first.day, DateTime(2025, 12, 27));
      expect(summaries.first.income, 100000);
      expect(summaries[4].day, DateTime(2025, 12, 31));
      expect(summaries[4].expense, 50000);
      expect(summaries.last.day, DateTime(2026, 1, 2));
      expect(summaries.last.expense, 20000);
    });

    test('maps weekdays to Indonesian short labels', () {
      // 2026-12-28 is Monday
      final labels = List.generate(
        7,
        (i) => shortDayLabel(DateTime(2026, 12, 28 + i)),
      );
      expect(labels, ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']);
    });
  });

  group('ReceiptService.extractStoragePath (BR-13)', () {
    test('extracts storage path from public URL with optional query params', () {
      expect(
        ReceiptService.extractStoragePath(
          'https://abc.supabase.co/storage/v1/object/public/duwitku-receipt/user-1/receipt-1.jpg',
        ),
        'user-1/receipt-1.jpg',
      );
      expect(
        ReceiptService.extractStoragePath(
          'https://abc.supabase.co/storage/v1/object/public/duwitku-receipt/user%201/file.jpg?download=true',
        ),
        'user 1/file.jpg',
      );
      expect(
        ReceiptService.extractStoragePath(
          'https://abc.supabase.co/storage/v1/object/public/other-bucket/user-1/file.jpg',
        ),
        isNull,
      );
      expect(
        ReceiptService.extractStoragePath('https://example.com/no-match.jpg'),
        isNull,
      );
    });
  });
}
