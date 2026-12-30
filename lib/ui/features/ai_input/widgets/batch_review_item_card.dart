import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';

/// Kartu editor satu item hasil scan struk / input suara / chat AI.
class BatchReviewItemCard extends StatefulWidget {
  const BatchReviewItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.categories,
    required this.onRemove,
    required this.onUpdate,
  });

  final ReceiptItem item;
  final int index;
  final List<Category> categories;
  final VoidCallback onRemove;
  final ValueChanged<ReceiptItem> onUpdate;

  @override
  State<BatchReviewItemCard> createState() => _BatchReviewItemCardState();
}

class _BatchReviewItemCardState extends State<BatchReviewItemCard> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.item.description,
    );
    _amountController = TextEditingController(
      text: widget.item.amount > 0
          ? NumberFormat.decimalPattern(
              'id_ID',
            ).format(widget.item.amount.round())
          : '',
    );
    if (widget.item.categoryId == null) {
      final matched = _findMatchingCategoryId(
        widget.item.description,
        widget.item.type,
      );
      if (matched != null) {
        widget.item.categoryId = matched;
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  int? _findMatchingCategoryId(String description, TransactionType type) {
    final lower = description.toLowerCase();
    for (final category in widget.categories) {
      if (category.type.name == type.name &&
          lower.isNotEmpty &&
          lower.contains(category.name.toLowerCase())) {
        return category.id;
      }
    }
    return null;
  }

  void _emitUpdate({
    String? description,
    double? amount,
    TransactionType? type,
    int? categoryId,
    bool clearCategory = false,
  }) {
    final updated = ReceiptItem(
      description: description ?? widget.item.description,
      amount: amount ?? widget.item.amount,
      type: type ?? widget.item.type,
      categoryId: clearCategory ? null : (categoryId ?? widget.item.categoryId),
      walletId: widget.item.walletId,
    );
    widget.onUpdate(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final isExpense = widget.item.type == TransactionType.expense;
    final filteredCategories = widget.categories
        .where((c) => c.type.name == widget.item.type.name)
        .toList();
    final validCategoryId =
        filteredCategories.any((c) => c.id == widget.item.categoryId)
        ? widget.item.categoryId
        : null;

    return DuwitkuCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs + 2,
      ),
      elevation: 0,
      color: colors.surfaceElevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${widget.index + 1}',
                  style: AppTypography.cardTitle(
                    context,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SegmentedButton<TransactionType>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    selectedBackgroundColor: isExpense
                        ? colors.expenseContainer
                        : colors.incomeContainer,
                    selectedForegroundColor: isExpense
                        ? colors.expense
                        : colors.income,
                  ),
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Keluar'),
                    ),
                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Masuk'),
                    ),
                  ],
                  selected: {widget.item.type},
                  onSelectionChanged: (selection) =>
                      _emitUpdate(type: selection.first, clearCategory: true),
                ),
              ),
              IconButton(
                tooltip: 'Hapus item',
                icon: Icon(Icons.delete_outline, color: colorScheme.error),
                onPressed: widget.onRemove,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => _emitUpdate(description: value),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Deskripsi wajib diisi'
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Nominal',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    final parsed =
                        double.tryParse(value.replaceAll('.', '')) ?? 0.0;
                    _emitUpdate(amount: parsed);
                  },
                  validator: (value) {
                    final parsed = double.tryParse(
                      (value ?? '').replaceAll('.', ''),
                    );
                    if (parsed == null || parsed <= 0) {
                      return 'Harus > 0';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('${widget.item.type.name}-$validCategoryId'),
                  initialValue: validCategoryId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: filteredCategories
                      .map(
                        (cat) => DropdownMenuItem<int>(
                          value: cat.id,
                          child: Text(
                            cat.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    if (id != null) {
                      _emitUpdate(categoryId: id);
                    }
                  },
                  validator: (value) => value == null ? 'Wajib pilih' : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
