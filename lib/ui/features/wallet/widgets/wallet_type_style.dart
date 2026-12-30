import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';

/// Pemetaan ikon dan warna semantik tipe dompet (zero hardcoded color).
IconData walletTypeIcon(WalletType type) {
  switch (type) {
    case WalletType.bank:
      return Icons.account_balance_rounded;
    case WalletType.cash:
      return Icons.payments_rounded;
    case WalletType.eWallet:
      return Icons.account_balance_wallet_rounded;
    case WalletType.investment:
      return Icons.trending_up_rounded;
    case WalletType.other:
      return Icons.category_rounded;
  }
}

Color walletTypeColor(WalletType type, DuwitkuColors colors) {
  switch (type) {
    case WalletType.bank:
      return colors.chartPalette[1];
    case WalletType.cash:
      return colors.income;
    case WalletType.eWallet:
      return colors.chartPalette[3];
    case WalletType.investment:
      return colors.warning;
    case WalletType.other:
      return colors.subtleText;
  }
}
