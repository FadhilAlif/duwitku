import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/ui/features/transactions/transaction_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final sampleCategories = [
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
      name: 'Transport',
      type: CategoryType.expense,
      iconName: 'directions_car',
    ),
  ];

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  Future<ProviderContainer> pumpFilterHost(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue('user-1'),
        categoriesStreamProvider.overrideWith(
          (_) => Stream.value(sampleCategories),
        ),
        maxTransactionAmountProvider.overrideWith((_) async => 1000000.0),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const TransactionFilterSheet(),
                ),
                child: const Text('OPEN_FILTER'),
              ),
            ),
          ),
        ),
      ),
    );
    return container;
  }

  testWidgets('Reset Rentang clears only amountRange and keeps other filters', (
    tester,
  ) async {
    final container = await pumpFilterHost(tester);
    final notifier = container.read(transactionFilterProvider.notifier);
    notifier.setAmountRange(const RangeValues(100000, 500000));
    notifier.setCategoryIds(const [1]);

    await tester.tap(find.text('OPEN_FILTER'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Rentang'), findsOneWidget);
    await tester.tap(find.text('Reset Rentang'));
    await tester.pump();
    expect(find.text('Reset Rentang'), findsNothing);

    await tester.tap(find.text('Terapkan Filter'));
    await tester.pumpAndSettle();

    final state = container.read(transactionFilterProvider);
    expect(state.amountRange, isNull);
    expect(state.selectedCategoryIds, [1]);
  });

  testWidgets('Reset button clears amountRange, categories, and types', (
    tester,
  ) async {
    final container = await pumpFilterHost(tester);
    final notifier = container.read(transactionFilterProvider.notifier);
    notifier.setAmountRange(const RangeValues(50000, 400000));
    notifier.setCategoryIds(const [1, 2]);
    notifier.setTypes(const [TransactionType.expense]);

    await tester.tap(find.text('OPEN_FILTER'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    final state = container.read(transactionFilterProvider);
    expect(state.amountRange, isNull);
    expect(state.selectedCategoryIds, isEmpty);
    expect(state.selectedTypes, isEmpty);
  });
}
