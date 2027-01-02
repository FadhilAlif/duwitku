import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/transfer_hero_amount_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/transfer_wallet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Layar Transfer antar dompet bergaya Olivo (BR-05 atomik RPC & guard BR-11).
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key, this.sourceWallet});

  final Wallet? sourceWallet;

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  Wallet? _fromWallet;
  Wallet? _toWallet;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fromWallet = widget.sourceWallet;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _executeTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return; // BR-11

    if (_fromWallet == null || _toWallet == null) {
      _showError('Pilih dompet asal dan tujuan');
      return;
    }
    if (_fromWallet!.id == _toWallet!.id) {
      _showError('Dompet asal dan tujuan tidak boleh sama');
      return;
    }

    final amountStr = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = double.tryParse(amountStr) ?? 0.0;
    if (amount <= 0) {
      _showError('Nominal transfer harus lebih dari 0');
      return;
    }
    if (amount > _fromWallet!.initialBalance) {
      _showError(
        'Saldo tidak mencukupi. Saldo saat ini: ${CurrencyText.format(_fromWallet!.initialBalance)}',
      );
      return;
    }

    setState(() => _isLoading = true);
    final colors = context.duwitkuColors;

    try {
      final note = _noteController.text.trim();
      await ref
          .read(walletRepositoryProvider)
          .transferFunds(
            fromWalletId: _fromWallet!.id,
            toWalletId: _toWallet!.id,
            amount: amount,
            note: note.isEmpty ? null : note,
          );

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Berhasil transfer ${CurrencyText.format(amount)} '
              'dari ${_fromWallet!.name} ke ${_toWallet!.name}',
              style: TextStyle(color: colors.onIncome),
            ),
            backgroundColor: colors.income,
          ),
        );
      }
    } catch (e) {
      if (mounted) _showError('Gagal transfer: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: colorScheme.onError)),
        backgroundColor: colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final walletsAsync = ref.watch(walletsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transfer Dana',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            key: const ValueKey('transfer_appbar_history_button'),
            tooltip: 'Riwayat Transfer',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/transfer_history'),
          ),
        ],
      ),
      body: walletsAsync.when(
        data: (wallets) {
          final activeWallets = wallets.where((w) => w.isActive).toList();
          if (activeWallets.length < 2) {
            return const _InsufficientWalletsState();
          }

          if (_fromWallet != null) {
            final updated = activeWallets
                .where((w) => w.id == _fromWallet!.id)
                .firstOrNull;
            if (updated != null) _fromWallet = updated;
          }
          if (_toWallet != null) {
            final updated = activeWallets
                .where((w) => w.id == _toWallet!.id)
                .firstOrNull;
            if (updated != null) _toWallet = updated;
          }

          final destinationWallets = activeWallets
              .where((w) => w.id != _fromWallet?.id)
              .toList();

          return Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: AppSpacing.pagePadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TransferWalletSelector(
                          activeWallets: activeWallets,
                          destinationWallets: destinationWallets,
                          fromWallet: _fromWallet,
                          toWallet: _toWallet,
                          onFromChanged: (wallet) => setState(() {
                            _fromWallet = wallet;
                            if (_toWallet?.id == wallet?.id) {
                              _toWallet = null;
                            }
                          }),
                          onToChanged: (wallet) =>
                              setState(() => _toWallet = wallet),
                          onSwap: (_fromWallet != null && _toWallet != null)
                              ? () => setState(() {
                                  final tmp = _fromWallet;
                                  _fromWallet = _toWallet;
                                  _toWallet = tmp;
                                })
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TransferHeroAmountCard(
                          controller: _amountController,
                          availableBalance: _fromWallet?.initialBalance,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        DuwitkuCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: TextFormField(
                            controller: _noteController,
                            maxLines: 2,
                            maxLength: 200,
                            decoration: InputDecoration(
                              labelText: 'Catatan (Opsional)',
                              hintText: 'Contoh: Top up e-wallet bulanan',
                              prefixIcon: Icon(
                                Icons.note_alt_outlined,
                                color: colors.subtleText,
                              ),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    border: Border(top: BorderSide(color: colors.cardBorder)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isLoading ? null : _executeTransfer,
                        icon: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: colorScheme.onPrimary,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: Text(
                          _isLoading ? 'Memproses...' : 'Transfer Sekarang',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Terjadi kesalahan: $error')),
      ),
    );
  }
}

class _InsufficientWalletsState extends StatelessWidget {
  const _InsufficientWalletsState();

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
                Icons.swap_horiz_rounded,
                size: 56,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Minimal 2 Dompet Aktif',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tambahkan minimal 2 dompet aktif untuk melakukan transfer dana.',
              textAlign: TextAlign.center,
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: () => context.push('/add_edit_wallet'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Dompet'),
            ),
          ],
        ),
      ),
    );
  }
}
