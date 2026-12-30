import 'package:flutter/material.dart';

/// Helper gaya tipografi Duwitku v4 dengan `tabularFigures` untuk nominal uang.
class AppTypography {
  const AppTypography._();

  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle heroAmount(BuildContext context, {Color? color}) =>
      (Theme.of(context).textTheme.headlineMedium ??
              const TextStyle(fontSize: 28))
          .copyWith(
            fontWeight: FontWeight.bold,
            fontFeatures: _tabular,
            color: color,
          );

  static TextStyle sectionTitle(BuildContext context, {Color? color}) =>
      (Theme.of(context).textTheme.titleMedium ?? const TextStyle(fontSize: 16))
          .copyWith(fontWeight: FontWeight.bold, color: color);

  static TextStyle cardTitle(BuildContext context, {Color? color}) =>
      (Theme.of(context).textTheme.titleSmall ?? const TextStyle(fontSize: 14))
          .copyWith(fontWeight: FontWeight.w600, color: color);

  static TextStyle caption(BuildContext context, {Color? color}) =>
      (Theme.of(context).textTheme.bodySmall ?? const TextStyle(fontSize: 12))
          .copyWith(color: color);

  static TextStyle amount(
    BuildContext context, {
    Color? color,
    double? fontSize,
    FontWeight fontWeight = FontWeight.bold,
  }) =>
      (Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
          .copyWith(
            fontWeight: fontWeight,
            fontSize: fontSize,
            fontFeatures: _tabular,
            color: color,
          );
}
