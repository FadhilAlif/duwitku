import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/use_cases/csv_transaction_importer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final categories = [
    Category(
      id: 1,
      name: 'Makan & Minum',
      type: CategoryType.expense,
      isDefault: true,
    ),
    Category(
      id: 2,
      name: 'Transport',
      type: CategoryType.expense,
      isDefault: true,
    ),
    Category(id: 3, name: 'Gaji', type: CategoryType.income, isDefault: true),
  ];

  final wallets = [
    Wallet(
      id: 'w-bca',
      userId: 'user-1',
      name: 'BCA',
      initialBalance: 1000000,
      type: WalletType.bank,
      isActive: true,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
    Wallet(
      id: 'w-gopay',
      userId: 'user-1',
      name: 'GoPay',
      initialBalance: 200000,
      type: WalletType.eWallet,
      isActive: true,
      createdAt: DateTime.utc(2026, 1, 2),
    ),
  ];

  group('CsvTransactionImporter', () {
    test('parses Duwitku ExportHelper CSV format cleanly', () {
      const csv = '''
Tanggal,Kategori,Deskripsi,Tipe,Jumlah
2026-10-05 12:30,Makan & Minum,Nasi Padang,Pengeluaran,35000
2026-10-25 09:00,Gaji,Gaji Oktober,Pemasukan,7500000
''';

      final result = CsvTransactionImporter.parseCsv(
        rawContent: csv,
        categories: categories,
        activeWallets: wallets,
        defaultWalletId: 'w-bca',
      );

      expect(result.errors, isEmpty);
      expect(result.validItems, hasLength(2));
      expect(result.validItems[0].categoryId, 1);
      expect(result.validItems[0].type, TransactionType.expense);
      expect(result.validItems[0].amount, 35000);
      expect(result.validItems[1].categoryId, 3);
      expect(result.validItems[1].type, TransactionType.income);
      expect(result.totalIncome, 7500000);
      expect(result.totalExpense, 35000);
    });

    test(
      'handles UTF-8 BOM, semicolon delimiter, Indonesian dates, Rp currency, and wallet matching',
      () {
        const csv =
            '\uFEFFDate;Category;Note;Amount;Wallet\r\n'
            '15/10/2026;Transport;Ojol kantor;-Rp 25.000;GoPay\r\n'
            '16/10/2026;Tidak Ada;Kopi susu;18.500,50;UnknownWallet\r\n';

        final result = CsvTransactionImporter.parseCsv(
          rawContent: csv,
          categories: categories,
          activeWallets: wallets,
          defaultWalletId: 'w-bca',
          fallbackExpenseCategoryId: 1,
        );

        expect(result.errors, isEmpty);
        expect(result.validItems, hasLength(2));

        expect(result.validItems[0].date.day, 15);
        expect(result.validItems[0].date.month, 10);
        expect(result.validItems[0].amount, 25000);
        expect(result.validItems[0].type, TransactionType.expense);
        expect(result.validItems[0].walletId, 'w-gopay');

        // Fallback category & wallet digunakan saat nama tidak cocok
        expect(result.validItems[1].amount, 18500.50);
        expect(result.validItems[1].categoryId, 1);
        expect(result.validItems[1].walletId, 'w-bca');
      },
    );

    test(
      'collects row errors for invalid date and non-positive amount (BR-02)',
      () {
        const csv = '''
Tanggal,Deskripsi,Jumlah
tanggal-salah,Item A,10000
2026-11-01,Item B,0
2026-11-02,Item C,20000
''';

        final result = CsvTransactionImporter.parseCsv(
          rawContent: csv,
          categories: categories,
          activeWallets: wallets,
          defaultWalletId: 'w-bca',
        );

        expect(result.validItems, hasLength(1));
        expect(result.validItems.single.description, 'Item C');
        expect(result.errors, hasLength(2));
        expect(result.errors[0].rowNumber, 2);
        expect(result.errors[1].rowNumber, 3);
      },
    );

    test('toTransactions assigns SourceType.app and unique UUIDs', () {
      const csv = '''
Tanggal,Kategori,Deskripsi,Tipe,Jumlah
2026-12-01,Makan & Minum,Bakso,Pengeluaran,22000
2026-12-02,Makan & Minum,Soto,Pengeluaran,20000
''';
      final result = CsvTransactionImporter.parseCsv(
        rawContent: csv,
        categories: categories,
        activeWallets: wallets,
        defaultWalletId: 'w-bca',
      );
      final txs = CsvTransactionImporter.toTransactions(
        result.validItems,
        userId: 'user-1',
      );

      expect(txs, hasLength(2));
      expect(txs[0].id, isNot(equals(txs[1].id)));
      expect(txs[0].sourceType, SourceType.app);
      expect(txs[0].userId, 'user-1');
    });

    test(
      'parses multi-comma thousands and explicit + / - signs without Tipe column',
      () {
        expect(
          CsvTransactionImporter.parseAmount('1,500,000')?.value,
          1500000.0,
        );

        const quotedCsv = '''
Tanggal,Deskripsi,Jumlah
2026-12-01,Bonus,"+5,000,000"
2026-12-02,Kopi,"-25,000"
2026-12-03,Makan,25000.0
''';
        final quoted = CsvTransactionImporter.parseCsv(
          rawContent: quotedCsv,
          categories: categories,
          activeWallets: wallets,
          defaultWalletId: 'w-bca',
        );

        expect(quoted.errors, isEmpty);
        expect(quoted.validItems, hasLength(3));
        expect(quoted.validItems[0].amount, 5000000.0);
        expect(quoted.validItems[0].type, TransactionType.income);
        expect(quoted.validItems[1].amount, 25000.0);
        expect(quoted.validItems[1].type, TransactionType.expense);
        expect(quoted.validItems[2].amount, 25000.0);
        expect(quoted.validItems[2].type, TransactionType.expense);
      },
    );
  });
}
