import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/wallet/widgets/wallet_type_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Form tambah / ubah dompet dengan Design System v4.1 dan format ribuan awal.
class AddEditWalletScreen extends ConsumerStatefulWidget {
  const AddEditWalletScreen({super.key, this.wallet});

  final Wallet? wallet;

  @override
  ConsumerState<AddEditWalletScreen> createState() =>
      _AddEditWalletScreenState();
}

class _AddEditWalletScreenState extends ConsumerState<AddEditWalletScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  WalletType _selectedType = WalletType.bank;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.wallet != null) {
      _nameController.text = widget.wallet!.name;
      _balanceController.text = NumberFormat.decimalPattern(
        'id_ID',
      ).format(widget.wallet!.initialBalance.round());
      _selectedType = widget.wallet!.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _saveWallet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return; // BR-11

    setState(() => _isLoading = true);
    final colors = context.duwitkuColors;
    final colorScheme = Theme.of(context).colorScheme;

    try {
      final repository = ref.read(walletRepositoryProvider);
      final name = _nameController.text.trim();
      final balanceStr = _balanceController.text.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      final balance = double.tryParse(balanceStr) ?? 0.0;

      if (widget.wallet != null) {
        await repository.updateWallet(
          Wallet(
            id: widget.wallet!.id,
            userId: widget.wallet!.userId,
            name: name,
            initialBalance: balance,
            type: _selectedType,
            isActive: widget.wallet!.isActive,
            createdAt: widget.wallet!.createdAt,
          ),
        );
      } else {
        await repository.addWallet(
          Wallet(
            id: '',
            userId: '',
            name: name,
            initialBalance: balance,
            type: _selectedType,
            isActive: true,
          ),
        );
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.wallet != null
                  ? 'Dompet berhasil diperbarui'
                  : 'Dompet berhasil ditambahkan',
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
    final isEditing = widget.wallet != null;
    final accent = walletTypeColor(_selectedType, colors);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Dompet' : 'Tambah Dompet',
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
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXxl,
                          ),
                        ),
                        child: Icon(
                          walletTypeIcon(_selectedType),
                          size: 40,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    DuwitkuCard(
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Dompet',
                              hintText: 'Contoh: BCA, Dompet Saku',
                              prefixIcon: Icon(
                                Icons.account_balance_wallet_outlined,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama dompet tidak boleh kosong';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<WalletType>(
                            initialValue: _selectedType,
                            dropdownColor: colors.surfaceElevated,
                            decoration: const InputDecoration(
                              labelText: 'Jenis Dompet',
                              prefixIcon: Icon(Icons.category_outlined),
                            ),
                            items: WalletType.values.map((type) {
                              final typeColor = walletTypeColor(type, colors);
                              return DropdownMenuItem(
                                value: type,
                                child: Row(
                                  children: [
                                    Icon(
                                      walletTypeIcon(type),
                                      size: 20,
                                      color: typeColor,
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Text(type.displayName),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedType = value);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _balanceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              CurrencyInputFormatter(
                                thousandSeparator: ThousandSeparator.Period,
                                mantissaLength: 0,
                              ),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Saldo Awal',
                              prefixText: 'Rp ',
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Saldo awal tidak boleh kosong';
                              }
                              return null;
                            },
                          ),
                        ],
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
                  child: FilledButton(
                    onPressed: _isLoading ? null : _saveWallet,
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
                            isEditing ? 'Simpan Perubahan' : 'Buat Dompet',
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
