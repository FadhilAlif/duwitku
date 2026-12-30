import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter/material.dart';

/// Baris transaksi reusable berbasis token warna Design System v4.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.category,
    this.wallet,
    this.onTap,
  });

  final t.Transaction transaction;
  final Category? category;
  final Wallet? wallet;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final isIncome = transaction.type == t.TransactionType.income;
    final accent = isIncome ? colors.income : colors.expense;
    final container = isIncome
        ? colors.incomeContainer
        : colors.expenseContainer;

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: container,
        child: Icon(
          IconHelper.getIcon(category?.iconName),
          color: accent,
          size: 20,
        ),
      ),
      title: Text(
        transaction.description ?? category?.name ?? 'T/A',
        style: AppTypography.cardTitle(context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(category?.name ?? 'Tanpa Kategori'),
          if (wallet != null)
            Row(
              children: [
                Icon(
                  _walletIcon(wallet!.type),
                  size: 12,
                  color: colors.subtleText,
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    wallet!.name,
                    style: AppTypography.caption(
                      context,
                      color: colors.subtleText,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
        ],
      ),
      trailing: CurrencyText(
        transaction.amount,
        showSign: true,
        isIncome: isIncome,
        style: AppTypography.amount(context, color: accent),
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
