import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/features/ai_input/widgets/batch_review_header.dart';
import 'package:duwitku/ui/features/ai_input/widgets/batch_review_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

/// Layar review batch tunggal untuk hasil Scan Struk, Input Suara, dan Chat AI,
/// menggantikan duplikasi `receipt_review_screen` & `voice_input_review_screen`.
class TransactionBatchReviewScreen extends ConsumerStatefulWidget {
  const TransactionBatchReviewScreen({
    super.key,
    required this.items,
    required this.sourceType,
    this.imageUrl,
  });

  final List<ReceiptItem> items;
  final SourceType sourceType;
  final String? imageUrl;

  @override
  ConsumerState<TransactionBatchReviewScreen> createState() =>
      _TransactionBatchReviewScreenState();
}

class _TransactionBatchReviewScreenState
    extends ConsumerState<TransactionBatchReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late List<ReceiptItem> _items;
  late List<int> _itemKeys;
  int _nextKey = 0;

  bool _isSaving = false;
  bool _userPickedWallet = false;
  String? _selectedWalletId;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    _items = List<ReceiptItem>.from(widget.items);
    _itemKeys = List<int>.generate(_items.length, (_) => _nextKey++);
  }

  void _resolveInitialWallet(
    List<Wallet> activeWallets,
    String? defaultWalletId,
  ) {
    if (activeWallets.isEmpty) return;
    if (_userPickedWallet &&
        _selectedWalletId != null &&
        activeWallets.any((w) => w.id == _selectedWalletId)) {
      return;
    }

    final aiWalletId = _items.isNotEmpty ? _items.first.walletId : null;
    if (aiWalletId != null && activeWallets.any((w) => w.id == aiWalletId)) {
      _selectedWalletId = aiWalletId;
    } else if (defaultWalletId != null &&
        activeWallets.any((w) => w.id == defaultWalletId)) {
      _selectedWalletId = defaultWalletId;
    } else {
      _selectedWalletId = activeWallets.first.id;
    }
  }

  double get _totalAmount =>
      _items.fold<double>(0.0, (sum, item) => sum + item.amount);

  void _addItem() {
    setState(() {
      _items.add(
        ReceiptItem(description: '', amount: 0, type: TransactionType.expense),
      );
      _itemKeys.add(_nextKey++);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
      _itemKeys.removeAt(index);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _saveTransactions() async {
    if (_isSaving) return; // BR-11: anti double-submit
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_selectedWalletId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Silakan pilih dompet')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      const userId = 'placeholder'; // Diisi ulang oleh RPC/repository
      final transactionDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final transactions = _items.map((item) {
        if (item.categoryId == null) {
          throw Exception('Semua item harus memiliki kategori');
        }
        return Transaction(
          id: const Uuid().v4(),
          userId: userId,
          categoryId: item.categoryId!,
          amount: item.amount,
          transactionDate: transactionDateTime,
          type: item.type,
          description: item.description.trim(),
          sourceType: widget.sourceType,
          receiptImageUrl: widget.imageUrl,
          walletId: _selectedWalletId!,
        );
      }).toList();

      await ref
          .read(transactionRepositoryProvider)
          .addTransactions(transactions);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${transactions.length} transaksi berhasil disimpan'),
          backgroundColor: context.duwitkuColors.income,
        ),
      );
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);
    final profileAsync = ref.watch(profileStreamProvider);
    final activeWallets = (walletsAsync.asData?.value ?? const <Wallet>[])
        .where((w) => w.isActive)
        .toList();

    _resolveInitialWallet(
      activeWallets,
      profileAsync.asData?.value.defaultWalletId,
    );

    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final meta = BatchSourceMeta.forSource(widget.sourceType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Transaksi'),
        actions: [
          if (!_isSaving && _items.isNotEmpty)
            IconButton(
              tooltip: 'Simpan Semua',
              icon: const Icon(Icons.check_circle),
              onPressed: _saveTransactions,
            ),
        ],
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : categoriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  const Center(child: Text('Gagal memuat kategori.')),
              data: (categories) {
                if (_items.isEmpty) {
                  return BatchReviewEmptyState(
                    meta: meta,
                    onAddManual: _addItem,
                  );
                }

                return Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      BatchReviewMetaHeader(
                        meta: meta,
                        activeWallets: activeWallets,
                        selectedWalletId: _selectedWalletId,
                        selectedDate: _selectedDate,
                        selectedTime: _selectedTime,
                        onWalletChanged: (id) => setState(() {
                          _userPickedWallet = true;
                          _selectedWalletId = id;
                        }),
                        onPickDate: _pickDate,
                        onPickTime: _pickTime,
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                          itemCount: _items.length + 1,
                          itemBuilder: (context, index) {
                            if (index == _items.length) {
                              return Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: OutlinedButton.icon(
                                  onPressed: _addItem,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Tambah Item'),
                                ),
                              );
                            }
                            return BatchReviewItemCard(
                              key: ValueKey(_itemKeys[index]),
                              item: _items[index],
                              index: index,
                              categories: categories,
                              onRemove: () => _removeItem(index),
                              onUpdate: (updated) =>
                                  setState(() => _items[index] = updated),
                            );
                          },
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          border: Border(
                            top: BorderSide(color: colorScheme.outlineVariant),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Total (${_items.length} item)',
                                      style: AppTypography.caption(
                                        context,
                                        color: colors.subtleText,
                                      ),
                                    ),
                                    CurrencyText(
                                      _totalAmount,
                                      style: AppTypography.amount(
                                        context,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: _isSaving ? null : _saveTransactions,
                                icon: const Icon(Icons.save),
                                label: const Text('Simpan Semua'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
