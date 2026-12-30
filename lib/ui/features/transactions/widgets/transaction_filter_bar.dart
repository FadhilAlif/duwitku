import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/transactions/transaction_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Search bar transaksi & tombol filter lanjutan dengan indikator filter aktif.
class TransactionFilterBar extends ConsumerStatefulWidget {
  const TransactionFilterBar({
    super.key,
    required this.query,
    required this.onQueryChanged,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  ConsumerState<TransactionFilterBar> createState() =>
      _TransactionFilterBarState();
}

class _TransactionFilterBarState extends ConsumerState<TransactionFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant TransactionFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _searchController.text) {
      _searchController.text = widget.query;
      _searchController.selection = TextSelection.collapsed(
        offset: widget.query.length,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(transactionFilterProvider);
    final hasExtraFilter =
        filterState.selectedCategoryIds.isNotEmpty ||
        filterState.amountRange != null;
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: widget.onQueryChanged,
              decoration: InputDecoration(
                hintText: 'Cari transaksi...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colors.subtleText,
                ),
                suffixIcon: widget.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () => widget.onQueryChanged(''),
                      ),
                fillColor: colors.surfaceElevated,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  borderSide: BorderSide(color: colors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  borderSide: BorderSide(color: colors.cardBorder),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton.filledTonal(
                tooltip: 'Filter lanjutan',
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const TransactionFilterSheet(),
                  );
                },
                style: IconButton.styleFrom(
                  backgroundColor: hasExtraFilter
                      ? colorScheme.primaryContainer
                      : colors.surfaceElevated,
                  foregroundColor: hasExtraFilter
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                  side: BorderSide(
                    color: hasExtraFilter
                        ? colorScheme.primary
                        : colors.cardBorder,
                  ),
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.tune_rounded),
              ),
              if (hasExtraFilter)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.surfaceElevated,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
