import 'package:duwitku/domain/models/home_quick_shortcut.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';

/// Tile pintasan pada grid modal "Lainnya" di Beranda.
class HomeShortcutGridTile extends StatelessWidget {
  const HomeShortcutGridTile({
    required this.shortcut,
    required this.icon,
    required this.accent,
    required this.isEditing,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final HomeQuickShortcut shortcut;
  final IconData icon;
  final Color accent;
  final bool isEditing;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Material(
      color: isSelected
          ? colorScheme.primaryContainer.withValues(alpha: 0.45)
          : colors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(
          color: isSelected ? colorScheme.primary : colors.cardBorder,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('shortcut_sheet_item_${shortcut.id}'),
        onTap: onTap,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Icon(icon, color: accent, size: 20),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      shortcut.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isEditing || isSelected)
              Positioned(
                top: 5,
                right: 5,
                child: Icon(
                  isEditing
                      ? (isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded)
                      : Icons.push_pin_rounded,
                  size: isEditing ? 16 : 13,
                  color: isSelected ? colorScheme.primary : colors.subtleText,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
