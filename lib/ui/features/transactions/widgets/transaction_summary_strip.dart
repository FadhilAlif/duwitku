import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Strip ringkasan jumlah transaksi, pemasukan, dan pengeluaran (tanpa desimal `,00`).
class TransactionSummaryStrip extends StatelessWidget {
  const TransactionSummaryStrip({super.key, required this.transactions});

  final List<t.Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    var income = 0.0;
    var expense = 0.0;
    for (final trx in transactions) {
      if (trx.type == t.TransactionType.income) {
        income += trx.amount;
      } else {
        expense += trx.amount;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: DuwitkuCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: _SummaryMetric(
                label: 'Transaksi',
                valueWidget: Text(
                  '${transactions.length}',
                  style: AppTypography.amount(context, fontSize: 14),
                ),
              ),
            ),
            Container(width: 1, height: 28, color: colors.cardBorder),
            Expanded(
              flex: 2,
              child: _SummaryMetric(
                label: 'Pemasukan',
                valueWidget: CurrencyText(
                  income,
                  compact: income >= 100000000,
                  style: AppTypography.amount(
                    context,
                    color: colors.income,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Container(width: 1, height: 28, color: colors.cardBorder),
            Expanded(
              flex: 2,
              child: _SummaryMetric(
                label: 'Pengeluaran',
                valueWidget: CurrencyText(
                  expense,
                  compact: expense >= 100000000,
                  style: AppTypography.amount(
                    context,
                    color: colors.expense,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.valueWidget});

  final String label;
  final Widget valueWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.caption(
              context,
              color: colors.subtleText,
            ).copyWith(fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          valueWidget,
        ],
      ),
    );
  }
}
