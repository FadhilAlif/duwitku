import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Filter pill cepat bergaya Finora: Semua | Pemasukan | Pengeluaran.
class TransactionQuickFilters extends ConsumerWidget {
  const TransactionQuickFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTypes = ref.watch(transactionFilterProvider).selectedTypes;
    final notifier = ref.read(transactionFilterProvider.notifier);

    final isAll = selectedTypes.isEmpty || selectedTypes.length == 2;
    final isIncomeOnly =
        selectedTypes.length == 1 &&
        selectedTypes.first == TransactionType.income;
    final isExpenseOnly =
        selectedTypes.length == 1 &&
        selectedTypes.first == TransactionType.expense;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          _QuickPill(
            label: 'Semua',
            selected: isAll,
            onTap: () => notifier.setTypes(const []),
          ),
          const SizedBox(width: AppSpacing.sm),
          _QuickPill(
            label: 'Pemasukan',
            selected: isIncomeOnly,
            onTap: () => notifier.setTypes(const [TransactionType.income]),
          ),
          const SizedBox(width: AppSpacing.sm),
          _QuickPill(
            label: 'Pengeluaran',
            selected: isExpenseOnly,
            onTap: () => notifier.setTypes(const [TransactionType.expense]),
          ),
        ],
      ),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Material(
      color: selected ? colorScheme.primary : colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        side: BorderSide(
          color: selected ? colorScheme.primary : colors.cardBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? colorScheme.onPrimary : colors.subtleText,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
