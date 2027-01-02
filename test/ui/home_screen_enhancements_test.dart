import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/data/services/local_prefs_service.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_theme.dart';
import 'package:duwitku/ui/core/widgets/transaction_tile.dart';
import 'package:duwitku/ui/features/analytics/widgets/smart_overview_pie_chart.dart';
import 'package:duwitku/ui/features/home/home_screen.dart';
import 'package:duwitku/ui/features/home/widgets/home_budget_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  final sampleCategories = [
    Category(id: 1, name: 'Makan', type: CategoryType.expense, isDefault: true),
    Category(
      id: 2,
      name: 'Transport',
      type: CategoryType.expense,
      isDefault: true,
    ),
    Category(
      id: 3,
      name: 'Belanja',
      type: CategoryType.expense,
      isDefault: true,
    ),
    Category(
      id: 4,
      name: 'Hiburan',
      type: CategoryType.expense,
      isDefault: true,
    ),
    Category(id: 5, name: 'Gaji', type: CategoryType.income, isDefault: true),
  ];

  final sampleWallets = [
    Wallet(
      id: 'w1',
      userId: 'u1',
      name: 'BCA',
      initialBalance: 5000000,
      type: WalletType.bank,
      isActive: true,
    ),
  ];

  List<Transaction> makeRecentTransactions(int count) {
    final now = DateTime(2027, 1, 2, 10);
    return List.generate(
      count,
      (index) => Transaction(
        id: 'tx-$index',
        userId: 'u1',
        categoryId: 1,
        walletId: 'w1',
        amount: (index + 1) * 10000,
        transactionDate: now.subtract(Duration(minutes: index)),
        type: TransactionType.expense,
        sourceType: SourceType.app,
        description: 'Transaksi $index',
      ),
    );
  }

  Future<SharedPreferences> pumpHome(
    WidgetTester tester, {
    required List<Transaction> recentTransactions,
    required List<Transaction> monthTransactions,
    required List<Budget> budgets,
  }) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUserIdProvider.overrideWithValue('u1'),
          profileStreamProvider.overrideWith(
            (_) => Stream.value(
              UserProfile(
                id: 'u1',
                email: 'fadhil@example.com',
                displayName: 'Fadhil',
              ),
            ),
          ),
          categoriesStreamProvider.overrideWith(
            (_) => Stream.value(sampleCategories),
          ),
          walletsStreamProvider.overrideWith(
            (_) => Stream.value(sampleWallets),
          ),
          totalAssetsProvider.overrideWith((_) => Stream.value(5000000.0)),
          homeMonthTransactionsProvider.overrideWith(
            (_) => Stream.value(monthTransactions),
          ),
          homePreviousMonthTransactionsProvider.overrideWith(
            (_) => Stream.value(const <Transaction>[]),
          ),
          homeLast7DaysTransactionsProvider.overrideWith(
            (_) => Stream.value(monthTransactions),
          ),
          homeRecentTransactionsProvider.overrideWith(
            (_) => Stream.value(recentTransactions),
          ),
          homeMonthBudgetsProvider.overrideWith((_) => Stream.value(budgets)),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return prefs;
  }

  testWidgets(
    'HomeScreen caps Transaksi Terkini to 5 items and renders SmartOverviewPieChart',
    (tester) async {
      final monthTxs = [
        Transaction(
          id: 'm1',
          userId: 'u1',
          categoryId: 1,
          walletId: 'w1',
          amount: 50000,
          transactionDate: DateTime(2027, 1, 2),
          type: TransactionType.expense,
          sourceType: SourceType.app,
          description: 'Makan siang',
        ),
        Transaction(
          id: 'm2',
          userId: 'u1',
          categoryId: 5,
          walletId: 'w1',
          amount: 3000000,
          transactionDate: DateTime(2027, 1, 1),
          type: TransactionType.income,
          sourceType: SourceType.app,
          description: 'Gaji bulanan',
        ),
      ];

      await pumpHome(
        tester,
        recentTransactions: makeRecentTransactions(8),
        monthTransactions: monthTxs,
        budgets: const [],
      );

      expect(find.byType(TransactionTile), findsNWidgets(5));
      expect(find.text('Transaksi 0'), findsOneWidget);
      expect(find.text('Transaksi 4'), findsOneWidget);
      expect(find.text('Transaksi 5'), findsNothing);

      expect(find.text('Smart Overview'), findsOneWidget);
      expect(find.byType(SmartOverviewPieChart), findsOneWidget);

      await tester.tap(find.text('Pemasukan').last);
      await tester.pumpAndSettle();
      expect(find.text('Gaji'), findsWidgets);
    },
  );

  testWidgets(
    'HomeQuickActions shows default 4 buttons and Lainnya sheet customizes and persists pins',
    (tester) async {
      final prefs = await pumpHome(
        tester,
        recentTransactions: const [],
        monthTransactions: const [],
        budgets: const [],
      );

      expect(
        find.byKey(const ValueKey('home_quick_action_add_transaction')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home_quick_action_transfer')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home_quick_action_budget')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home_quick_action_more')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('home_quick_action_more')));
      await tester.pumpAndSettle();

      expect(find.text('Kategori'), findsOneWidget);
      expect(find.text('Dompet'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('home_shortcuts_edit_toggle')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('shortcut_sheet_item_budget')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey('shortcut_sheet_item_categories')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey('home_shortcuts_save_button')),
      );
      await tester.pumpAndSettle();

      expect(prefs.getStringList(LocalPrefsService.homeQuickShortcutsKey), [
        'add_transaction',
        'transfer',
        'categories',
      ]);
      expect(
        find.byKey(const ValueKey('home_quick_action_categories')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home_quick_action_budget')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'HomeBudgetSummaryCard shows Indonesian short summary, daily allowance, and top 3 used budgets',
    (tester) async {
      final budgets = [
        Budget(
          id: 1,
          userId: 'u1',
          categoryId: 1,
          amountLimit: 2000000,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 31),
        ),
        Budget(
          id: 2,
          userId: 'u1',
          categoryId: 2,
          amountLimit: 1500000,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 31),
        ),
        Budget(
          id: 3,
          userId: 'u1',
          categoryId: 3,
          amountLimit: 2000000,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 31),
        ),
        Budget(
          id: 4,
          userId: 'u1',
          categoryId: 4,
          amountLimit: 1000000,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 31),
        ),
      ];
      final txs = [
        Transaction(
          id: 'b1',
          userId: 'u1',
          categoryId: 1,
          walletId: 'w1',
          amount: 30000,
          transactionDate: DateTime(2027, 1, 2),
          type: TransactionType.expense,
          sourceType: SourceType.app,
        ),
        Transaction(
          id: 'b2',
          userId: 'u1',
          categoryId: 2,
          walletId: 'w1',
          amount: 15000,
          transactionDate: DateTime(2027, 1, 2),
          type: TransactionType.expense,
          sourceType: SourceType.app,
        ),
        Transaction(
          id: 'b3',
          userId: 'u1',
          categoryId: 3,
          walletId: 'w1',
          amount: 10000,
          transactionDate: DateTime(2027, 1, 2),
          type: TransactionType.expense,
          sourceType: SourceType.app,
        ),
        Transaction(
          id: 'b4',
          userId: 'u1',
          categoryId: 4,
          walletId: 'w1',
          amount: 2000,
          transactionDate: DateTime(2027, 1, 2),
          type: TransactionType.expense,
          sourceType: SourceType.app,
        ),
      ];

      var viewAllTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: HomeBudgetSummaryCard(
              budgets: budgets,
              monthTransactions: txs,
              categoryMap: {for (final c in sampleCategories) c.id: c},
              selectedMonth: DateTime(2027, 1),
              today: DateTime(2027, 1, 2),
              onViewAll: () => viewAllTapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Rp 57rb'), findsOneWidget);
      expect(find.textContaining('dari Rp 6,5jt'), findsOneWidget);
      expect(find.text('Sisa Rp 215rb/hari'), findsOneWidget);

      expect(
        find.byKey(const ValueKey('home_budget_top_item_1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home_budget_top_item_2')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home_budget_top_item_3')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('home_budget_top_item_4')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('home_budget_view_all')));
      expect(viewAllTapped, isTrue);
    },
  );
}
