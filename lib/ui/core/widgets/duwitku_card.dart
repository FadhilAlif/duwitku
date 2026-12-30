import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';

/// Kartu standar Duwitku v4.1: permukaan flat elevated dengan border halus.
class DuwitkuCard extends StatelessWidget {
  const DuwitkuCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.margin,
    this.onTap,
    this.color,
    this.elevation = 0,
    this.borderRadius,
    this.showBorder = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final double elevation;
  final BorderRadius? borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final resolvedRadius =
        borderRadius ?? BorderRadius.circular(AppSpacing.radiusXl);
    final content = Padding(padding: padding, child: child);

    return Card(
      margin: margin ?? EdgeInsets.zero,
      elevation: elevation,
      color: color ?? colors.surfaceElevated,
      surfaceTintColor: Theme.of(context).colorScheme.surface.withAlpha(0),
      shape: RoundedRectangleBorder(
        borderRadius: resolvedRadius,
        side: showBorder
            ? BorderSide(color: colors.cardBorder)
            : BorderSide.none,
      ),
      clipBehavior: onTap != null ? Clip.antiAlias : Clip.none,
      child: onTap != null ? InkWell(onTap: onTap, child: content) : content,
    );
  }
}
