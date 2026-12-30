import 'package:duwitku/models/receipt_item.dart';
import 'package:duwitku/models/transaction.dart';
import 'package:duwitku/models/user_profile.dart';
import 'package:duwitku/models/wallet.dart';
import 'package:duwitku/providers/category_provider.dart';
import 'package:duwitku/providers/profile_provider.dart';
import 'package:duwitku/providers/transaction_provider.dart';
import 'package:duwitku/models/category.dart';
import 'package:duwitku/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class VoiceInputReviewScreen extends ConsumerStatefulWidget {
  final List<ReceiptItem> items;

  const VoiceInputReviewScreen({super.key, required this.items});

  @override
  ConsumerState<VoiceInputReviewScreen> createState() =>
      _VoiceInputReviewScreenState();
}

class _VoiceInputReviewScreenState
    extends ConsumerState<VoiceInputReviewScreen> {
  late List<ReceiptItem> _items;
  bool _isSaving = false;
  final _formKey = GlobalKey<FormState>();
  String? _selectedWalletId;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.items);
    // Initialize wallet selection after first frame to ensure providers are ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeWallet();
      }
    });
  }

  Future<void> _initializeWallet() async {
    try {
      // Use read instead of future to get current state without waiting
      final walletsState = ref.read(walletsStreamProvider);
      final profileState = ref.read(profileStreamProvider);

      // Handle different async states
      List<Wallet> wallets = [];
      UserProfile? profile;

      walletsState.whenData((data) => wallets = data);
      profileState.whenData((data) => profile = data);

      // If data is not loaded yet, wait for it
      if (wallets.isEmpty) {
        try {
          wallets = await ref.read(walletsStreamProvider.future);
        } catch (e) {
          debugPrint('Error loading wallets: $e');
          wallets = [];
        }
      }

      if (profile == null) {
        try {
          profile = await ref.read(profileStreamProvider.future);
        } catch (e) {
          debugPrint('Error loading profile: $e');
          // Continue without profile, wallet selection will use first wallet
        }
      }

      if (wallets.isNotEmpty) {
        if (mounted) {
          setState(() {
            // Try to use wallet ID from the first item if available (AI detected)
            if (_items.isNotEmpty &&
                _items.first.walletId != null &&
                wallets.any((w) => w.id == _items.first.walletId)) {
              _selectedWalletId = _items.first.walletId;
            }
            // Fallback to default wallet from profile
            else if (profile?.defaultWalletId != null &&
                wallets.any((w) => w.id == profile!.defaultWalletId)) {
              _selectedWalletId = profile!.defaultWalletId;
            }
            // Last resort: first available wallet
            else {
              _selectedWalletId = wallets.first.id;
            }
          });
        }
      }
    } catch (e) {
      // Silently fail during initialization, user can still select wallet manually
      debugPrint('Warning: Failed to initialize wallet: $e');
    }
  }

  double get _totalAmount {
    return _items.fold(0, (sum, item) => sum + item.amount);
  }

  void _addItem() {
    setState(() {
      _items.add(
        ReceiptItem(description: '', amount: 0, type: TransactionType.expense),
      );
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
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
      const userId = 'placeholder'; // Will be set by repository

      // Combine selected date with selected time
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
          description: item.description,
          sourceType: SourceType.voiceInput, // Changed to voiceInput
          receiptImageUrl: null, // No image for voice input
          walletId: _selectedWalletId!,
        );
      }).toList();

      await ref
          .read(transactionRepositoryProvider)
          .addTransactions(transactions);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${transactions.length} transaksi berhasil disimpan'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/main'); // Navigate to home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Voice Input'), // Changed title
        elevation: 0,
        actions: [
          if (!_isSaving)
            IconButton(
              icon: const Icon(Icons.check_circle),
              onPressed: _saveTransactions,
              tooltip: 'Simpan Semua',
            ),
        ],
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : categoriesAsync.when(
              data: (categories) {
                if (_items.isEmpty) {
                  return _buildEmptyState();
                }
                return Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Total Amount Summary Card
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.primaryContainer,
                              theme.colorScheme.secondaryContainer,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.1,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.keyboard_voice, // Changed icon
                                  color: theme.colorScheme.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Total Transaksi',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        NumberFormat.currency(
                                          locale: 'id_ID',
                                          symbol: 'Rp ',
                                          decimalDigits: 0,
                                        ).format(_totalAmount),
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_items.length} item',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onPrimaryContainer
                                                  .withValues(alpha: 0.7),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.mic, // Changed icon
                                        size: 16,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Voice Input', // Changed text
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Date and Time Selection Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: theme.colorScheme.outline.withValues(
                                alpha: 0.2,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.calendar_today),
                                title: const Text(
                                  'Tanggal',
                                  style: TextStyle(fontSize: 15),
                                ),
                                trailing: ActionChip(
                                  avatar: const Icon(Icons.keyboard_arrow_down),
                                  label: Text(_formatDate(_selectedDate)),
                                  onPressed: () => _selectDate(context),
                                ),
                              ),
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              ListTile(
                                leading: const Icon(Icons.access_time),
                                title: const Text(
                                  'Waktu',
                                  style: TextStyle(fontSize: 15),
                                ),
                                trailing: ActionChip(
                                  avatar: const Icon(Icons.keyboard_arrow_down),
                                  label: Text(
                                    '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                                  ),
                                  onPressed: () => _selectTime(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Wallet Selection
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: walletsAsync.when(
                          data: (wallets) => DropdownButtonFormField<String>(
                            initialValue: _selectedWalletId,
                            decoration: InputDecoration(
                              labelText: 'Bayar Menggunakan',
                              prefixIcon: const Icon(
                                Icons.account_balance_wallet,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            items: wallets.map((wallet) {
                              return DropdownMenuItem(
                                value: wallet.id,
                                child: Text(
                                  '${wallet.name} (${wallet.type.displayName})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedWalletId = value;
                              });
                            },
                            validator: (value) =>
                                value == null ? 'Pilih dompet' : null,
                          ),
                          loading: () => const LinearProgressIndicator(),
                          error: (_, __) => const Text('Gagal memuat dompet'),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Items List
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount:
                              _items.length + 1, // +1 for "Add Item" button
                          itemBuilder: (context, index) {
                            if (index == _items.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: OutlinedButton.icon(
                                  onPressed: _addItem,
                                  icon: const Icon(Icons.add_circle_outline),
                                  label: const Text('Tambah Item Baru'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.all(16),
                                    side: BorderSide(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.5),
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              );
                            }

                            final item = _items[index];
                            return _ReceiptItemCard(
                              key: ValueKey(item),
                              item: item,
                              index: index,
                              categories: categories,
                              onRemove: () => _removeItem(index),
                              onUpdate: (updatedItem) {
                                setState(() {
                                  // Trigger rebuild to update total amount
                                });
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: FilledButton.icon(
            onPressed: _isSaving ? null : _saveTransactions,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save),
            label: Text(
              _isSaving
                  ? 'Menyimpan...'
                  : 'Simpan ${_items.length} Transaksi (${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(_totalAmount)})',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (date == today) return 'Hari Ini';
    if (date == today.subtract(const Duration(days: 1))) return 'Kemarin';
    return DateFormat.yMMMMd('id_ID').format(date);
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mic_off_outlined, // Changed icon
                size: 64,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Suara Tidak Terdeteksi',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Kami tidak dapat mengenali transaksi dari suara Anda. Silakan coba lagi atau masukkan item secara manual.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _addItem,
              icon: const Icon(Icons.add),
              label: const Text('Input Manual'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.mic),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptItemCard extends StatefulWidget {
  final ReceiptItem item;
  final int index;
  final List<Category> categories;
  final VoidCallback onRemove;
  final ValueChanged<ReceiptItem> onUpdate;

  const _ReceiptItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.categories,
    required this.onRemove,
    required this.onUpdate,
  });

  @override
  State<_ReceiptItemCard> createState() => _ReceiptItemCardState();
}

class _ReceiptItemCardState extends State<_ReceiptItemCard> {
  @override
  void initState() {
    super.initState();
    // Auto-match category if not set
    if (widget.item.categoryId == null) {
      _matchCategory();
    }
  }

  void _matchCategory() {
    // Simple string matching logic
    final description = widget.item.description.toLowerCase();
    for (var category in widget.categories) {
      if (description.contains(category.name.toLowerCase())) {
        setState(() {
          widget.item.categoryId = category.id;
        });
        break;
      }
    }

    // Default to 'Lainnya' or similar if available and still null?
    // For now, leave as null to force user selection if no match.
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${widget.index + 1}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: widget.item.description,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi Item',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (val) {
                      widget.item.description = val;
                      widget.onUpdate(widget.item);
                    },
                    onSaved: (val) => widget.item.description = val ?? '',
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: theme.colorScheme.error,
                  onPressed: widget.onRemove,
                  tooltip: 'Hapus',
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: NumberFormat(
                '#,###',
                'id_ID',
              ).format(widget.item.amount).replaceAll(',', '.'),
              decoration: InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              keyboardType: TextInputType.number,
              onChanged: (val) {
                final cleanValue = val.replaceAll('.', '');
                widget.item.amount = double.tryParse(cleanValue) ?? 0;
                widget.onUpdate(widget.item);
              },
              onSaved: (val) {
                final cleanValue = val?.replaceAll('.', '') ?? '0';
                widget.item.amount = double.tryParse(cleanValue) ?? 0;
              },
              validator: (val) {
                if (val == null || val.isEmpty || val == '0') {
                  return 'Jumlah tidak boleh nol';
                }
                final cleanValue = val.replaceAll('.', '');
                if (double.tryParse(cleanValue) == null) {
                  return 'Harus angka';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              key: ValueKey(widget.item.categoryId),
              initialValue: widget.item.categoryId,
              decoration: InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(
                  Icons.category,
                  color: theme.colorScheme.primary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              items: widget.categories.map((category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  widget.item.categoryId = val;
                });
                widget.onUpdate(widget.item);
              },
              validator: (val) => val == null ? 'Pilih kategori' : null,
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tipe Transaksi',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_upward,
                              size: 14,
                              color: widget.item.type == TransactionType.expense
                                  ? Colors.red.shade700
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            const Flexible(
                              child: Text(
                                'Keluar',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        selected: widget.item.type == TransactionType.expense,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              widget.item.type = TransactionType.expense;
                            });
                            widget.onUpdate(widget.item);
                          }
                        },
                        selectedColor: Colors.red.shade100,
                        backgroundColor: theme.colorScheme.surface,
                        labelStyle: TextStyle(
                          color: widget.item.type == TransactionType.expense
                              ? Colors.red.shade700
                              : theme.colorScheme.onSurface,
                          fontWeight:
                              widget.item.type == TransactionType.expense
                              ? FontWeight.w600
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_downward,
                              size: 14,
                              color: widget.item.type == TransactionType.income
                                  ? Colors.green.shade700
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            const Flexible(
                              child: Text(
                                'Masuk',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        selected: widget.item.type == TransactionType.income,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              widget.item.type = TransactionType.income;
                            });
                            widget.onUpdate(widget.item);
                          }
                        },
                        selectedColor: Colors.green.shade100,
                        backgroundColor: theme.colorScheme.surface,
                        labelStyle: TextStyle(
                          color: widget.item.type == TransactionType.income
                              ? Colors.green.shade700
                              : theme.colorScheme.onSurface,
                          fontWeight: widget.item.type == TransactionType.income
                              ? FontWeight.w600
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
