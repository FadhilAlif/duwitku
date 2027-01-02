import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/data/repositories/category_repository.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_theme.dart';
import 'package:duwitku/ui/features/profile/manage_categories_screen.dart';
import 'package:duwitku/ui/features/profile/widgets/category_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      Category(
        id: 0,
        name: 'Fallback',
        type: CategoryType.expense,
        iconName: 'category',
      ),
    );
  });

  testWidgets(
    'ManageCategoriesScreen renders emoji badges, summary banner, search, and empty search state',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final categories = [
        Category(
          id: 1,
          name: 'Makan & Minum',
          type: CategoryType.expense,
          iconName: 'restaurant',
          isDefault: true,
        ),
        Category(
          id: 2,
          userId: 'user-1',
          name: 'Jajan Sore',
          type: CategoryType.expense,
          iconName: 'category',
        ),
        Category(
          id: 3,
          userId: 'user-1',
          name: 'Parkir Mall',
          type: CategoryType.expense,
          iconName: 'parking',
        ),
        Category(
          id: 4,
          name: 'Bensin',
          type: CategoryType.expense,
          iconName: 'local_gas_station',
          isDefault: true,
        ),
        Category(
          id: 5,
          name: 'Gaji',
          type: CategoryType.income,
          iconName: 'work',
          isDefault: true,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('user-1'),
            categoriesStreamProvider.overrideWith(
              (_) => Stream.value(categories),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ManageCategoriesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Summary counts
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Kustom'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      // Rich emoji badges (including auto-resolved Jajan Sore -> 🍦)
      expect(find.text('🍽️'), findsOneWidget);
      expect(find.text('🍦'), findsOneWidget);
      expect(find.text('🅿️'), findsOneWidget);
      expect(find.text('⛽'), findsOneWidget);
      expect(find.text('💼'), findsOneWidget);

      // Search filters results
      await tester.enterText(
        find.byKey(const ValueKey('category_search_field')),
        'Parkir',
      );
      await tester.pumpAndSettle();
      expect(find.text('Parkir Mall'), findsOneWidget);
      expect(find.text('Makan & Minum'), findsNothing);

      // Empty search state + reset
      await tester.enterText(
        find.byKey(const ValueKey('category_search_field')),
        'Zzzzzz',
      );
      await tester.pumpAndSettle();
      expect(find.text('Kategori tidak ditemukan'), findsOneWidget);

      await tester.tap(find.text('Reset Pencarian'));
      await tester.pumpAndSettle();
      expect(find.text('Makan & Minum'), findsOneWidget);
      expect(find.text('Gaji'), findsOneWidget);
    },
  );

  testWidgets(
    'CategoryFormSheet auto-suggests icons, filters groups, and locks manual icon choice on save',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockRepo = MockCategoryRepository();
      Category? savedCategory;
      when(() => mockRepo.createCategory(any())).thenAnswer((inv) async {
        savedCategory = inv.positionalArguments.first as Category;
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('user-1'),
            categoryRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const CategoryFormSheet(),
                  ),
                  child: const Text('OPEN_SHEET'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_SHEET'));
      await tester.pumpAndSettle();

      final preview = find.byKey(const ValueKey('category_form_preview'));

      // Auto-suggest Parkir -> 🅿️
      await tester.enterText(
        find.byKey(const ValueKey('category_name_field')),
        'Parkir Mall',
      );
      await tester.pump();
      expect(
        find.descendant(of: preview, matching: find.text('🅿️')),
        findsOneWidget,
      );

      // Auto-suggest Jajan -> 🍦
      await tester.enterText(
        find.byKey(const ValueKey('category_name_field')),
        'Jajan',
      );
      await tester.pump();
      expect(
        find.descendant(of: preview, matching: find.text('🍦')),
        findsOneWidget,
      );

      // Filter group Transportasi and pick Bensin (⛽)
      await tester.tap(
        find.byKey(const ValueKey('icon_group_chip_Transportasi')),
      );
      await tester.pumpAndSettle();

      final gasPickerItem = find.byKey(
        const ValueKey('icon_picker_item_local_gas_station'),
      );
      await tester.ensureVisible(gasPickerItem);
      await tester.tap(gasPickerItem);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: preview, matching: find.text('⛽')),
        findsOneWidget,
      );

      // Changing name after manual selection keeps manual icon locked.
      await tester.enterText(
        find.byKey(const ValueKey('category_name_field')),
        'Jajan Motor',
      );
      await tester.pump();
      expect(
        find.descendant(of: preview, matching: find.text('⛽')),
        findsOneWidget,
      );

      // Submit saves selected icon key.
      await tester.ensureVisible(
        find.byKey(const ValueKey('category_submit_button')),
      );
      await tester.tap(find.byKey(const ValueKey('category_submit_button')));
      await tester.pumpAndSettle();

      expect(savedCategory, isNotNull);
      expect(savedCategory!.name, 'Jajan Motor');
      expect(savedCategory!.iconName, 'local_gas_station');
      verify(() => mockRepo.createCategory(any())).called(1);
    },
  );
}
