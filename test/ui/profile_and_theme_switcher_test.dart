import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/data/services/local_prefs_service.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/ui/core/theme/app_theme.dart';
import 'package:duwitku/ui/features/profile/manage_categories_screen.dart';
import 'package:duwitku/ui/features/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProviderContainer> pumpProfile(
    WidgetTester tester, {
    required UserProfile profile,
    SharedPreferences? prefs,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue(profile.id),
        currentUserProvider.overrideWithValue(null),
        profileStreamProvider.overrideWith((_) => Stream.value(profile)),
        if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ref.watch(themeModeProvider),
            home: const ProfileScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('ProfileScreen shows connected WA Bot banner when phone exists', (
    tester,
  ) async {
    await pumpProfile(
      tester,
      profile: UserProfile(
        id: 'user-1',
        email: 'fadhil@example.com',
        displayName: 'Fadhil',
        phoneNumber: '628123456789',
      ),
    );

    expect(find.text('WhatsApp Bot Terhubung'), findsOneWidget);
    expect(find.textContaining('+628123456789'), findsOneWidget);
  });

  testWidgets(
    'ProfileScreen shows disconnected WA Bot banner when phone is null',
    (tester) async {
      await pumpProfile(
        tester,
        profile: UserProfile(
          id: 'user-1',
          email: 'fadhil@example.com',
          displayName: 'Fadhil',
          phoneNumber: null,
        ),
      );

      expect(find.text('WhatsApp Bot Belum Terhubung'), findsOneWidget);
      expect(find.text('Hubungkan'), findsOneWidget);
    },
  );

  testWidgets('ProfileScreen theme switcher updates and persists ThemeMode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = await pumpProfile(
      tester,
      profile: UserProfile(
        id: 'user-1',
        email: 'fadhil@example.com',
        displayName: 'Fadhil',
        phoneNumber: '628123456789',
      ),
      prefs: prefs,
    );

    expect(container.read(themeModeProvider), ThemeMode.system);

    await tester.tap(find.byKey(const ValueKey('theme_mode_dark')));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(prefs.getString(LocalPrefsService.themeModeKey), 'dark');

    await tester.tap(find.byKey(const ValueKey('theme_mode_light')));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(prefs.getString(LocalPrefsService.themeModeKey), 'light');

    await tester.tap(find.byKey(const ValueKey('theme_mode_system')));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.system);
    expect(prefs.getString(LocalPrefsService.themeModeKey), 'system');
  });

  testWidgets(
    'ProfileScreen privacy switch toggles home and wallet balance visibility',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = await pumpProfile(
        tester,
        profile: UserProfile(
          id: 'user-1',
          email: 'fadhil@example.com',
          displayName: 'Fadhil',
          phoneNumber: '628123456789',
        ),
        prefs: prefs,
      );

      // Default is false (saldo tersembunyi), jadi switch 'Sembunyikan Saldo' awalnya ON (true).
      expect(container.read(isBalanceVisibleProvider), isFalse);
      expect(container.read(isWalletBalanceVisibleProvider), isFalse);

      final switchFinder = find.byKey(
        const ValueKey('profile_hide_balance_switch'),
      );
      await tester.ensureVisible(switchFinder);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(container.read(isBalanceVisibleProvider), isTrue);
      expect(container.read(isWalletBalanceVisibleProvider), isTrue);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(container.read(isBalanceVisibleProvider), isFalse);
      expect(container.read(isWalletBalanceVisibleProvider), isFalse);
    },
  );

  testWidgets(
    'ManageCategoriesScreen protects default categories (BR-09) and allows custom actions',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final categories = [
        Category(
          id: 1,
          userId: null,
          name: 'Makan & Minum',
          type: CategoryType.expense,
          iconName: 'restaurant',
          isDefault: true,
        ),
        Category(
          id: 2,
          userId: 'user-1',
          name: 'Kopi Spesial',
          type: CategoryType.expense,
          iconName: 'local_cafe',
          isDefault: false,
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

      expect(find.text('Makan & Minum'), findsOneWidget);
      expect(find.text('Bawaan'), findsOneWidget);
      expect(find.text('Kopi Spesial'), findsOneWidget);

      // Hanya 1 kategori kustom yang punya tombol Ubah & Hapus.
      expect(find.byTooltip('Ubah'), findsOneWidget);
      expect(find.byTooltip('Hapus'), findsOneWidget);
    },
  );
}
