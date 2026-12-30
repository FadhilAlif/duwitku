import 'package:duwitku/core/providers/transaction_invalidation.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

/// Item transaksi dengan swipe ubah/hapus (rollback aman), berbasis token Design System v4.1.
class TransactionListItem extends ConsumerStatefulWidget {
  const TransactionListItem({
    super.key,
    required this.transaction,
    this.category,
    this.wallet,
  });

  final t.Transaction transaction;
  final Category? category;
  final Wallet? wallet;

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
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Slidable(
          key: ValueKey(transaction.id),
          startActionPane: ActionPane(
            motion: const DrawerMotion(),
            children: [
              SlidableAction(
                onPressed: (_) {
                  context.push('/transaction_form', extra: transaction);
                },
                backgroundColor: colors.warning,
                foregroundColor: colors.onHero,
                icon: Icons.edit_rounded,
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
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
                icon: Icons.delete_rounded,
                label: 'Hapus',
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: colors.cardBorder),
            ),
            child: TransactionTile(
              transaction: transaction,
              category: widget.category,
              wallet: widget.wallet,
              showTime: true,
              onTap: () =>
                  context.push('/transaction_form', extra: transaction),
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
    final name = transaction.description ?? category?.name ?? 'transaksi ini';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi'),
        content: Text(
          'Hapus "$name" sebesar ${CurrencyText.format(transaction.amount)}? '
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
    final errorBg = Theme.of(context).colorScheme.error;
    final errorFg = Theme.of(context).colorScheme.onError;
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
            style: TextStyle(color: errorFg),
          ),
          backgroundColor: errorBg,
        ),
      );
      return false;
    }
  }
}
