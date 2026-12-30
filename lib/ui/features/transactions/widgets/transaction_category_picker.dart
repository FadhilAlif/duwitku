import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pemilih kategori berbentuk `ChoiceChip` modern terfilter sesuai tipe transaksi.
class TransactionCategoryPicker extends ConsumerWidget {
  const TransactionCategoryPicker({
    super.key,
    required this.transactionType,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.showAll,
    required this.onShowAll,
  });

  final t.TransactionType transactionType;
  final Category? selectedCategory;
  final ValueChanged<Category> onCategorySelected;
  final bool showAll;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final colors = context.duwitkuColors;
    final accent = transactionType == t.TransactionType.expense
        ? colors.expense
        : colors.income;
    final selectedBg = transactionType == t.TransactionType.expense
        ? colors.expenseContainer
        : colors.incomeContainer;

    return categoriesAsync.when(
      data: (categories) {
        final filtered = categories
            .where((c) => c.type.name == transactionType.name)
            .toList();

        final itemsToShow = showAll ? filtered : filtered.take(6).toList();
        if (!showAll &&
            selectedCategory != null &&
            filtered.any((c) => c.id == selectedCategory!.id) &&
            !itemsToShow.any((c) => c.id == selectedCategory!.id)) {
          itemsToShow.add(selectedCategory!);
        }

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ...itemsToShow.map((category) {
              final isSelected = selectedCategory?.id == category.id;
              return ChoiceChip(
                label: Text(category.name),
                avatar: Icon(
                  IconHelper.getIcon(category.iconName),
                  size: 18,
                  color: isSelected ? accent : colors.subtleText,
                ),
                selected: isSelected,
                selectedColor: selectedBg,
                backgroundColor: colors.surfaceElevated,
                side: BorderSide(
                  color: isSelected ? accent : colors.cardBorder,
                ),
                showCheckmark: false,
                onSelected: (_) => onCategorySelected(category),
              );
            }),
            if (filtered.length > 6 && !showAll)
              ActionChip(
                label: const Text('Lihat Semua'),
                backgroundColor: colors.surfaceMuted,
                side: BorderSide(color: colors.cardBorder),
                onPressed: onShowAll,
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Text('Gagal memuat kategori'),
    );
  }
}
