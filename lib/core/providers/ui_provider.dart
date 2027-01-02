import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/domain/models/home_quick_shortcut.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Indeks tab pada layar Hub Keuangan (`FinanceHubScreen`).
abstract final class FinanceHubTab {
  static const int analytics = 0;
  static const int budget = 1;
  static const int wallet = 2;
}

/// Visibilitas saldo/pemasukan/pengeluaran di Beranda (persisten di SharedPreferences).
class BalanceVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() {
    final service = ref.watch(localPrefsServiceProvider);
    return service?.getBalanceVisible() ?? false;
  }

  Future<void> toggle() => setVisible(!state);

  Future<void> setVisible(bool visible) async {
    state = visible;
    await ref.read(localPrefsServiceProvider)?.setBalanceVisible(visible);
  }
}

final isBalanceVisibleProvider =
    NotifierProvider<BalanceVisibilityNotifier, bool>(
      BalanceVisibilityNotifier.new,
    );

/// Visibilitas saldo di layar Dompet (persisten di SharedPreferences).
class WalletBalanceVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() {
    final service = ref.watch(localPrefsServiceProvider);
    return service?.getWalletBalanceVisible() ?? false;
  }

  Future<void> toggle() => setVisible(!state);

  Future<void> setVisible(bool visible) async {
    state = visible;
    await ref.read(localPrefsServiceProvider)?.setWalletBalanceVisible(visible);
  }
}

final isWalletBalanceVisibleProvider =
    NotifierProvider<WalletBalanceVisibilityNotifier, bool>(
      WalletBalanceVisibilityNotifier.new,
    );

/// State tab aktif pada Hub Keuangan agar pintasan Beranda dapat mengarahkan langsung ke tab tujuan.
class FinanceHubTabNotifier extends Notifier<int> {
  @override
  int build() {
    ref.watch(currentUserIdProvider);
    return FinanceHubTab.analytics;
  }

  void selectTab(int index) {
    final clamped = index.clamp(FinanceHubTab.analytics, FinanceHubTab.wallet);
    if (state != clamped) state = clamped;
  }
}

final financeHubTabProvider = NotifierProvider<FinanceHubTabNotifier, int>(
  FinanceHubTabNotifier.new,
);

/// Daftar 3 pintasan utama yang dipasang di Beranda (persisten di SharedPreferences).
class HomeQuickShortcutsNotifier extends Notifier<List<HomeQuickShortcut>> {
  @override
  List<HomeQuickShortcut> build() {
    final service = ref.watch(localPrefsServiceProvider);
    return HomeQuickShortcut.normalizePinnedIds(
      service?.getHomeQuickShortcutIds(),
    );
  }

  Future<void> setShortcuts(List<HomeQuickShortcut> shortcuts) async {
    final normalized = HomeQuickShortcut.normalizePinnedIds(
      shortcuts.map((s) => s.id).toList(),
    );
    state = normalized;
    await ref
        .read(localPrefsServiceProvider)
        ?.setHomeQuickShortcutIds(normalized.map((s) => s.id).toList());
  }

  Future<void> resetDefault() => setShortcuts(HomeQuickShortcut.defaultPinned);
}

final homeQuickShortcutsProvider =
    NotifierProvider<HomeQuickShortcutsNotifier, List<HomeQuickShortcut>>(
      HomeQuickShortcutsNotifier.new,
    );
