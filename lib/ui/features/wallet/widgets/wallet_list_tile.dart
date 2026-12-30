import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/wallet_type_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

/// Baris dompet dengan swipe Ubah/Hapus (BR-12), token warna Design System v4.1.
class WalletListTile extends ConsumerWidget {
  const WalletListTile({
    super.key,
    required this.wallet,
    required this.isBalanceVisible,
  });

  final Wallet wallet;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final accent = walletTypeColor(wallet.type, colors);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Slidable(
          key: Key(wallet.id),
          startActionPane: ActionPane(
            motion: const DrawerMotion(),
            children: [
              SlidableAction(
                onPressed: (_) =>
                    context.push('/add_edit_wallet', extra: wallet),
                backgroundColor: colors.warning,
                foregroundColor: colors.onHero,
                icon: Icons.edit_rounded,
                label: 'Ubah',
              ),
            ],
          ),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => _confirmDelete(context, ref),
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
                icon: Icons.delete_rounded,
                label: 'Hapus',
              ),
            ],
          ),
          child: DuwitkuCard(
            onTap: () => context.push('/wallet_detail', extra: wallet),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    walletTypeIcon(wallet.type),
                    color: accent,
                    size: 23,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wallet.name,
                        style: AppTypography.cardTitle(context),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        wallet.type.displayName,
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CurrencyText(
                      wallet.initialBalance,
                      isVisible: isBalanceVisible,
                      maskedText: 'Rp ••••••',
                      style: AppTypography.amount(
                        context,
                        color: colorScheme.primary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    _MonthlyChangeIndicator(walletId: wallet.id),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Dompet?'),
        content: Text('Apakah Anda yakin ingin menghapus "${wallet.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(walletRepositoryProvider).deleteWallet(wallet.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dompet berhasil dihapus')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus: $e'),
            backgroundColor: colorScheme.error,
          ),
        );
      }
    }
  }
}

class _MonthlyChangeIndicator extends ConsumerWidget {
  const _MonthlyChangeIndicator({required this.walletId});

  final String walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.duwitkuColors;
    final transactionsAsync = ref.watch(currentMonthTransactionsProvider);

    return transactionsAsync.when(
      data: (transactions) {
        var netChange = 0.0;
        var hasTx = false;
        for (final trx in transactions) {
          if (trx.walletId != walletId) continue;
          hasTx = true;
          netChange += trx.type == TransactionType.income
              ? trx.amount
              : -trx.amount;
        }
        if (!hasTx || netChange == 0) return const SizedBox.shrink();

        final isPositive = netChange > 0;
        final color = isPositive ? colors.income : colors.expense;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPositive
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: color,
              size: 13,
            ),
            const SizedBox(width: 3),
            CurrencyText(
              netChange.abs(),
              compact: true,
              style: AppTypography.caption(
                context,
                color: color,
              ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
