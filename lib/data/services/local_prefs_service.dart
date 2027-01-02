import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/budget_cycle_mode.dart';
import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Layanan persistensi preferensi lokal (tema, toggle privasi saldo,
/// jadwal pengingat, & preferensi non-secret AI provider).
class LocalPrefsService {
  LocalPrefsService(this._prefs);

  static const String themeModeKey = 'duwitku.theme_mode';
  static const String balanceVisibleKey = 'duwitku.balance_visible';
  static const String walletBalanceVisibleKey =
      'duwitku.wallet_balance_visible';
  static const String notificationSchedulesKey =
      'duwitku.notification_schedules';
  static const String aiProviderKey = 'duwitku.ai_provider';
  static const String aiGeminiModelKey = 'duwitku.ai_gemini_model';
  static const String aiClaudeModelKey = 'duwitku.ai_claude_model';
  static const String homeQuickShortcutsKey = 'duwitku.home_quick_shortcuts';
  static const String budgetCycleModeKey = 'duwitku.budget_cycle_mode';
  static const String budgetLastRolloverPrefix =
      'duwitku.budget_last_rollover_';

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

  List<NotificationSchedule> getNotificationSchedules() {
    final raw = _prefs.getString(notificationSchedulesKey);
    if (raw == null || raw.isEmpty) return const [];
    return NotificationSchedule.decodeList(raw);
  }

  Future<void> setNotificationSchedules(List<NotificationSchedule> schedules) =>
      _prefs.setString(
        notificationSchedulesKey,
        NotificationSchedule.encodeList(schedules),
      );

  AiProviderType getAiProviderType() =>
      AiProviderType.fromStorage(_prefs.getString(aiProviderKey));

  Future<void> setAiProviderType(AiProviderType provider) =>
      _prefs.setString(aiProviderKey, provider.storageValue);

  String getAiGeminiModel() {
    final stored = _prefs.getString(aiGeminiModelKey);
    if (stored == null || stored.trim().isEmpty) {
      return AiProviderConfig.defaultGeminiModel;
    }
    return stored.trim();
  }

  Future<void> setAiGeminiModel(String model) =>
      _prefs.setString(aiGeminiModelKey, model.trim());

  String getAiClaudeModel() {
    final stored = _prefs.getString(aiClaudeModelKey);
    if (stored == null || stored.trim().isEmpty) {
      return AiProviderConfig.defaultClaudeModel;
    }
    return stored.trim();
  }

  Future<void> setAiClaudeModel(String model) =>
      _prefs.setString(aiClaudeModelKey, model.trim());

  List<String>? getHomeQuickShortcutIds() =>
      _prefs.getStringList(homeQuickShortcutsKey);

  Future<void> setHomeQuickShortcutIds(List<String> ids) =>
      _prefs.setStringList(homeQuickShortcutsKey, ids);

  BudgetCycleMode getBudgetCycleMode() =>
      BudgetCycleMode.fromStorage(_prefs.getString(budgetCycleModeKey));

  Future<void> setBudgetCycleMode(BudgetCycleMode mode) =>
      _prefs.setString(budgetCycleModeKey, mode.storageValue);

  String? getLastBudgetRolloverMonth(String userId) =>
      _prefs.getString('$budgetLastRolloverPrefix$userId');

  Future<void> setLastBudgetRolloverMonth(String userId, String yearMonth) =>
      _prefs.setString('$budgetLastRolloverPrefix$userId', yearMonth);

  Future<void> clearLastBudgetRolloverMonth(String userId) =>
      _prefs.remove('$budgetLastRolloverPrefix$userId');
}
