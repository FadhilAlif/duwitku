import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/domain/use_cases/wallet_assets_calculator.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/wallet_transfer.dart';
import 'package:duwitku/data/repositories/wallet_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepository(client: ref.watch(supabaseClientProvider));
});

final walletsStreamProvider = StreamProvider.autoDispose<List<Wallet>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const <Wallet>[]);

  final repository = ref.watch(walletRepositoryProvider);
  return repository.getWalletsStream();
});

final walletTransfersStreamProvider =
    StreamProvider.autoDispose<List<WalletTransfer>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <WalletTransfer>[]);

      final repository = ref.watch(walletRepositoryProvider);
      return repository.getTransfersStream();
    });

// Provider untuk menghitung total aset dari semua wallet aktif (BR-06)
final totalAssetsProvider = StreamProvider.autoDispose<double>((ref) {
  final walletsStream = ref.watch(walletsStreamProvider);

  return walletsStream.when(
    data: (wallets) async* {
      yield WalletAssetsCalculator.calculateTotalActiveAssets(wallets);
    },
    loading: () => Stream.value(0),
    error: (error, stack) => Stream.value(0),
  );
});
