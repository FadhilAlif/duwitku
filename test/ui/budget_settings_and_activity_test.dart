import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/data/repositories/budget_repository.dart';
import 'package:duwitku/data/services/local_prefs_service.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/budget_cycle_mode.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/features/analytics/providers/analytics_provider.dart';
import 'package:duwitku/ui/features/budget/budget_screen.dart';
import 'package:duwitku/ui/features/budget/budget_settings_screen.dart';
import 'package:duwitku/ui/features/finance_hub/finance_hub_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockBudgetRepository extends Mock implements BudgetRepository {}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    registerFallbackValue(DateTime(2027, 1));
  });

  testWidgets(
    'FinanceHubScreen top-right button on Anggaran tab navigates to BudgetSettingsScreen',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final mockRepo = MockBudgetRepository();

      final router = GoRouter(
        initialLocation: '/finance',
        routes: [
          GoRoute(
            path: '/finance',
            builder: (_, __) => const FinanceHubScreen(),
          ),
          GoRoute(
            path: '/budget_settings',
            builder: (_, __) => const BudgetSettingsScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            currentUserIdProvider.overrideWithValue('user-1'),
            budgetRepositoryProvider.overrideWithValue(mockRepo),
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
              (_) => Stream.value(const <Wallet>[]),
            ),
            currentMonthTransactionsProvider.overrideWith(
              (_) => Stream.value(const <Transaction>[]),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Anggaran'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('budget_settings_button')));
      await tester.pumpAndSettle();

      expect(find.byType(BudgetSettingsScreen), findsOneWidget);
      expect(find.text('Cara Berjalan Anggaran'), findsOneWidget);
    },
  );

  testWidgets(
    'BudgetSettingsScreen persists cycle mode, copies previous month, and clears with BR-12 confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final mockRepo = MockBudgetRepository();

      when(
        () => mockRepo.copyLatestBudgetsToMonth(any()),
      ).thenAnswer((_) async => 2);
      when(
        () => mockRepo.deleteBudgetsForMonth(any()),
      ).thenAnswer((_) async => 1);

      final existingBudget = Budget(
        id: 1,
        userId: 'user-1',
        categoryId: 10,
        amountLimit: 1000000,
        startDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 1, 31),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            currentUserIdProvider.overrideWithValue('user-1'),
            budgetRepositoryProvider.overrideWithValue(mockRepo),
            budgetsStreamProvider.overrideWith(
              (_) => Stream.value([existingBudget]),
            ),
            homeMonthBudgetsProvider.overrideWith(
              (_) => Stream.value([existingBudget]),
            ),
          ],
          child: const MaterialApp(home: BudgetSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to recurring monthly mode & persist.
      await tester.tap(
        find.byKey(const ValueKey('budget_cycle_option_recurring')),
      );
      await tester.pumpAndSettle();
      expect(
        prefs.getString(LocalPrefsService.budgetCycleModeKey),
        BudgetCycleMode.recurringMonthly.storageValue,
      );

      // Copy from previous month.
      await tester.tap(
        find.byKey(const ValueKey('budget_settings_copy_previous')),
      );
      await tester.pumpAndSettle();
      verify(() => mockRepo.copyLatestBudgetsToMonth(any())).called(2);
      expect(find.textContaining('2 anggaran disalin'), findsOneWidget);

      // Switch back to start fresh.
      await tester.tap(
        find.byKey(const ValueKey('budget_cycle_option_start_fresh')),
      );
      await tester.pumpAndSettle();
      expect(
        prefs.getString(LocalPrefsService.budgetCycleModeKey),
        BudgetCycleMode.startFresh.storageValue,
      );

      // Clear month triggers BR-12 confirmation dialog first.
      await tester.tap(
        find.byKey(const ValueKey('budget_settings_clear_month')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kosongkan Anggaran'), findsOneWidget);
      verifyNever(() => mockRepo.deleteBudgetsForMonth(any()));

      await tester.tap(find.widgetWithText(FilledButton, 'Kosongkan'));
      await tester.pumpAndSettle();
      verify(() => mockRepo.deleteBudgetsForMonth(any())).called(1);
      expect(find.textContaining('berhasil dikosongkan'), findsOneWidget);
    },
  );

  testWidgets(
    'BudgetScreen displays 6-month activity chart, Nov 5,66jt remaining 840rb, over-budget count, and interactive rows',
    (tester) async {
      tester.view.physicalSize = const Size(900, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final categories = [
        Category(
          id: 10,
          name: 'Makan',
          type: CategoryType.expense,
          iconName: 'restaurant',
        ),
      ];
      final sixMonthBudgets = [
        Budget(
          id: 1,
          userId: 'user-1',
          categoryId: 10,
          amountLimit: 4000000,
          startDate: DateTime(2026, 10, 1),
          endDate: DateTime(2026, 10, 31),
        ),
        Budget(
          id: 2,
          userId: 'user-1',
          categoryId: 10,
          amountLimit: 6500000,
          startDate: DateTime(2026, 11, 1),
          endDate: DateTime(2026, 11, 30),
        ),
      ];
      final sixMonthTransactions = [
        Transaction(
          id: 'tx-okt',
          userId: 'user-1',
          categoryId: 10,
          amount: 4800000,
          transactionDate: DateTime(2026, 10, 12),
          type: TransactionType.expense,
          sourceType: SourceType.app,
          walletId: 'w-1',
        ),
        Transaction(
          id: 'tx-nov',
          userId: 'user-1',
          categoryId: 10,
          amount: 5660000,
          transactionDate: DateTime(2026, 11, 20),
          type: TransactionType.expense,
          sourceType: SourceType.app,
          walletId: 'w-1',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUserIdProvider.overrideWithValue('user-1'),
          categoriesStreamProvider.overrideWith(
            (_) => Stream.value(categories),
          ),
          budgetsStreamProvider.overrideWith(
            (_) => Stream.value(const <Budget>[]),
          ),
          budgetTransactionsStreamProvider.overrideWith(
            (_) => Stream.value(const <Transaction>[]),
          ),
          budgetSixMonthBudgetsProvider.overrideWith(
            (_) => Stream.value(sixMonthBudgets),
          ),
          budgetSixMonthTransactionsProvider.overrideWith(
            (_) => Stream.value(sixMonthTransactions),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(budgetMonthProvider.notifier).setMonth(DateTime(2027, 1));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: BudgetScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aktivitas 6 Bulan Terakhir'), findsOneWidget);
      expect(find.text('1 bulan melebihi'), findsOneWidget);
      expect(find.text('Nov'), findsWidgets);
      expect(find.textContaining('Rp 5,66jt'), findsWidgets);
      expect(find.textContaining('Sisa Rp 840rb'), findsWidgets);
      expect(find.textContaining('Melebihi Rp 800rb'), findsOneWidget);

      // Default spotlight picks latest active month (Nov 2026).
      final bannerFinder = find.byKey(
        const ValueKey('budget_6m_selected_banner'),
      );
      expect(
        find.descendant(
          of: bannerFinder,
          matching: find.textContaining('Sisa Rp 840rb'),
        ),
        findsOneWidget,
      );

      // Tapping October row updates spotlight banner to over-budget status.
      await tester.tap(find.byKey(const ValueKey('budget_6m_row_2026_10')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: bannerFinder,
          matching: find.textContaining('Melebihi Rp 800rb'),
        ),
        findsOneWidget,
      );
    },
  );
}
