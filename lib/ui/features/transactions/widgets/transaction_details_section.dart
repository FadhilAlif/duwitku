import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Bagian pemilih dompet (dengan saldo berjalan) serta kartu tanggal, waktu, dan deskripsi.
class TransactionDetailsSection extends StatelessWidget {
  const TransactionDetailsSection({
    super.key,
    required this.wallets,
    required this.selectedWalletId,
    required this.onWalletChanged,
    required this.selectedDate,
    required this.selectedTime,
    required this.descriptionController,
    required this.onDateChanged,
    required this.onTimeChanged,
  });

  final List<Wallet> wallets;
  final String? selectedWalletId;
  final ValueChanged<String> onWalletChanged;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final TextEditingController descriptionController;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    if (day == today) return 'Hari Ini';
    if (day == DateTime(today.year, today.month, today.day - 1)) {
      return 'Kemarin';
    }
    return DateFormat.yMMMMd('id_ID').format(date);
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) onDateChanged(picked);
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedTime) onTimeChanged(picked);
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final validValue = wallets.any((w) => w.id == selectedWalletId)
        ? selectedWalletId
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (wallets.isNotEmpty) ...[
          Text('Dompet', style: AppTypography.sectionTitle(context)),
          const SizedBox(height: AppSpacing.sm),
          DuwitkuCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: validValue,
                isExpanded: true,
                hint: const Text('Pilih Dompet'),
                dropdownColor: colors.surfaceElevated,
                items: wallets.map((wallet) {
                  return DropdownMenuItem<String>(
                    value: wallet.id,
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSm,
                            ),
                          ),
                          child: Icon(
                            _walletIcon(wallet.type),
                            size: 16,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            wallet.name,
                            style: AppTypography.cardTitle(context),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        CurrencyText(
                          wallet.initialBalance,
                          style: AppTypography.caption(
                            context,
                            color: colors.subtleText,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (walletId) {
                  if (walletId != null) onWalletChanged(walletId);
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text('Detail', style: AppTypography.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        DuwitkuCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.calendar_today_rounded,
                  color: colorScheme.primary,
                  size: 20,
                ),
                title: const Text('Tanggal'),
                trailing: ActionChip(
                  avatar: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                  ),
                  label: Text(_formatDate(selectedDate)),
                  backgroundColor: colors.surfaceMuted,
                  side: BorderSide(color: colors.cardBorder),
                  onPressed: () => _selectDate(context),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: Icon(
                  Icons.access_time_rounded,
                  color: colorScheme.primary,
                  size: 20,
                ),
                title: const Text('Waktu'),
                trailing: ActionChip(
                  avatar: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                  ),
                  label: Text(
                    '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                  ),
                  backgroundColor: colors.surfaceMuted,
                  side: BorderSide(color: colors.cardBorder),
                  onPressed: () => _selectTime(context),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                child: TextFormField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi (Opsional)',
                    prefixIcon: Icon(
                      Icons.edit_note_rounded,
                      color: colors.subtleText,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
