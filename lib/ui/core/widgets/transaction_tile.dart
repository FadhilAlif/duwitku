import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Baris transaksi reusable gaya Finora × Olivo berbasis token Design System v4.1.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.category,
    this.wallet,
    this.onTap,
    this.showTime = false,
  });

  final t.Transaction transaction;
  final Category? category;
  final Wallet? wallet;
  final VoidCallback? onTap;
  final bool showTime;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final isIncome = transaction.type == t.TransactionType.income;
    final amountColor = isIncome ? colors.income : colors.expense;
    final badgeAccent = category != null
        ? colors.categoryColor(category!.id)
        : amountColor;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: badgeAccent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(
                IconHelper.getIcon(category?.iconName),
                color: badgeAccent,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    transaction.description ?? category?.name ?? 'T/A',
                    style: AppTypography.cardTitle(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          category?.name ?? 'Tanpa Kategori',
                          style: AppTypography.caption(
                            context,
                            color: colors.subtleText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (wallet != null) ...[
                        Text(
                          ' • ',
                          style: AppTypography.caption(
                            context,
                            color: colors.subtleText,
                          ),
                        ),
                        Icon(
                          _walletIcon(wallet!.type),
                          size: 12,
                          color: colors.subtleText,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            wallet!.name,
                            style: AppTypography.caption(
                              context,
                              color: colors.subtleText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                CurrencyText(
                  transaction.amount,
                  showSign: true,
                  isIncome: isIncome,
                  style: AppTypography.amount(context, color: amountColor),
                ),
                if (showTime) ...[
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('HH:mm').format(transaction.transactionDate),
                    style: AppTypography.caption(
                      context,
                      color: colors.subtleText,
                    ).copyWith(fontSize: 11),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _walletIcon(WalletType type) {
    switch (type) {
      case WalletType.bank:
        return Icons.account_balance_rounded;
      case WalletType.cash:
        return Icons.payments_rounded;
      case WalletType.eWallet:
        return Icons.account_balance_wallet_rounded;
      case WalletType.investment:
        return Icons.trending_up_rounded;
      case WalletType.other:
        return Icons.category_rounded;
    }
  }
}
