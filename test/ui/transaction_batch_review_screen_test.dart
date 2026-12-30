import 'dart:async';

import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/data/repositories/transaction_repository.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/features/ai_input/transaction_batch_review_screen.dart';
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
  ];

  final profile = UserProfile(
    id: 'user-1',
    displayName: 'Fadhil',
    defaultWalletId: 'w-1',
  );

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    registerFallbackValue(const <Transaction>[]);
  });

  setUp(() {
    mockRepo = MockTransactionRepository();
  });

  Future<void> pumpReview(
    WidgetTester tester, {
    required List<ReceiptItem> items,
    required SourceType sourceType,
    String? imageUrl,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/review',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, __) => const Scaffold(body: Text('HOME_LANDED')),
        ),
        GoRoute(
          path: '/review',
          builder: (_, __) => TransactionBatchReviewScreen(
            items: items,
            sourceType: sourceType,
            imageUrl: imageUrl,
          ),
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
  }

  testWidgets('adapts empty state copy for receipt and voice sources', (
    tester,
  ) async {
    await pumpReview(
      tester,
      items: const [],
      sourceType: SourceType.receiptScan,
    );
    expect(find.text('Struk Tidak Terbaca'), findsOneWidget);
    expect(find.text('Scan Ulang'), findsOneWidget);

    await pumpReview(
      tester,
      items: const [],
      sourceType: SourceType.voiceInput,
    );
    expect(find.text('Suara Tidak Terdeteksi'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('renders source badge and saves batch with BR-11 guard', (
    tester,
  ) async {
    List<Transaction>? saved;
    final completer = Completer<void>();
    when(() => mockRepo.addTransactions(any())).thenAnswer((invocation) {
      saved = invocation.positionalArguments.first as List<Transaction>;
      return completer.future;
    });

    await pumpReview(
      tester,
      items: [
        ReceiptItem(
          description: 'Kopi Susu',
          amount: 22000,
          type: TransactionType.expense,
          categoryId: 1,
          walletId: 'w-1',
        ),
      ],
      sourceType: SourceType.receiptScan,
      imageUrl: 'https://example.com/receipt.jpg',
    );

    expect(find.text('Scan Struk'), findsOneWidget);
    expect(find.text('Kopi Susu'), findsOneWidget);

    await tester.tap(find.text('Simpan Semua'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    verify(() => mockRepo.addTransactions(any())).called(1);
    expect(saved, hasLength(1));
    expect(saved!.single.sourceType, SourceType.receiptScan);
    expect(saved!.single.receiptImageUrl, 'https://example.com/receipt.jpg');
    expect(saved!.single.amount, 22000);

    completer.complete();
    await tester.pumpAndSettle();
    expect(find.text('HOME_LANDED'), findsOneWidget);
  });
}
