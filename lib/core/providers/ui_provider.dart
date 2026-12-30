import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
