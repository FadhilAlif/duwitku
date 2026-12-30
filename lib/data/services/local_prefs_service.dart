import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Layanan persistensi preferensi lokal (tema & toggle privasi saldo).
class LocalPrefsService {
  LocalPrefsService(this._prefs);

  static const String themeModeKey = 'duwitku.theme_mode';
  static const String balanceVisibleKey = 'duwitku.balance_visible';
  static const String walletBalanceVisibleKey =
      'duwitku.wallet_balance_visible';

  final SharedPreferences _prefs;

  ThemeMode getThemeMode() {
    final stored = _prefs.getString(themeModeKey);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(themeModeKey, mode.name);

  bool getBalanceVisible() => _prefs.getBool(balanceVisibleKey) ?? false;

  Future<void> setBalanceVisible(bool value) =>
      _prefs.setBool(balanceVisibleKey, value);

  bool getWalletBalanceVisible() =>
      _prefs.getBool(walletBalanceVisibleKey) ?? false;

  Future<void> setWalletBalanceVisible(bool value) =>
      _prefs.setBool(walletBalanceVisibleKey, value);
}
