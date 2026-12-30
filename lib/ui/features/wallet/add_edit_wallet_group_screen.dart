import 'package:duwitku/core/providers/wallet_group_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/wallet_group.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/wallet_type_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Form tambah / ubah grup dompet berbasis Design System v4.1 (zero hardcoded color).
class AddEditWalletGroupScreen extends ConsumerStatefulWidget {
  const AddEditWalletGroupScreen({super.key, this.group});

  final WalletGroup? group;

  @override
  ConsumerState<AddEditWalletGroupScreen> createState() =>
      _AddEditWalletGroupScreenState();
}

class _AddEditWalletGroupScreenState
    extends ConsumerState<AddEditWalletGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final Set<String> _selectedWalletIds = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.group != null) {
      _nameController.text = widget.group!.name;
      _selectedWalletIds.addAll(widget.group!.walletIds);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return; // BR-11

    setState(() => _isLoading = true);
    final colors = context.duwitkuColors;
    final colorScheme = Theme.of(context).colorScheme;

    try {
      final repository = ref.read(walletGroupRepositoryProvider);
      final name = _nameController.text.trim();
      final walletIds = _selectedWalletIds.toList();

      if (widget.group != null) {
        await repository.updateGroup(
          groupId: widget.group!.id,
          name: name,
          walletIds: walletIds,
        );
      } else {
        await repository.addGroup(name: name, walletIds: walletIds);
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.group != null
                  ? 'Grup berhasil diperbarui'
                  : 'Grup berhasil dibuat',
              style: TextStyle(color: colors.onIncome),
            ),
            backgroundColor: colors.income,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan: $e',
              style: TextStyle(color: colorScheme.onError),
            ),
            backgroundColor: colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final isEditing = widget.group != null;
    final walletsAsync = ref.watch(walletsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Grup' : 'Buat Grup Baru',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXxl,
                          ),
                        ),
                        child: Icon(
                          Icons.folder_rounded,
                          size: 36,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    DuwitkuCard(
                      child: TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Grup',
                          hintText: 'Contoh: Dana Darurat, Tabungan',
                          prefixIcon: Icon(Icons.label_outline_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama grup tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Pilih Dompet',
                      style: AppTypography.sectionTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Centang dompet yang ingin dimasukkan ke grup ini',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    walletsAsync.when(
                      data: (wallets) {
                        final activeWallets = wallets
                            .where((w) => w.isActive)
                            .toList();
                        if (activeWallets.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Center(
                              child: Text(
                                'Belum ada dompet aktif',
                                style: AppTypography.caption(
                                  context,
                                  color: colors.subtleText,
                                ),
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: activeWallets
                              .map(
                                (wallet) => _WalletCheckboxTile(
                                  wallet: wallet,
                                  isSelected: _selectedWalletIds.contains(
                                    wallet.id,
                                  ),
                                  onChanged: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedWalletIds.add(wallet.id);
                                      } else {
                                        _selectedWalletIds.remove(wallet.id);
                                      }
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Text('Error: $error'),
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
                  child: FilledButton(
                    onPressed: _isLoading ? null : _save,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : Text(
                            isEditing ? 'Simpan Perubahan' : 'Buat Grup',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletCheckboxTile extends StatelessWidget {
  const _WalletCheckboxTile({
    required this.wallet,
    required this.isSelected,
    required this.onChanged,
  });

  final Wallet wallet;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final accent = walletTypeColor(wallet.type, colors);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DuwitkuCard(
        color: isSelected
            ? colorScheme.primaryContainer.withValues(alpha: 0.45)
            : colors.surfaceElevated,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        onTap: () => onChanged(!isSelected),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
              ),
              child: Icon(walletTypeIcon(wallet.type), color: accent, size: 19),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(wallet.name, style: AppTypography.cardTitle(context)),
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
            Checkbox(
              value: isSelected,
              onChanged: (v) => onChanged(v ?? false),
            ),
          ],
        ),
      ),
    );
  }
}
