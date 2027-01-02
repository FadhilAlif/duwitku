import 'dart:convert';
import 'dart:io';

import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/use_cases/csv_transaction_importer.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/transactions/widgets/import_csv_preview_widgets.dart';
import 'package:duwitku/ui/features/transactions/widgets/import_csv_widgets.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Layar import riwayat transaksi dari file `.csv` atau tempel teks CSV.
class ImportCsvScreen extends ConsumerStatefulWidget {
  const ImportCsvScreen({super.key});

  @override
  ConsumerState<ImportCsvScreen> createState() => _ImportCsvScreenState();
}

class _ImportCsvScreenState extends ConsumerState<ImportCsvScreen> {
  String? _rawCsv;
  String? _sourceLabel;
  CsvColumnMapping? _customMapping;
  String? _selectedWalletId;
  int? _fallbackExpenseCategoryId;
  int? _fallbackIncomeCategoryId;
  bool _isImporting = false;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv', 'txt'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      String? content;
      if (file.bytes != null) {
        content = utf8.decode(file.bytes!, allowMalformed: true);
      } else if (file.path != null) {
        content = await File(file.path!).readAsString();
      }
      if (!mounted || content == null) return;

      setState(() {
        _rawCsv = content;
        _sourceLabel = file.name;
        _customMapping = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka file CSV: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _openPasteDialog() async {
    final pasted = await showDialog<String>(
      context: context,
      builder: (_) => PasteCsvDialog(initialText: _rawCsv ?? ''),
    );

    if (pasted != null && pasted.trim().isNotEmpty && mounted) {
      setState(() {
        _rawCsv = pasted;
        _sourceLabel = 'Teks CSV yang ditempel';
        _customMapping = null;
      });
    }
  }

  Future<void> _importTransactions(CsvParseResult result) async {
    if (_isImporting || result.validItems.isEmpty) return; // BR-11
    setState(() => _isImporting = true);

    try {
      final userId = ref.read(currentUserIdProvider) ?? 'placeholder';
      final transactions = CsvTransactionImporter.toTransactions(
        result.validItems,
        userId: userId,
      );
      await ref
          .read(transactionRepositoryProvider)
          .addTransactions(transactions);

      if (!mounted) return;
      final colors = context.duwitkuColors;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${transactions.length} transaksi berhasil diimpor.'),
          backgroundColor: colors.income,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengimpor transaksi: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final walletsAsync = ref.watch(walletsStreamProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final profileAsync = ref.watch(profileStreamProvider);

    final activeWallets = (walletsAsync.asData?.value ?? const <Wallet>[])
        .where((w) => w.isActive)
        .toList();
    final categories = categoriesAsync.asData?.value ?? const <Category>[];
    final expenseCategories = categories
        .where((c) => c.type == CategoryType.expense)
        .toList();
    final incomeCategories = categories
        .where((c) => c.type == CategoryType.income)
        .toList();

    final profileDefaultWalletId = profileAsync.asData?.value.defaultWalletId;
    final effectiveWalletId =
        activeWallets.any((w) => w.id == _selectedWalletId)
        ? _selectedWalletId!
        : (activeWallets.any((w) => w.id == profileDefaultWalletId)
              ? profileDefaultWalletId!
              : (activeWallets.isNotEmpty ? activeWallets.first.id : ''));
    final effectiveExpenseId =
        expenseCategories.any((c) => c.id == _fallbackExpenseCategoryId)
        ? _fallbackExpenseCategoryId
        : expenseCategories.firstOrNull?.id;
    final effectiveIncomeId =
        incomeCategories.any((c) => c.id == _fallbackIncomeCategoryId)
        ? _fallbackIncomeCategoryId
        : incomeCategories.firstOrNull?.id;

    final parseResult = (_rawCsv != null && _rawCsv!.trim().isNotEmpty)
        ? CsvTransactionImporter.parseCsv(
            rawContent: _rawCsv!,
            categories: categories,
            activeWallets: activeWallets,
            defaultWalletId: effectiveWalletId,
            fallbackExpenseCategoryId: effectiveExpenseId,
            fallbackIncomeCategoryId: effectiveIncomeId,
            customMapping: _customMapping,
          )
        : null;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(title: const Text('Import CSV'), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                DuwitkuCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                            child: Icon(
                              Icons.upload_file_rounded,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _sourceLabel ?? 'Pilih Sumber Data CSV',
                                  style: AppTypography.cardTitle(context),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Mendukung ekspor Duwitku maupun aplikasi lain (, atau ;)',
                                  style: AppTypography.caption(
                                    context,
                                    color: colors.subtleText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _isImporting ? null : _pickFile,
                              icon: const Icon(Icons.folder_open_rounded),
                              label: const Text('Pilih File .CSV'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('import_csv_paste_button'),
                              onPressed: _isImporting ? null : _openPasteDialog,
                              icon: const Icon(Icons.content_paste_rounded),
                              label: const Text('Tempel Teks'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (parseResult != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  CsvColumnMappingCard(
                    headers: parseResult.headers,
                    mapping: parseResult.mapping,
                    activeWallets: activeWallets,
                    selectedWalletId: effectiveWalletId,
                    expenseCategories: expenseCategories,
                    incomeCategories: incomeCategories,
                    fallbackExpenseCategoryId: effectiveExpenseId,
                    fallbackIncomeCategoryId: effectiveIncomeId,
                    onWalletChanged: (id) =>
                        setState(() => _selectedWalletId = id),
                    onFallbackExpenseChanged: (id) =>
                        setState(() => _fallbackExpenseCategoryId = id),
                    onFallbackIncomeChanged: (id) =>
                        setState(() => _fallbackIncomeCategoryId = id),
                    onMappingChanged: (next) =>
                        setState(() => _customMapping = next),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CsvImportSummaryCard(result: parseResult),
                  if (parseResult.validItems.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      parseResult.validItems.length > 20
                          ? 'Pratinjau (20 dari ${parseResult.validItems.length})'
                          : 'Pratinjau Transaksi (${parseResult.validItems.length})',
                      style: AppTypography.sectionTitle(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final item in parseResult.validItems.take(20))
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: CsvImportPreviewTile(item: item),
                      ),
                  ],
                ],
              ],
            ),
          ),
          if (parseResult != null && parseResult.validItems.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                border: Border(top: BorderSide(color: colors.cardBorder)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('import_csv_submit_button'),
                    onPressed: _isImporting
                        ? null
                        : () => _importTransactions(parseResult),
                    icon: _isImporting
                        ? SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.cloud_upload_rounded),
                    label: Text(
                      _isImporting
                          ? 'Mengimpor...'
                          : 'Import ${parseResult.validItems.length} Transaksi',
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
