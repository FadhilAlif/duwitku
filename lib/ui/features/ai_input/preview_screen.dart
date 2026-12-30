import 'dart:async';
import 'dart:io';

import 'package:duwitku/core/providers/gemini_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  const PreviewScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  bool _isLoading = false;
  String _loadingStatus = '';

  Future<void> _processReceipt() async {
    if (_isLoading) return; // BR-11: anti double-submit
    setState(() {
      _isLoading = true;
      _loadingStatus = 'Menganalisis struk...';
    });

    try {
      final file = File(widget.imagePath);
      final receiptService = ref.read(receiptServiceProvider);

      // 1. Fetch wallets untuk konteks AI dan jalankan OCR lebih dulu (BR-13)
      final wallets = await ref.read(walletsStreamProvider.future);
      final items = await receiptService.analyzeReceipt(file, wallets);

      if (!mounted) return;
      if (items.isEmpty) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tidak ada item transaksi yang terdeteksi pada struk.',
            ),
          ),
        );
        return;
      }

      // 2. Unggah foto struk hanya setelah OCR berhasil (hindari file yatim)
      setState(() => _loadingStatus = 'Mengunggah foto struk...');
      final imageUrl = await receiptService.uploadReceiptImage(file);

      if (!mounted) {
        unawaited(receiptService.deleteReceiptImageByUrl(imageUrl));
        return;
      }

      setState(() => _isLoading = false);

      // 3. Navigasi ke layar batch review tunggal via GoRouter
      context.push(
        '/batch_review',
        extra: {
          'items': items,
          'sourceType': SourceType.receiptScan,
          'imageUrl': imageUrl,
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memproses struk: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;
    ref.watch(walletsStreamProvider);

    return Scaffold(
      backgroundColor: colorScheme.scrim,
      appBar: AppBar(
        backgroundColor: colorScheme.scrim,
        foregroundColor: colors.onHero,
        title: const Text('Pratinjau Struk'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Gunakan foto',
            icon: const Icon(Icons.check_rounded),
            onPressed: _isLoading ? null : _processReceipt,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Center(
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Image.file(
                      File(widget.imagePath),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: colorScheme.scrim,
                  border: Border(
                    top: BorderSide(
                      color: colors.onHero.withValues(alpha: 0.14),
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isLoading ? null : () => context.pop(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Ambil Ulang'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.onHero,
                            side: BorderSide(
                              color: colors.onHero.withValues(alpha: 0.45),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isLoading ? null : _processReceipt,
                          icon: const Icon(Icons.auto_awesome_rounded),
                          label: const Text('Gunakan Foto'),
                          style: FilledButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading)
            ColoredBox(
              color: colorScheme.scrim.withValues(alpha: 0.65),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: DuwitkuCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.lg,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: colorScheme.primary),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          _loadingStatus,
                          style: AppTypography.cardTitle(
                            context,
                            color: colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
