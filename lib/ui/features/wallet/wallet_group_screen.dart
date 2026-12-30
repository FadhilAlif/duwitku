import 'package:duwitku/core/providers/wallet_group_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/wallet_group.dart';
import 'package:duwitku/domain/use_cases/wallet_assets_calculator.dart';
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

/// Layar daftar Grup Dompet berbasis token Design System v4.1.
class WalletGroupScreen extends ConsumerWidget {
  const WalletGroupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(walletGroupsStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Grup Dompet',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add_edit_wallet_group'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Grup Baru'),
      ),
      body: groupsAsync.when(
        data: (groups) {
          final wallets = walletsAsync.asData?.value ?? const <Wallet>[];
          final walletMap = {for (final w in wallets) w.id: w};

          if (groups.isEmpty) {
            return const _EmptyGroupState();
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              96,
            ),
            itemCount: groups.length,
            itemBuilder: (_, index) =>
                _GroupCard(group: groups[index], walletMap: walletMap),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Terjadi kesalahan: $error', textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: () => ref.invalidate(walletGroupsStreamProvider),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({required this.group, required this.walletMap});

  final WalletGroup group;
  final Map<String, Wallet> walletMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;

    final memberWallets = group.walletIds
        .map((id) => walletMap[id])
        .whereType<Wallet>()
        .toList();
    final totalBalance = WalletAssetsCalculator.calculateTotalActiveAssets(
      memberWallets,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Slidable(
          key: Key(group.id),
          startActionPane: ActionPane(
            motion: const DrawerMotion(),
            children: [
              SlidableAction(
                onPressed: (_) =>
                    context.push('/add_edit_wallet_group', extra: group),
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
            padding: EdgeInsets.zero,
            child: Theme(
              data: theme.copyWith(
                dividerColor: colorScheme.surface.withAlpha(0),
              ),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    Icons.folder_rounded,
                    color: colorScheme.primary,
                    size: 22,
                  ),
                ),
                title: Text(
                  group.name,
                  style: AppTypography.cardTitle(context),
                ),
                subtitle: Row(
                  children: [
                    Text(
                      '${memberWallets.length} dompet • ',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                    CurrencyText(
                      totalBalance,
                      style: AppTypography.amount(
                        context,
                        color: colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                children: memberWallets.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Text(
                            'Belum ada dompet dalam grup ini',
                            style: AppTypography.caption(
                              context,
                              color: colors.subtleText,
                            ),
                          ),
                        ),
                      ]
                    : memberWallets
                          .map((w) => _MemberWalletTile(wallet: w))
                          .toList(),
              ),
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
        title: const Text('Hapus Grup?'),
        content: Text(
          'Hapus grup "${group.name}"?\nDompet di dalamnya tidak akan terhapus.',
        ),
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
      await ref.read(walletGroupRepositoryProvider).deleteGroup(group.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Grup berhasil dihapus')));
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

class _MemberWalletTile extends StatelessWidget {
  const _MemberWalletTile({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final accent = walletTypeColor(wallet.type, colors);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(walletTypeIcon(wallet.type), color: accent, size: 16),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              wallet.name,
              style: Theme.of(context).textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          CurrencyText(
            wallet.initialBalance,
            style: AppTypography.amount(
              context,
              color: colors.subtleText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyGroupState extends StatelessWidget {
  const _EmptyGroupState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Center(
      child: Padding(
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
                Icons.folder_open_rounded,
                size: 56,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Belum Ada Grup',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Buat grup untuk mengelompokkan dompet, misal Dana Darurat atau Tabungan.',
              textAlign: TextAlign.center,
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: () => context.push('/add_edit_wallet_group'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Grup Baru'),
            ),
          ],
        ),
      ),
    );
  }
}
