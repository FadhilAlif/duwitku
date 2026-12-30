import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';

/// Kartu input nominal besar bergaya Olivo dengan toggle tipe & preset nominal cepat.
class TransactionAmountCard extends StatelessWidget {
  const TransactionAmountCard({
    super.key,
    required this.controller,
    required this.transactionType,
    required this.onTypeChanged,
  });

  final TextEditingController controller;
  final t.TransactionType transactionType;
  final ValueChanged<t.TransactionType> onTypeChanged;

  static const _presets = <({String label, int amount})>[
    (label: 'Rp 20rb', amount: 20000),
    (label: 'Rp 50rb', amount: 50000),
    (label: 'Rp 100rb', amount: 100000),
    (label: 'Rp 250rb', amount: 250000),
    (label: 'Rp 500rb', amount: 500000),
  ];

  void _applyPreset(int amount) {
    final formatted = NumberFormat.decimalPattern('id_ID').format(amount);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final isExpense = transactionType == t.TransactionType.expense;
    final accent = isExpense ? colors.expense : colors.income;
    final containerTint = isExpense
        ? colors.expenseContainer.withValues(alpha: 0.45)
        : colors.incomeContainer.withValues(alpha: 0.45);

    return DuwitkuCard(
      color: containerTint,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(color: colors.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TypePillOption(
                    label: 'Pengeluaran',
                    icon: Icons.arrow_upward_rounded,
                    selected: isExpense,
                    activeColor: colors.expense,
                    activeFg: colors.onExpense,
                    onTap: () => onTypeChanged(t.TransactionType.expense),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _TypePillOption(
                    label: 'Pemasukan',
                    icon: Icons.arrow_downward_rounded,
                    selected: !isExpense,
                    activeColor: colors.income,
                    activeFg: colors.onIncome,
                    onTap: () => onTypeChanged(t.TransactionType.income),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            isExpense ? 'Nominal Pengeluaran' : 'Nominal Pemasukan',
            style: AppTypography.caption(context, color: colors.subtleText),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextFormField(
            controller: controller,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              CurrencyInputFormatter(
                thousandSeparator: ThousandSeparator.Period,
                mantissaLength: 0,
              ),
            ],
            decoration: InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xs,
              ),
              prefixText: 'Rp ',
              prefixStyle: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: accent.withValues(alpha: 0.75),
              ),
              hintText: '0',
              hintStyle: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: accent.withValues(alpha: 0.35),
              ),
            ),
            validator: (value) {
              final parsed = double.tryParse((value ?? '').replaceAll('.', ''));
              if (parsed == null || parsed <= 0) {
                return 'Jumlah tidak boleh nol';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _presets.length; i++) ...[
                  ActionChip(
                    label: Text(_presets[i].label),
                    backgroundColor: colors.surfaceElevated,
                    side: BorderSide(color: colors.cardBorder),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _applyPreset(_presets[i].amount),
                  ),
                  if (i < _presets.length - 1)
                    const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypePillOption extends StatelessWidget {
  const _TypePillOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.activeFg,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final Color activeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final fg = selected ? activeFg : colors.subtleText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor : colors.surfaceElevated.withAlpha(0),
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
