import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/wallet_type_style.dart';
import 'package:flutter/material.dart';

/// Banner rute transfer (Dari → Ke) + dropdown dompet & tombol swap.
class TransferWalletSelector extends StatelessWidget {
  const TransferWalletSelector({
    super.key,
    required this.activeWallets,
    required this.destinationWallets,
    required this.fromWallet,
    required this.toWallet,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onSwap,
  });

  final List<Wallet> activeWallets;
  final List<Wallet> destinationWallets;
  final Wallet? fromWallet;
  final Wallet? toWallet;
  final ValueChanged<Wallet?> onFromChanged;
  final ValueChanged<Wallet?> onToChanged;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final onHero = colors.onHero;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.lg,
              horizontal: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.heroGradientStart, colors.heroGradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RouteBadge(wallet: fromWallet, fallback: 'Asal', fg: onHero),
                Column(
                  children: [
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: onHero.withValues(alpha: 0.90),
                      size: 28,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Transfer',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: onHero.withValues(alpha: 0.80),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                _RouteBadge(wallet: toWallet, fallback: 'Tujuan', fg: onHero),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _WalletSelectorField(
          label: 'Dari Dompet',
          icon: Icons.output_rounded,
          wallets: activeWallets,
          selectedWallet: fromWallet,
          onChanged: onFromChanged,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: IconButton.filledTonal(
            key: const ValueKey('transfer_swap_button'),
            tooltip: 'Tukar dompet asal dan tujuan',
            onPressed: onSwap,
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
            ),
            icon: const Icon(Icons.swap_vert_rounded),
          ),
        ),
        _WalletSelectorField(
          label: 'Ke Dompet',
          icon: Icons.input_rounded,
          wallets: destinationWallets,
          selectedWallet: toWallet,
          onChanged: onToChanged,
        ),
      ],
    );
  }
}

class _RouteBadge extends StatelessWidget {
  const _RouteBadge({
    required this.wallet,
    required this.fallback,
    required this.fg,
  });

  final Wallet? wallet;
  final String fallback;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(
              wallet != null
                  ? walletTypeIcon(wallet!.type)
                  : Icons.account_balance_wallet_outlined,
              color: fg,
              size: 26,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            wallet?.name ?? fallback,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletSelectorField extends StatelessWidget {
  const _WalletSelectorField({
    required this.label,
    required this.icon,
    required this.wallets,
    required this.selectedWallet,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final List<Wallet> wallets;
  final Wallet? selectedWallet;
  final ValueChanged<Wallet?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final selectedValue = wallets.any((w) => w.id == selectedWallet?.id)
        ? selectedWallet?.id
        : null;

    return DuwitkuCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: DropdownButtonFormField<String>(
        key: ValueKey('${label}_$selectedValue'),
        initialValue: selectedValue,
        isExpanded: true,
        dropdownColor: colors.surfaceElevated,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
        ),
        items: wallets.map((wallet) {
          final accent = walletTypeColor(wallet.type, colors);
          return DropdownMenuItem<String>(
            value: wallet.id,
            child: Row(
              children: [
                Icon(walletTypeIcon(wallet.type), size: 18, color: accent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(wallet.name, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: AppSpacing.sm),
                CurrencyText(
                  wallet.initialBalance,
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (walletId) {
          if (walletId == null) return;
          onChanged(wallets.firstWhere((w) => w.id == walletId));
        },
        validator: (value) => value == null ? 'Pilih dompet' : null,
      ),
    );
  }
}
