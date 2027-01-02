import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/use_cases/csv_transaction_importer.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Kartu pengaturan fallback dompet/kategori & pemetaan kolom CSV opsional.
class CsvColumnMappingCard extends StatelessWidget {
  const CsvColumnMappingCard({
    super.key,
    required this.headers,
    required this.mapping,
    required this.activeWallets,
    required this.selectedWalletId,
    required this.expenseCategories,
    required this.incomeCategories,
    required this.fallbackExpenseCategoryId,
    required this.fallbackIncomeCategoryId,
    required this.onWalletChanged,
    required this.onFallbackExpenseChanged,
    required this.onFallbackIncomeChanged,
    required this.onMappingChanged,
  });

  final List<String> headers;
  final CsvColumnMapping mapping;
  final List<Wallet> activeWallets;
  final String? selectedWalletId;
  final List<Category> expenseCategories;
  final List<Category> incomeCategories;
  final int? fallbackExpenseCategoryId;
  final int? fallbackIncomeCategoryId;
  final ValueChanged<String?> onWalletChanged;
  final ValueChanged<int?> onFallbackExpenseChanged;
  final ValueChanged<int?> onFallbackIncomeChanged;
  final ValueChanged<CsvColumnMapping> onMappingChanged;

  @override
  Widget build(BuildContext context) {
    final validWalletId = activeWallets.any((w) => w.id == selectedWalletId)
        ? selectedWalletId
        : null;
    final validExpenseId =
        expenseCategories.any((c) => c.id == fallbackExpenseCategoryId)
        ? fallbackExpenseCategoryId
        : null;
    final validIncomeId =
        incomeCategories.any((c) => c.id == fallbackIncomeCategoryId)
        ? fallbackIncomeCategoryId
        : null;

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pengaturan Import', style: AppTypography.sectionTitle(context)),
          const SizedBox(height: AppSpacing.md),
          if (activeWallets.isNotEmpty)
            DropdownButtonFormField<String>(
              key: ValueKey('csv_wallet_$validWalletId'),
              initialValue: validWalletId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Dompet Default',
                prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                isDense: true,
              ),
              items: activeWallets
                  .map(
                    (w) => DropdownMenuItem(value: w.id, child: Text(w.name)),
                  )
                  .toList(),
              onChanged: onWalletChanged,
            ),
          if (expenseCategories.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              key: ValueKey('csv_exp_$validExpenseId'),
              initialValue: validExpenseId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Kategori Pengeluaran Default',
                prefixIcon: Icon(Icons.arrow_upward_rounded),
                isDense: true,
              ),
              items: expenseCategories
                  .map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: onFallbackExpenseChanged,
            ),
          ],
          if (incomeCategories.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              key: ValueKey('csv_inc_$validIncomeId'),
              initialValue: validIncomeId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Kategori Pemasukan Default',
                prefixIcon: Icon(Icons.arrow_downward_rounded),
                isDense: true,
              ),
              items: incomeCategories
                  .map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: onFallbackIncomeChanged,
            ),
          ],
          if (headers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(top: AppSpacing.sm),
              title: Text(
                'Sesuaikan Pemetaan Kolom (${headers.length} kolom)',
                style: AppTypography.cardTitle(context),
              ),
              children: [
                _ColumnPicker(
                  label: 'Tanggal',
                  headers: headers,
                  value: mapping.dateIndex,
                  allowNull: false,
                  onChanged: (idx) {
                    if (idx != null) {
                      onMappingChanged(mapping.copyWith(dateIndex: idx));
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _ColumnPicker(
                  label: 'Nominal / Jumlah',
                  headers: headers,
                  value: mapping.amountIndex,
                  allowNull: false,
                  onChanged: (idx) {
                    if (idx != null) {
                      onMappingChanged(mapping.copyWith(amountIndex: idx));
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _ColumnPicker(
                  label: 'Deskripsi',
                  headers: headers,
                  value: mapping.descriptionIndex,
                  allowNull: true,
                  onChanged: (idx) =>
                      onMappingChanged(mapping.copyWith(descriptionIndex: idx)),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ColumnPicker(
                  label: 'Kategori',
                  headers: headers,
                  value: mapping.categoryIndex,
                  allowNull: true,
                  onChanged: (idx) =>
                      onMappingChanged(mapping.copyWith(categoryIndex: idx)),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ColumnPicker(
                  label: 'Tipe (Masuk/Keluar)',
                  headers: headers,
                  value: mapping.typeIndex,
                  allowNull: true,
                  onChanged: (idx) =>
                      onMappingChanged(mapping.copyWith(typeIndex: idx)),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ColumnPicker(
                  label: 'Dompet',
                  headers: headers,
                  value: mapping.walletIndex,
                  allowNull: true,
                  onChanged: (idx) =>
                      onMappingChanged(mapping.copyWith(walletIndex: idx)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ColumnPicker extends StatelessWidget {
  const _ColumnPicker({
    required this.label,
    required this.headers,
    required this.value,
    required this.allowNull,
    required this.onChanged,
  });

  final String label;
  final List<String> headers;
  final int? value;
  final bool allowNull;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = (value != null && value! >= 0 && value! < headers.length)
        ? value
        : (allowNull ? null : 0);

    return DropdownButtonFormField<int?>(
      key: ValueKey('col_${label}_$safeValue'),
      initialValue: safeValue,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        if (allowNull)
          const DropdownMenuItem<int?>(
            value: null,
            child: Text('(Tidak digunakan)'),
          ),
        for (var i = 0; i < headers.length; i++)
          DropdownMenuItem<int?>(
            value: i,
            child: Text('${i + 1}. ${headers[i]}'),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Dialog tempel teks CSV yang mengelola lifecycle controller secara aman.
class PasteCsvDialog extends StatefulWidget {
  const PasteCsvDialog({super.key, this.initialText = ''});

  final String initialText;

  @override
  State<PasteCsvDialog> createState() => _PasteCsvDialogState();
}

class _PasteCsvDialogState extends State<PasteCsvDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tempel Teks CSV'),
      content: SizedBox(
        width: double.maxFinite,
        child: TextField(
          key: const ValueKey('import_csv_paste_field'),
          controller: _controller,
          minLines: 5,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText:
                'Tanggal,Kategori,Deskripsi,Tipe,Jumlah\n2026-10-05,Makan,Bakso,Pengeluaran,25000',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const ValueKey('import_csv_load_button'),
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Muat CSV'),
        ),
      ],
    );
  }
}
