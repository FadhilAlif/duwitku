import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Kartu penghitung hari tanpa pengeluaran pada bulan terpilih.
class ExpenseFreeDaysCard extends StatelessWidget {
  const ExpenseFreeDaysCard({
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
    final daysElapsed = isCurrentMonth ? now.day : totalDays;

    final expenseDays = transactions
        .where((trx) => trx.type == TransactionType.expense)
        .map((trx) => DateFormat('yyyy-MM-dd').format(trx.transactionDate))
        .toSet()
        .length;

    final freeDays = (daysElapsed - expenseDays).clamp(0, daysElapsed);
    final percentage = daysElapsed > 0 ? freeDays / daysElapsed : 0.0;

    final message = switch (percentage) {
      >= 0.7 => 'Luar biasa! Keuanganmu sangat terkontrol.',
      >= 0.4 => 'Cukup baik! Terus pertahankan.',
      > 0 => 'Coba kurangi pengeluaran harianmu.',
      _ => 'Setiap hari ada pengeluaran di bulan ini.',
    };

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_available, color: colorScheme.primary, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Hari Tanpa Pengeluaran',
                style: AppTypography.sectionTitle(context),
              ),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$freeDays',
                    style: AppTypography.heroAmount(
                      context,
                      color: colorScheme.onPrimaryContainer,
                    ).copyWith(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$freeDays dari $daysElapsed hari',
                      style: AppTypography.cardTitle(context),
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.xs),
                      child: LinearProgressIndicator(
                        value: percentage,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.primary,
                        ),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    Text(
                      message,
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
        ],
      ),
    );
  }
}
