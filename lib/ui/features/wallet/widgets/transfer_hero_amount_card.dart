import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';

/// Kartu input nominal transfer bergaya Olivo dengan badge saldo tersedia & preset cepat.
class TransferHeroAmountCard extends StatelessWidget {
  const TransferHeroAmountCard({
    super.key,
    required this.controller,
    this.availableBalance,
  });

  final TextEditingController controller;
  final double? availableBalance;

  static const _presets = <({String label, int amount})>[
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
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return DuwitkuCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text(
            'Nominal Transfer',
            style: AppTypography.caption(context, color: colors.subtleText),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextFormField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: colorScheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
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
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: colorScheme.primary.withValues(alpha: 0.75),
              ),
              hintText: '0',
              hintStyle: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: colorScheme.primary.withValues(alpha: 0.30),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Nominal tidak boleh kosong';
              }
              final parsed = double.tryParse(
                value.replaceAll(RegExp(r'[^0-9]'), ''),
              );
              if (parsed == null || parsed <= 0) {
                return 'Nominal harus lebih dari 0';
              }
              return null;
            },
          ),
          if (availableBalance != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Text(
                'Tersedia: ${CurrencyText.format(availableBalance!)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _presets.length; i++) ...[
                  ActionChip(
                    label: Text(_presets[i].label),
                    backgroundColor: colors.surfaceMuted,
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
