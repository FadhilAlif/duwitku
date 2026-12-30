import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/core/providers/transaction_invalidation.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Item transaksi dengan swipe ubah/hapus, dipakai di layar Transaksi & detail dompet.
class TransactionListItem extends ConsumerStatefulWidget {
  final t.Transaction transaction;
  final Category? category;
  final Wallet? wallet;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.category,
    this.wallet,
  });

  @override
  ConsumerState<TransactionListItem> createState() =>
      _TransactionListItemState();
}

class _TransactionListItemState extends ConsumerState<TransactionListItem> {
  bool _isDeleting = false;
  late ProviderContainer _container;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final category = widget.category;
    final wallet = widget.wallet;
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final isIncome = transaction.type == t.TransactionType.income;

    return Slidable(
      key: ValueKey(transaction.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              context.push('/transaction_form', extra: transaction);
            },
            backgroundColor: Colors.yellow.shade700,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Ubah',
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        dismissible: DismissiblePane(
          closeOnCancel: true,
          confirmDismiss: () async {
            final confirmed = await _confirmDelete(context);
            if (!confirmed || !mounted) return false;
            return _delete();
          },
          onDismissed: () => invalidateTransactionStreams(_container),
        ),
        children: [
          SlidableAction(
            onPressed: (_) async {
              if (await _confirmDelete(context) && mounted) {
                if (await _delete()) {
                  invalidateTransactionStreams(_container);
                }
              }
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Hapus',
          ),
        ],
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: isIncome
                ? Colors.green.withAlpha(50)
                : Colors.red.withAlpha(50),
            child: Icon(
              IconHelper.getIcon(category?.iconName),
              color: isIncome ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
          title: Text(
            transaction.description ?? category?.name ?? 'T/A',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(category?.name ?? 'Tanpa Kategori'),
              if (wallet != null)
                Row(
                  children: [
                    Icon(
                      _getWalletIcon(wallet.type),
                      size: 12,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      wallet.name,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
            ],
          ),
          trailing: Text(
            '${isIncome ? '+' : '-'} ${currencyFormatter.format(transaction.amount)}',
            style: TextStyle(
              color: isIncome ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  /// BR-12: dialog konfirmasi menyebut item spesifik yang akan dihapus.
  Future<bool> _confirmDelete(BuildContext context) async {
    final transaction = widget.transaction;
    final category = widget.category;
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final name = transaction.description ?? category?.name ?? 'transaksi ini';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi'),
        content: Text(
          'Hapus "$name" sebesar ${formatter.format(transaction.amount)}? '
          'Saldo dompet akan dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return confirm ?? false;
  }

  /// Menghapus transaksi via RPC atomik. Mengembalikan `false` saat gagal agar
  /// `DismissiblePane` membatalkan collapse dan menutup kembali item.
  Future<bool> _delete() async {
    if (_isDeleting) return false; // BR-11: anti double-submit
    _isDeleting = true;

    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(transactionRepositoryProvider);

    try {
      await repository.deleteTransaction(widget.transaction.id);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Transaksi berhasil dihapus'),
          duration: Duration(seconds: 2),
        ),
      );
      return true;
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus transaksi: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  IconData _getWalletIcon(WalletType type) {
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
