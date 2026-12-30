import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/data/services/local_prefs_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocalPrefsService', () {
    test('returns defaults and persists theme and privacy toggles', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = LocalPrefsService(prefs);

      expect(service.getThemeMode(), ThemeMode.system);
      expect(service.getBalanceVisible(), isFalse);
      expect(service.getWalletBalanceVisible(), isFalse);

      await service.setThemeMode(ThemeMode.dark);
      await service.setBalanceVisible(true);
      await service.setWalletBalanceVisible(true);

      expect(service.getThemeMode(), ThemeMode.dark);
      expect(service.getBalanceVisible(), isTrue);
      expect(service.getWalletBalanceVisible(), isTrue);

      await service.setThemeMode(ThemeMode.light);
      expect(service.getThemeMode(), ThemeMode.light);
    });
  });

  group('Persistent Riverpod preference providers', () {
    test(
      'themeModeProvider and visibility providers load and save changes',
      () async {
        SharedPreferences.setMockInitialValues({
          LocalPrefsService.themeModeKey: 'dark',
          LocalPrefsService.balanceVisibleKey: true,
          LocalPrefsService.walletBalanceVisibleKey: false,
        });
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        expect(container.read(themeModeProvider), ThemeMode.dark);
        expect(container.read(isBalanceVisibleProvider), isTrue);
        expect(container.read(isWalletBalanceVisibleProvider), isFalse);

        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.light);
        await container.read(isBalanceVisibleProvider.notifier).toggle();
        await container.read(isWalletBalanceVisibleProvider.notifier).toggle();

        expect(container.read(themeModeProvider), ThemeMode.light);
        expect(container.read(isBalanceVisibleProvider), isFalse);
        expect(container.read(isWalletBalanceVisibleProvider), isTrue);

        // Pastikan tersimpan ke SharedPreferences agar bertahan lintas restart.
        final service = LocalPrefsService(prefs);
        expect(service.getThemeMode(), ThemeMode.light);
        expect(service.getBalanceVisible(), isFalse);
        expect(service.getWalletBalanceVisible(), isTrue);
      },
    );
  });
}
