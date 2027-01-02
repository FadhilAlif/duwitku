import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/csv_transaction_importer.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Kartu ringkasan hasil parsing CSV beserta pratinjau error bila ada.
class CsvImportSummaryCard extends StatelessWidget {
  const CsvImportSummaryCard({super.key, required this.result});

  final CsvParseResult result;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricChip(
                  label: 'Valid',
                  value: '${result.validItems.length} baris',
                  color: colors.income,
                  bg: colors.incomeContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _MetricChip(
                  label: 'Dilewati',
                  value: '${result.errors.length} baris',
                  color: result.errors.isEmpty
                      ? colors.subtleText
                      : colorScheme.error,
                  bg: result.errors.isEmpty
                      ? colors.surfaceMuted
                      : colorScheme.errorContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Pemasukan',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                    CurrencyText(
                      result.totalIncome,
                      style: AppTypography.amount(
                        context,
                        color: colors.income,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Pengeluaran',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                    CurrencyText(
                      result.totalExpense,
                      style: AppTypography.amount(
                        context,
                        color: colors.expense,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (result.errors.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Baris dilewati (maks 5 ditampilkan):',
                    style: AppTypography.caption(
                      context,
                      color: colorScheme.onErrorContainer,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final err in result.errors.take(5))
                    Text(
                      '• Baris ${err.rowNumber}: ${err.reason}',
                      style: AppTypography.caption(
                        context,
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  final String label;
  final String value;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption(context, color: color)),
          Text(
            value,
            style: AppTypography.cardTitle(
              context,
              color: color,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Satu baris pratinjau transaksi hasil parsing CSV.
class CsvImportPreviewTile extends StatelessWidget {
  const CsvImportPreviewTile({super.key, required this.item});

  final CsvParsedTransaction item;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final isIncome = item.type == TransactionType.income;
    final accent = isIncome ? colors.income : colors.expense;
    final container = isIncome
        ? colors.incomeContainer
        : colors.expenseContainer;
    final dateText = DateFormat('d MMM yyyy', 'id_ID').format(item.date);

    return DuwitkuCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              isIncome
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: accent,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle(context),
                ),
                const SizedBox(height: 2),
                Text(
                  '$dateText • ${item.categoryName} • ${item.walletName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          CurrencyText(
            item.amount,
            style: AppTypography.amount(context, color: accent, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
