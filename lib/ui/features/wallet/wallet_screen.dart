import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/use_cases/wallet_assets_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/wallet_hero_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/wallet_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Layar daftar Dompet modular v4.1 (tanpa hardcoded color).
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletsAsync = ref.watch(walletsStreamProvider);
    final isBalanceVisible = ref.watch(isWalletBalanceVisibleProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(walletsStreamProvider);
          await Future<void>.delayed(const Duration(milliseconds: 300));
        },
        child: walletsAsync.when(
          data: (wallets) {
            if (wallets.isEmpty) {
              return const _EmptyWalletState();
            }

            final totalBalance =
                WalletAssetsCalculator.calculateTotalActiveAssets(wallets);

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                WalletHeroCard(
                  totalBalance: totalBalance,
                  isVisible: isBalanceVisible,
                  canTransfer: wallets.length >= 2,
                  onToggleVisibility: () => ref
                      .read(isWalletBalanceVisibleProvider.notifier)
                      .toggle(),
                  onTransfer: () => context.push('/transfer'),
                  onOpenHistory: () => context.push('/transfer_history'),
                  onOpenGroups: () => context.push('/wallet_groups'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar Dompet',
                      style: AppTypography.sectionTitle(context),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        '${wallets.length} Akun',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                for (final wallet in wallets)
                  WalletListTile(
                    wallet: wallet,
                    isBalanceVisible: isBalanceVisible,
                  ),
                const SizedBox(height: AppSpacing.xs),
                DuwitkuCard(
                  color: colors.surfaceMuted,
                  onTap: () => context.push('/add_edit_wallet'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_circle_outline_rounded,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Tambah Dompet Baru',
                        style: AppTypography.cardTitle(
                          context,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => Skeletonizer(
            enabled: true,
            child: ListView.builder(
              padding: AppSpacing.pagePadding,
              itemCount: 5,
              itemBuilder: (_, __) => const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: DuwitkuCard(child: SizedBox(height: 54)),
              ),
            ),
          ),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Terjadi kesalahan: $error',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: () => ref.invalidate(walletsStreamProvider),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyWalletState extends StatelessWidget {
  const _EmptyWalletState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                size: 64,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Dompet Masih Kosong',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tambahkan dompet pertama Anda untuk mulai mencatat keuangan.',
              textAlign: TextAlign.center,
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: () => context.push('/add_edit_wallet'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Dompet Baru'),
            ),
          ],
        ),
      ),
    );
  }
}
