import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Kartu standar Duwitku v4 mengikuti radius dan padding Design System.
class DuwitkuCard extends StatelessWidget {
  const DuwitkuCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.margin,
    this.onTap,
    this.color,
    this.elevation = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppSpacing.radiusLg);
    final content = Padding(padding: padding, child: child);

    return Card(
      margin: margin ?? EdgeInsets.zero,
      elevation: elevation,
      color: color,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: onTap != null ? Clip.antiAlias : Clip.none,
      child: onTap != null ? InkWell(onTap: onTap, child: content) : content,
    );
  }
}
