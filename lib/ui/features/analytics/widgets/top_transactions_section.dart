import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Bagian Top 3 transaksi pengeluaran & pemasukan terbesar bulan terpilih.
class TopTransactionsSection extends StatelessWidget {
  const TopTransactionsSection({
    super.key,
    required this.transactions,
    required this.categories,
  });

  final List<Transaction> transactions;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final categoryMap = {for (final c in categories) c.id: c};
    final topExpenses = AnalyticsCalculator.topTransactions(
      transactions,
      type: TransactionType.expense,
    );
    final topIncomes = AnalyticsCalculator.topTransactions(
      transactions,
      type: TransactionType.income,
    );

    return Column(
      children: [
        _TopListCard(
          title: 'Top Pengeluaran',
          items: topExpenses,
          categoryMap: categoryMap,
          accentColor: colors.expense,
          containerColor: colors.expenseContainer,
        ),
        const SizedBox(height: AppSpacing.md),
        _TopListCard(
          title: 'Top Pemasukan',
          items: topIncomes,
          categoryMap: categoryMap,
          accentColor: colors.income,
          containerColor: colors.incomeContainer,
        ),
      ],
    );
  }
}

class _TopListCard extends StatelessWidget {
  const _TopListCard({
    required this.title,
    required this.items,
    required this.categoryMap,
    required this.accentColor,
    required this.containerColor,
  });

  final String title;
  final List<Transaction> items;
  final Map<int, Category> categoryMap;
  final Color accentColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;

    return DuwitkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.cardTitle(context)),
          const SizedBox(height: AppSpacing.sm),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(
                'Belum ada data.',
                style: AppTypography.caption(context, color: colors.subtleText),
              ),
            )
          else
            ...items.map((trx) {
              final category = categoryMap[trx.categoryId];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: containerColor,
                  child: Icon(
                    IconHelper.getIcon(category?.iconName),
                    color: accentColor,
                    size: 18,
                  ),
                ),
                title: Text(
                  trx.description ?? category?.name ?? 'Transaksi',
                  style: AppTypography.cardTitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  DateFormat('d MMM yyyy', 'id_ID').format(trx.transactionDate),
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
                trailing: CurrencyText(
                  trx.amount,
                  style: AppTypography.amount(context, color: accentColor),
                ),
              );
            }),
        ],
      ),
    );
  }
}
