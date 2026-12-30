import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Memaksa seluruh stream yang bergantung pada tabel `transactions` untuk
/// fetch ulang.
///
/// Supabase Realtime tidak dapat memfilter event `DELETE` per `user_id`, sehingga
/// penghapusan tidak selalu memicu refetch otomatis. Panggil fungsi ini setelah
/// operasi hapus (atau mutasi lain) yang tidak ter-cover oleh Realtime.
///
/// Gunakan `ProviderScope.containerOf(context)` agar aman dipanggil setelah
/// widget pemanggil ter-dispose (mis. usai swipe-to-dismiss).
void invalidateTransactionStreams(ProviderContainer container) {
  container.invalidate(filteredTransactionsStreamProvider);
  container.invalidate(walletTransactionsStreamProvider);
  container.invalidate(homeMonthTransactionsProvider);
  container.invalidate(homePreviousMonthTransactionsProvider);
  container.invalidate(homeLast7DaysTransactionsProvider);
  container.invalidate(homeRecentTransactionsProvider);
  container.invalidate(currentMonthTransactionsProvider);
  container.invalidate(walletsStreamProvider);
}
