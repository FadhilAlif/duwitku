import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Metadata label, ikon, dan pesan kosong berdasarkan sumber input AI.
class BatchSourceMeta {
  const BatchSourceMeta({
    required this.badgeIcon,
    required this.badgeLabel,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.retryIcon,
    required this.retryLabel,
  });

  final IconData badgeIcon;
  final String badgeLabel;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final IconData retryIcon;
  final String retryLabel;

  static BatchSourceMeta forSource(
    SourceType sourceType,
  ) => switch (sourceType) {
    SourceType.voiceInput => const BatchSourceMeta(
      badgeIcon: Icons.mic,
      badgeLabel: 'Voice Input',
      emptyIcon: Icons.mic_off_outlined,
      emptyTitle: 'Suara Tidak Terdeteksi',
      emptyMessage:
          'Kami tidak dapat mengenali transaksi dari suara Anda. Silakan coba lagi atau masukkan item secara manual.',
      retryIcon: Icons.mic,
      retryLabel: 'Coba Lagi',
    ),
    SourceType.chatPrompt => const BatchSourceMeta(
      badgeIcon: Icons.chat_bubble_outline,
      badgeLabel: 'Chat AI',
      emptyIcon: Icons.chat_bubble_outline,
      emptyTitle: 'Transaksi Tidak Terdeteksi',
      emptyMessage:
          'Tidak ada item transaksi yang dapat diekstrak. Tambahkan item secara manual atau ulangi chat.',
      retryIcon: Icons.arrow_back,
      retryLabel: 'Kembali',
    ),
    _ => const BatchSourceMeta(
      badgeIcon: Icons.qr_code_scanner,
      badgeLabel: 'Scan Struk',
      emptyIcon: Icons.receipt_long_outlined,
      emptyTitle: 'Struk Tidak Terbaca',
      emptyMessage:
          'Kami tidak dapat menemukan item pada gambar ini. Silakan coba scan ulang atau masukkan item secara manual.',
      retryIcon: Icons.camera_alt_outlined,
      retryLabel: 'Scan Ulang',
    ),
  };
}

/// Header sumber input AI, pemilih dompet aktif, serta pemilih tanggal & waktu.
class BatchReviewMetaHeader extends StatelessWidget {
  const BatchReviewMetaHeader({
    super.key,
    required this.meta,
    required this.activeWallets,
    required this.selectedWalletId,
    required this.selectedDate,
    required this.selectedTime,
    required this.onWalletChanged,
    required this.onPickDate,
    required this.onPickTime,
  });

  final BatchSourceMeta meta;
  final List<Wallet> activeWallets;
  final String? selectedWalletId;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final ValueChanged<String?> onWalletChanged;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final validWalletId = activeWallets.any((w) => w.id == selectedWalletId)
        ? selectedWalletId
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 2,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(meta.badgeIcon, size: 16, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  meta.badgeLabel,
                  style: AppTypography.caption(
                    context,
                    color: colorScheme.onPrimaryContainer,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (activeWallets.isNotEmpty)
            DropdownButtonFormField<String>(
              key: ValueKey(validWalletId),
              initialValue: validWalletId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Dompet',
                prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: activeWallets
                  .map(
                    (wallet) => DropdownMenuItem(
                      value: wallet.id,
                      child: Text(wallet.name),
                    ),
                  )
                  .toList(),
              onChanged: onWalletChanged,
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                  DateFormat('d MMM yyyy', 'id_ID').format(selectedDate),
                ),
                onPressed: onPickDate,
              ),
              const SizedBox(width: AppSpacing.sm),
              ActionChip(
                avatar: const Icon(Icons.access_time, size: 16),
                label: Text(
                  '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                ),
                onPressed: onPickTime,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tampilan kosong ketika AI tidak mendeteksi item transaksi.
class BatchReviewEmptyState extends StatelessWidget {
  const BatchReviewEmptyState({
    super.key,
    required this.meta,
    required this.onAddManual,
  });

  final BatchSourceMeta meta;
  final VoidCallback onAddManual;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                meta.emptyIcon,
                size: 56,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              meta.emptyTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              meta.emptyMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: onAddManual,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Manual'),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: Icon(meta.retryIcon),
              label: Text(meta.retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}
