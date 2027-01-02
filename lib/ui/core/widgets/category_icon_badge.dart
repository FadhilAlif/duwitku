import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';

/// Badge ikon kategori berdimensi: squircle/lingkaran gradasi lembut + emoji penuh warna.
///
/// Seluruh warna diresolusi dari token [DuwitkuColors] agar selaras di Light & Dark Mode
/// tanpa hardcoded hex color.
class CategoryIconBadge extends StatelessWidget {
  const CategoryIconBadge({
    super.key,
    this.iconName,
    this.categoryName,
    this.size = 44,
    this.borderRadius,
    this.showShadow = true,
    this.isCircular = false,
  });

  /// Varian ringkas untuk avatar `ChoiceChip` / `FilterChip`.
  const CategoryIconBadge.chipAvatar({
    super.key,
    this.iconName,
    this.categoryName,
  }) : size = 22,
       borderRadius = null,
       showShadow = false,
       isCircular = true;

  final String? iconName;
  final String? categoryName;
  final double size;
  final double? borderRadius;
  final bool showShadow;
  final bool isCircular;

  static Color accentForTone(BuildContext context, CategoryColorTone tone) {
    final colors = context.duwitkuColors;
    return switch (tone) {
      CategoryColorTone.emerald => colors.income,
      CategoryColorTone.coral => colors.expense,
      CategoryColorTone.amber => colors.warning,
      CategoryColorTone.teal => colors.categoryColor(0),
      CategoryColorTone.blue => colors.categoryColor(1),
      CategoryColorTone.orange => colors.categoryColor(2),
      CategoryColorTone.violet => colors.categoryColor(3),
      CategoryColorTone.pink => colors.categoryColor(4),
      CategoryColorTone.gold => colors.categoryColor(5),
    };
  }

  @override
  Widget build(BuildContext context) {
    final spec = IconHelper.resolveSpec(
      iconName: iconName,
      categoryName: categoryName,
    );
    final accent = accentForTone(context, spec.tone);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final startAlpha = isDark ? 0.30 : 0.22;
    final endAlpha = isDark ? 0.14 : 0.08;
    final radius = borderRadius ?? (size * 0.30);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: startAlpha),
            accent.withValues(alpha: endAlpha),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.38 : 0.24),
          width: size <= 28 ? 0.7 : 1.0,
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.16),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Text(
        spec.emoji,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: size * 0.52, height: 1.05),
      ),
    );
  }
}
