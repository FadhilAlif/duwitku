import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/use_cases/financial_context_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final categories = [
    Category(id: 1, name: 'Makan', type: CategoryType.expense, isDefault: true),
    Category(
      id: 2,
      name: 'Transport',
      type: CategoryType.expense,
      isDefault: true,
    ),
    Category(id: 3, name: 'Gaji', type: CategoryType.income, isDefault: true),
  ];

  test(
    'buildContext summarizes active wallets (BR-06), cashflow, budgets (BR-15), and recent tx',
    () {
      final wallets = [
        Wallet(
          id: 'w1',
          userId: 'u1',
          name: 'BCA',
          initialBalance: 1500000,
          type: WalletType.bank,
          isActive: true,
        ),
        Wallet(
          id: 'w2',
          userId: 'u1',
          name: 'Dompet Lama',
          initialBalance: 9000000,
          type: WalletType.cash,
          isActive: false,
        ),
      ];

      final transactions = [
        Transaction(
          id: 't1',
          userId: 'u1',
          categoryId: 3,
          walletId: 'w1',
          amount: 5000000,
          transactionDate: DateTime(2027, 1, 1),
          type: TransactionType.income,
          sourceType: SourceType.app,
          description: 'Gaji Januari',
        ),
        Transaction(
          id: 't2',
          userId: 'u1',
          categoryId: 1,
          walletId: 'w1',
          amount: 600000,
          transactionDate: DateTime(2027, 1, 2),
          type: TransactionType.expense,
          sourceType: SourceType.app,
          description: 'Makan luar',
        ),
        Transaction(
          id: 't3',
          userId: 'u1',
          categoryId: 2,
          walletId: 'w1',
          amount: 90000,
          transactionDate: DateTime(2027, 1, 3),
          type: TransactionType.expense,
          sourceType: SourceType.app,
          description: 'Ojek online',
        ),
      ];

      final budgets = [
        Budget(
          id: 10,
          userId: 'u1',
          categoryId: 1,
          amountLimit: 500000,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 31),
        ),
        Budget(
          id: 11,
          userId: 'u1',
          categoryId: 2,
          amountLimit: 100000,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 31),
        ),
      ];

      final output = FinancialContextBuilder.buildContext(
        wallets: wallets,
        monthTransactions: transactions,
        recentTransactions: transactions,
        budgets: budgets,
        categories: categories,
        referenceMonth: DateTime(2027, 1, 1),
      );

      expect(output, contains('Periode: 2027-01'));
      expect(output, contains('Total Aset Aktif: Rp 1.500.000'));
      expect(output, isNot(contains('Dompet Lama')));
      expect(output, contains('Pemasukan: Rp 5.000.000'));
      expect(output, contains('Pengeluaran: Rp 690.000'));
      expect(output, contains('Arus Kas Bersih: Rp 4.310.000'));
      expect(output, contains('Makan: Rp 600.000'));
      expect(output, contains('melebihi batas'));
      expect(output, contains('waspada'));
      expect(output, contains('Ojek online'));
      expect(output, isNot(contains('@')));
    },
  );

  test(
    'buildContext handles empty data cleanly and caps recent transactions at 15',
    () {
      final empty = FinancialContextBuilder.buildContext(
        wallets: const [],
        monthTransactions: const [],
        recentTransactions: const [],
        budgets: const [],
        categories: const [],
        referenceMonth: DateTime(2027, 1, 1),
      );
      expect(empty, contains('Total Aset Aktif: Rp 0'));
      expect(empty, contains('Dompet Aktif: belum ada.'));

      final many = List.generate(
        20,
        (i) => Transaction(
          id: 'tx_$i',
          userId: 'u1',
          categoryId: 1,
          walletId: 'w1',
          amount: 10000.0 + i,
          transactionDate: DateTime(2027, 1, i + 1),
          type: TransactionType.expense,
          sourceType: SourceType.app,
          description: 'Item-$i',
        ),
      );

      final capped = FinancialContextBuilder.buildContext(
        wallets: const [],
        monthTransactions: many,
        recentTransactions: many,
        budgets: const [],
        categories: categories,
        referenceMonth: DateTime(2027, 1, 1),
      );
      expect(capped, contains('Item-19'));
      expect(capped, contains('Item-5'));
      expect(capped, isNot(contains('Item-0 |')));
      expect(capped, isNot(contains('Item-4 ')));
    },
  );
}
