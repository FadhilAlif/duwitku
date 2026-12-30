import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/analytics/providers/analytics_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Kartu perbandingan pemasukan & pengeluaran terhadap bulan sebelumnya.
class MonthComparisonCard extends ConsumerWidget {
  const MonthComparisonCard({
    super.key,
    required this.currentTransactions,
    required this.selectedMonth,
  });

  final List<Transaction> currentTransactions;
  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prevStart = DateTime(selectedMonth.year, selectedMonth.month - 1, 1);
    final prevEnd = DateTime(
      selectedMonth.year,
      selectedMonth.month,
      0,
      23,
      59,
      59,
    );
    final prevMonthAsync = ref.watch(
      analyticsTransactionsProvider(
        DateTimeRange(start: prevStart, end: prevEnd),
      ),
    );

    final currTotals = AnalyticsCalculator.calculateTotals(currentTransactions);
    final prevMonthName = DateFormat.MMMM('id_ID').format(prevStart);

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.compare_arrows,
                color: Theme.of(context).colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Perbandingan Bulan Lalu',
                  style: AppTypography.sectionTitle(context),
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          prevMonthAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (error, _) => Text(
              'Gagal memuat data bulan lalu.',
              style: AppTypography.caption(
                context,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            data: (prevTransactions) {
              final prevTotals = AnalyticsCalculator.calculateTotals(
                prevTransactions,
              );
              final incomeChange = _percentChange(
                currTotals.totalIncome,
                prevTotals.totalIncome,
              );
              final expenseChange = _percentChange(
                currTotals.totalExpense,
                prevTotals.totalExpense,
              );

              return Column(
                children: [
                  _ComparisonRow(
                    label: 'Pemasukan',
                    currentAmount: currTotals.totalIncome,
                    previousAmount: prevTotals.totalIncome,
                    previousLabel: prevMonthName,
                    changePercent: incomeChange,
                    isPositiveGood: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ComparisonRow(
                    label: 'Pengeluaran',
                    currentAmount: currTotals.totalExpense,
                    previousAmount: prevTotals.totalExpense,
                    previousLabel: prevMonthName,
                    changePercent: expenseChange,
                    isPositiveGood: false,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  double _percentChange(double current, double previous) {
    if (previous > 0) return ((current - previous) / previous) * 100;
    return current > 0 ? 100.0 : 0.0;
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.currentAmount,
    required this.previousAmount,
    required this.previousLabel,
    required this.changePercent,
    required this.isPositiveGood,
  });

  final String label;
  final double currentAmount;
  final double previousAmount;
  final String previousLabel;
  final double changePercent;
  final bool isPositiveGood;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final isUp = changePercent >= 0;
    final isGood = isPositiveGood ? isUp : !isUp;
    final badgeColor = changePercent == 0
        ? colors.subtleText
        : (isGood ? colors.income : colors.expense);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.cardTitle(context)),
              const SizedBox(height: AppSpacing.xs),
              CurrencyText(
                currentAmount,
                style: AppTypography.amount(context, fontSize: 15),
              ),
              Text(
                '$previousLabel: ${CurrencyText.format(previousAmount)}',
                style: AppTypography.caption(context, color: colors.subtleText),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isUp ? Icons.arrow_upward : Icons.arrow_downward,
                size: 14,
                color: badgeColor,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${changePercent.abs().toStringAsFixed(1)}%',
                style: AppTypography.caption(
                  context,
                  color: badgeColor,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
