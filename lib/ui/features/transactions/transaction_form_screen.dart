import 'package:collection/collection.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_amount_card.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_category_picker.dart';
import 'package:duwitku/ui/features/transactions/widgets/transaction_details_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.transaction});

  final t.Transaction? transaction;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  Category? _selectedCategory;
  String? _selectedWalletId;
  t.TransactionType _transactionType = t.TransactionType.expense;
  bool _showAllCategories = false;
  bool _isSubmitting = false;
  bool _categoryInitialized = false;
  bool _userPickedWallet = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.transaction == null
          ? ''
          : NumberFormat.decimalPattern(
              'id_ID',
            ).format(widget.transaction!.amount.round()),
    );
    _descriptionController = TextEditingController(
      text: widget.transaction?.description ?? '',
    );

    if (widget.transaction != null) {
      final trx = widget.transaction!;
      _selectedDate = trx.transactionDate;
      _selectedTime = TimeOfDay.fromDateTime(trx.transactionDate);
      _transactionType = trx.type;
    }
  }

  /// Menentukan dompet awal secara reaktif (tanpa setState di callback async):
  /// pilihan manual user selalu dipertahankan; transaksi yang diedit memakai
  /// dompetnya, transaksi baru memakai dompet default profil, lalu fallback ke
  /// dompet aktif pertama.
  void _resolveInitialWallet(List<Wallet> wallets, String? defaultWalletId) {
    if (wallets.isEmpty) return;
    final current = _selectedWalletId;
    if (_userPickedWallet &&
        current != null &&
        wallets.any((w) => w.id == current)) {
      return;
    }

    final editingWalletId = widget.transaction?.walletId;
    if (editingWalletId != null &&
        wallets.any((w) => w.id == editingWalletId)) {
      _selectedWalletId = editingWalletId;
    } else if (defaultWalletId != null &&
        wallets.any((w) => w.id == defaultWalletId)) {
      _selectedWalletId = defaultWalletId;
    } else {
      _selectedWalletId = wallets.first.id;
    }
  }

  /// Memilih kategori awal hanya sekali untuk mode edit, sehingga mengganti
  /// tipe transaksi tidak mengembalikan kategori lama (BR-03).
  void _resolveInitialCategory(List<Category> categories) {
    if (_categoryInitialized) return;
    _categoryInitialized = true;
    final trx = widget.transaction;
    if (trx == null) return;
    _selectedCategory = categories.firstWhereOrNull(
      (c) => c.id == trx.categoryId,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Silakan pilih kategori')));
      return;
    }
    if (_selectedWalletId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Silakan pilih dompet')));
      return;
    }

    final amount =
        double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus lebih dari nol')),
      );
      return;
    }
    final description = _descriptionController.text.trim();
    final repo = ref.read(transactionRepositoryProvider);

    if (_isSubmitting) return; // BR-11: anti double-submit
    setState(() => _isSubmitting = true);

    try {
      final transactionDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      if (widget.transaction == null) {
        final newTransaction = t.Transaction(
          id: const Uuid().v4(),
          userId: '',
          categoryId: _selectedCategory!.id,
          amount: amount,
          transactionDate: transactionDateTime,
          type: _transactionType,
          description: description.isNotEmpty ? description : null,
          sourceType: t.SourceType.app,
          walletId: _selectedWalletId!,
        );
        await repo.addTransaction(newTransaction);
      } else {
        final updatedTransaction = t.Transaction(
          id: widget.transaction!.id,
          userId: widget.transaction!.userId,
          categoryId: _selectedCategory!.id,
          amount: amount,
          transactionDate: transactionDateTime,
          type: _transactionType,
          description: description.isNotEmpty ? description : null,
          sourceType: widget.transaction!.sourceType,
          receiptImageUrl: widget.transaction!.receiptImageUrl,
          walletId: _selectedWalletId!,
        );
        await repo.updateTransaction(updatedTransaction);
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan transaksi: ${e.toString().replaceFirst('Exception: ', '')}',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final isExpense = _transactionType == t.TransactionType.expense;
    final buttonBg = isExpense ? colors.expense : colors.income;
    final buttonFg = isExpense ? colors.onExpense : colors.onIncome;

    final walletsAsync = ref.watch(walletsStreamProvider);
    final profileAsync = ref.watch(profileStreamProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    final wallets = walletsAsync.asData?.value ?? const <Wallet>[];
    final selectableWallets = wallets
        .where((w) => w.isActive || w.id == widget.transaction?.walletId)
        .toList();
    if (selectableWallets.isNotEmpty) {
      _resolveInitialWallet(
        selectableWallets,
        profileAsync.asData?.value.defaultWalletId,
      );
    }
    if (categoriesAsync.hasValue) {
      _resolveInitialCategory(categoriesAsync.requireValue);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction == null ? 'Tambah Transaksi' : 'Ubah Transaksi',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TransactionAmountCard(
                      controller: _amountController,
                      transactionType: _transactionType,
                      onTypeChanged: (type) => setState(() {
                        _transactionType = type;
                        _selectedCategory = null;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Kategori',
                      style: AppTypography.sectionTitle(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TransactionCategoryPicker(
                      transactionType: _transactionType,
                      selectedCategory: _selectedCategory,
                      onCategorySelected: (category) =>
                          setState(() => _selectedCategory = category),
                      showAll: _showAllCategories,
                      onShowAll: () =>
                          setState(() => _showAllCategories = true),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TransactionDetailsSection(
                      wallets: selectableWallets,
                      selectedWalletId: _selectedWalletId,
                      onWalletChanged: (walletId) => setState(() {
                        _userPickedWallet = true;
                        _selectedWalletId = walletId;
                      }),
                      selectedDate: _selectedDate,
                      selectedTime: _selectedTime,
                      descriptionController: _descriptionController,
                      onDateChanged: (date) =>
                          setState(() => _selectedDate = date),
                      onTimeChanged: (time) =>
                          setState(() => _selectedTime = time),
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
                    onPressed: _isSubmitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: buttonBg,
                      foregroundColor: buttonFg,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isSubmitting
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: buttonFg,
                            ),
                          )
                        : Text(
                            widget.transaction == null ? 'Simpan' : 'Perbarui',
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
