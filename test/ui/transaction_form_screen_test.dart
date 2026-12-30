import 'dart:async';

import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/data/repositories/transaction_repository.dart';
import 'package:duwitku/ui/features/transactions/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late MockTransactionRepository mockRepo;

  final wallets = [
    Wallet(
      id: 'w-1',
      userId: 'user-1',
      name: 'BCA',
      initialBalance: 500000,
      type: WalletType.bank,
      isActive: true,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  final categories = [
    Category(
      id: 1,
      userId: 'user-1',
      name: 'Makan',
      type: CategoryType.expense,
      iconName: 'fastfood',
    ),
    Category(
      id: 2,
      userId: 'user-1',
      name: 'Gaji',
      type: CategoryType.income,
      iconName: 'paid',
    ),
  ];

  final profile = UserProfile(
    id: 'user-1',
    displayName: 'Fadhil',
    defaultWalletId: 'w-1',
  );

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    registerFallbackValue(
      Transaction(
        id: 'fallback',
        userId: 'user-1',
        categoryId: 1,
        amount: 1000,
        transactionDate: DateTime(2026, 12, 30),
        type: TransactionType.expense,
        sourceType: SourceType.app,
        walletId: 'w-1',
      ),
    );
  });

  setUp(() {
    mockRepo = MockTransactionRepository();
  });

  Future<void> pumpFormHost(
    WidgetTester tester, {
    Transaction? initialTransaction,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, __) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push('/form'),
              child: const Text('HOST_HOME'),
            ),
          ),
        ),
        GoRoute(
          path: '/form',
          builder: (_, __) =>
              TransactionFormScreen(transaction: initialTransaction),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(mockRepo),
          walletsStreamProvider.overrideWith((_) => Stream.value(wallets)),
          categoriesStreamProvider.overrideWith(
            (_) => Stream.value(categories),
          ),
          profileStreamProvider.overrideWith((_) => Stream.value(profile)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('HOST_HOME'));
    await tester.pumpAndSettle();
  }

  testWidgets('validates empty/zero amount before saving', (tester) async {
    await pumpFormHost(tester);

    await tester.tap(find.text('Simpan'));
    await tester.pump();

    expect(find.text('Jumlah tidak boleh nol'), findsOneWidget);
    verifyNever(() => mockRepo.addTransaction(any()));
  });

  testWidgets('requires category selection before saving', (tester) async {
    await pumpFormHost(tester);

    await tester.enterText(find.byType(TextFormField).first, '25000');
    await tester.tap(find.text('Simpan'));
    await tester.pump();

    expect(find.text('Silakan pilih kategori'), findsOneWidget);
    verifyNever(() => mockRepo.addTransaction(any()));
  });

  testWidgets('guards against double-submit while saving (BR-11)', (
    tester,
  ) async {
    final completer = Completer<void>();
    when(
      () => mockRepo.addTransaction(any()),
    ).thenAnswer((_) => completer.future);

    await pumpFormHost(tester);

    await tester.enterText(find.byType(TextFormField).first, '50000');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Makan'));
    await tester.pump();

    // Tap Simpan dua kali secara cepat saat request pertama masih pending.
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();

    verify(() => mockRepo.addTransaction(any())).called(1);

    completer.complete();
    await tester.pumpAndSettle();
    expect(find.text('HOST_HOME'), findsOneWidget);
  });

  testWidgets(
    'edit mode formats initial thousands and clears old category when switching type',
    (tester) async {
      final existing = Transaction(
        id: 'tx-edit',
        userId: 'user-1',
        categoryId: 1,
        amount: 125000,
        transactionDate: DateTime(2026, 12, 20, 14, 30),
        type: TransactionType.expense,
        description: 'Makan malam',
        sourceType: SourceType.app,
        walletId: 'w-1',
      );

      await pumpFormHost(tester, initialTransaction: existing);

      expect(find.text('125.000'), findsOneWidget);
      final makanChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Makan'),
      );
      expect(makanChip.selected, isTrue);

      // Ganti tipe ke Pemasukan -> kategori lama tidak boleh kembali terpilih.
      await tester.tap(find.text('Pemasukan'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ChoiceChip, 'Makan'), findsNothing);
      final gajiChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Gaji'),
      );
      expect(gajiChip.selected, isFalse);

      await tester.tap(find.widgetWithText(FilledButton, 'Perbarui'));
      await tester.pump();
      expect(find.text('Silakan pilih kategori'), findsOneWidget);
      verifyNever(() => mockRepo.updateTransaction(any()));
    },
  );

  testWidgets('quick amount preset chip fills formatted value', (tester) async {
    await pumpFormHost(tester);

    await tester.tap(find.widgetWithText(ActionChip, 'Rp 50rb'));
    await tester.pump();

    expect(find.text('50.000'), findsOneWidget);
  });
}
