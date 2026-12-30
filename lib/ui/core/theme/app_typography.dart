import 'package:flutter/material.dart';

/// Helper gaya tipografi Duwitku v4.1 dengan `tabularFigures` untuk nominal uang.
class AppTypography {
  const AppTypography._();

  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle heroAmount(BuildContext context, {Color? color}) =>
      (Theme.of(context).textTheme.headlineMedium ??
              const TextStyle(fontSize: 30))
          .copyWith(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            fontFeatures: _tabular,
            color: color,
          );

  static TextStyle sectionTitle(BuildContext context, {Color? color}) =>
      (Theme.of(context).textTheme.titleMedium ?? const TextStyle(fontSize: 16))
          .copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: color,
          );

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
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      (Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
          .copyWith(
            fontWeight: fontWeight,
            fontSize: fontSize,
            letterSpacing: -0.1,
            fontFeatures: _tabular,
            color: color,
          );
}
