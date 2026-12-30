import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Kartu rata-rata pemasukan & pengeluaran per hari aktif pada bulan terpilih.
class DailyAverageCard extends StatelessWidget {
  const DailyAverageCard({
    super.key,
    required this.transactions,
    required this.selectedMonth,
  });

  final List<Transaction> transactions;
  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;
    final totalDays = DateTime(
      selectedMonth.year,
      selectedMonth.month + 1,
      0,
    ).day;
    final activeDays = isCurrentMonth ? now.day : totalDays;

    final totals = AnalyticsCalculator.calculateTotals(transactions);
    final avgIncome = activeDays > 0 ? totals.totalIncome / activeDays : 0.0;
    final avgExpense = activeDays > 0 ? totals.totalExpense / activeDays : 0.0;

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, color: colorScheme.primary, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Rata-rata Harian',
                style: AppTypography.sectionTitle(context),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Text(
                  '$activeDays hari aktif',
                  style: AppTypography.caption(
                    context,
                    color: colorScheme.onPrimaryContainer,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: _DailyAvgItem(
                  label: 'Pemasukan/hari',
                  amount: avgIncome,
                  color: colors.income,
                  icon: Icons.arrow_downward,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _DailyAvgItem(
                  label: 'Pengeluaran/hari',
                  amount: avgExpense,
                  color: colors.expense,
                  icon: Icons.arrow_upward,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyAvgItem extends StatelessWidget {
  const _DailyAvgItem({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.caption(context, color: color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          CurrencyText(
            amount,
            style: AppTypography.amount(context, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
