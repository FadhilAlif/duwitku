import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/wallet_transfer.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Layar daftar riwayat transfer antar dompet (`wallet_transfers`).
class TransferHistoryScreen extends ConsumerWidget {
  const TransferHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final transfersAsync = ref.watch(walletTransfersStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);
    final isBalanceVisible = ref.watch(isWalletBalanceVisibleProvider);

    final walletById = <String, Wallet>{
      for (final wallet in walletsAsync.asData?.value ?? const <Wallet>[])
        wallet.id: wallet,
    };

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Riwayat Transfer'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Transfer Baru',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/transfer'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(walletTransfersStreamProvider);
          await Future<void>.delayed(const Duration(milliseconds: 300));
        },
        child: transfersAsync.when(
          data: (transfers) {
            if (transfers.isEmpty) {
              return _EmptyTransferHistoryState(
                onTransfer: () => context.push('/transfer'),
              );
            }

            final totalVolume = transfers.fold<double>(
              0,
              (sum, t) => sum + t.amount,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _TransferSummaryHero(
                  count: transfers.length,
                  totalVolume: totalVolume,
                  isBalanceVisible: isBalanceVisible,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Daftar Transfer',
                  style: AppTypography.sectionTitle(context),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final transfer in transfers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                    child: _TransferHistoryTile(
                      transfer: transfer,
                      fromName:
                          walletById[transfer.fromWalletId]?.name ??
                          'Dompet Terhapus',
                      toName:
                          walletById[transfer.toWalletId]?.name ??
                          'Dompet Terhapus',
                      isBalanceVisible: isBalanceVisible,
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
                child: DuwitkuCard(child: SizedBox(height: 56)),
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
                    'Gagal memuat riwayat transfer: $error',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption(
                      context,
                      color: colors.subtleText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: () =>
                        ref.invalidate(walletTransfersStreamProvider),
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

class _TransferSummaryHero extends StatelessWidget {
  const _TransferSummaryHero({
    required this.count,
    required this.totalVolume,
    required this.isBalanceVisible,
  });

  final int count;
  final double totalVolume;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final onHero = colors.onHero;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg + 2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.heroGradientStart, colors.heroGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Volume Transfer',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: onHero.withValues(alpha: 0.86),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: onHero.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    '$count Transaksi',
                    style: AppTypography.caption(
                      context,
                      color: onHero,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            CurrencyText(
              totalVolume,
              isVisible: isBalanceVisible,
              style: AppTypography.heroAmount(context, color: onHero),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _TransferHistoryTile extends StatelessWidget {
  const _TransferHistoryTile({
    required this.transfer,
    required this.fromName,
    required this.toName,
    required this.isBalanceVisible,
  });

  final WalletTransfer transfer;
  final String fromName;
  final String toName;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final formattedDate = DateFormat(
      'd MMM yyyy • HH:mm',
      'id_ID',
    ).format(transfer.createdAt);
    final note = transfer.note?.trim();

    return DuwitkuCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              Icons.swap_horiz_rounded,
              color: colorScheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$fromName → $toName',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formattedDate,
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
                if (note != null && note.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    note,
                    style: AppTypography.caption(
                      context,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          CurrencyText(
            transfer.amount,
            isVisible: isBalanceVisible,
            style: AppTypography.amount(
              context,
              color: colorScheme.primary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTransferHistoryState extends StatelessWidget {
  const _EmptyTransferHistoryState({required this.onTransfer});

  final VoidCallback onTransfer;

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
                Icons.swap_horiz_rounded,
                size: 56,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Belum Ada Riwayat Transfer',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Pindahkan dana antar dompet Anda dan seluruh catatannya akan tampil di sini.',
              textAlign: TextAlign.center,
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: onTransfer,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Transfer Dana'),
            ),
          ],
        ),
      ),
    );
  }
}
