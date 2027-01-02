import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/features/analytics/analytics_screen.dart';
import 'package:duwitku/ui/features/analytics/providers/analytics_provider.dart';
import 'package:duwitku/ui/features/budget/budget_screen.dart';
import 'package:duwitku/ui/features/finance_hub/finance_hub_screen.dart';
import 'package:duwitku/ui/features/wallet/transfer_screen.dart';
import 'package:duwitku/ui/features/wallet/wallet_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final sampleWallets = [
    Wallet(
      id: 'w-bca',
      userId: 'user-1',
      name: 'BCA',
      initialBalance: 1500000,
      type: WalletType.bank,
      isActive: true,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
    Wallet(
      id: 'w-gopay',
      userId: 'user-1',
      name: 'GoPay',
      initialBalance: 350000,
      type: WalletType.eWallet,
      isActive: true,
      createdAt: DateTime.utc(2026, 1, 2),
    ),
  ];

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('FinanceHubScreen switches compact pill tabs cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('user-1'),
          analyticsTransactionsProvider.overrideWith(
            (_, __) => Stream.value(const <Transaction>[]),
          ),
          categoriesStreamProvider.overrideWith(
            (_) => Stream.value(const <Category>[]),
          ),
          budgetsStreamProvider.overrideWith(
            (_) => Stream.value(const <Budget>[]),
          ),
          budgetTransactionsStreamProvider.overrideWith(
            (_) => Stream.value(const <Transaction>[]),
          ),
          budgetSixMonthBudgetsProvider.overrideWith(
            (_) => Stream.value(const <Budget>[]),
          ),
          budgetSixMonthTransactionsProvider.overrideWith(
            (_) => Stream.value(const <Transaction>[]),
          ),
          walletsStreamProvider.overrideWith(
            (_) => Stream.value(sampleWallets),
          ),
          currentMonthTransactionsProvider.overrideWith(
            (_) => Stream.value(const <Transaction>[]),
          ),
        ],
        child: const MaterialApp(home: FinanceHubScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AnalyticsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('budget_settings_button')), findsNothing);

    await tester.tap(find.text('Anggaran'));
    await tester.pumpAndSettle();
    expect(find.byType(BudgetScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey('budget_settings_button')),
      findsOneWidget,
    );

    await tester.tap(find.text('Dompet'));
    await tester.pumpAndSettle();
    expect(find.byType(WalletScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('budget_settings_button')), findsNothing);
    expect(find.text('BCA'), findsOneWidget);
  });

  testWidgets(
    'TransferScreen quick preset fills formatted amount and swap switches wallets',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            walletsStreamProvider.overrideWith(
              (_) => Stream.value(sampleWallets),
            ),
          ],
          child: MaterialApp(
            home: TransferScreen(sourceWallet: sampleWallets[0]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Preset Rp 100rb mengisi input nominal dengan pemisah ribuan.
      await tester.tap(find.widgetWithText(ActionChip, 'Rp 100rb'));
      await tester.pump();
      expect(find.text('100.000'), findsOneWidget);

      // Pilih dompet tujuan (GoPay) lalu tukar dengan BCA.
      await tester.tap(find.byType(DropdownButtonFormField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('GoPay').last);
      await tester.pumpAndSettle();

      expect(find.text('Tersedia: Rp 1.500.000'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('transfer_swap_button')));
      await tester.pumpAndSettle();

      expect(find.text('Tersedia: Rp 350.000'), findsOneWidget);
    },
  );
}
