import 'package:duwitku/data/services/local_prefs_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Override di `main.dart` atau di test agar provider preferensi bersifat persisten.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final localPrefsServiceProvider = Provider<LocalPrefsService?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs == null ? null : LocalPrefsService(prefs);
});

/// State [ThemeMode] yang disimpan otomatis via [LocalPrefsService].
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final service = ref.watch(localPrefsServiceProvider);
    return service?.getThemeMode() ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(localPrefsServiceProvider)?.setThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
