import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Teks nominal Rupiah (`id_ID`) dengan dukungan masking, tanda `+`/`-`,
/// format ringkas, dan angka tabular.
class CurrencyText extends StatelessWidget {
  const CurrencyText(
    this.amount, {
    super.key,
    this.isVisible = true,
    this.maskedText = 'Rp ********',
    this.showSign = false,
    this.isIncome,
    this.compact = false,
    this.style,
    this.overflow,
    this.maxLines,
    this.textAlign,
  });

  final double amount;
  final bool isVisible;
  final String maskedText;
  final bool showSign;
  final bool? isIncome;
  final bool compact;
  final TextStyle? style;
  final TextOverflow? overflow;
  final int? maxLines;
  final TextAlign? textAlign;

  static final NumberFormat _fullFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _compactFormatter = NumberFormat.compactCurrency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(double amount, {bool compact = false}) => compact
      ? _compactFormatter.format(amount)
      : _fullFormatter.format(amount);

  /// Format ringkas ala Indonesia (`Rp 57rb`, `Rp 6,5jt`, `Rp 5,66jt`, `Rp 1,2M`).
  static String formatShort(
    double amount, {
    bool includeSymbol = true,
    int maxDecimals = 1,
  }) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    final prefix = includeSymbol ? 'Rp ' : '';

    String formatScaled(double value, String suffix) {
      if (value >= 100 || maxDecimals <= 0) {
        return '${value.round()}$suffix';
      }
      final fixed = value.toStringAsFixed(maxDecimals);
      final cleaned = fixed
          .replaceFirst(RegExp(r'\.?0+$'), '')
          .replaceAll('.', ',');
      return '$cleaned$suffix';
    }

    final body = switch (abs) {
      < 1000 => abs.round().toString(),
      < 999500 => formatScaled(abs / 1000, 'rb'),
      < 999500000 => formatScaled(abs / 1000000, 'jt'),
      _ => formatScaled(abs / 1000000000, 'M'),
    };
    return '$sign$prefix$body';
  }

  @override
  Widget build(BuildContext context) {
    final String text;
    if (!isVisible) {
      text = maskedText;
    } else {
      final formatted = format(amount.abs(), compact: compact);
      if (showSign && isIncome != null) {
        text = '${isIncome! ? '+' : '-'} $formatted';
      } else if (showSign && amount != 0) {
        text = '${amount > 0 ? '+' : '-'} $formatted';
      } else if (amount < 0) {
        text = '-$formatted';
      } else {
        text = formatted;
      }
    }

    return Text(
      text,
      style: style ?? AppTypography.amount(context),
      overflow: overflow,
      maxLines: maxLines,
      textAlign: textAlign,
    );
  }
}
