import 'package:duwitku/domain/models/wallet.dart';

/// Kalkulasi total aset dari dompet aktif (BR-06).
class WalletAssetsCalculator {
  const WalletAssetsCalculator._();

  static double calculateTotalActiveAssets(Iterable<Wallet> wallets) {
    return wallets
        .where((w) => w.isActive)
        .fold<double>(0.0, (sum, wallet) => sum + wallet.initialBalance);
  }
}
