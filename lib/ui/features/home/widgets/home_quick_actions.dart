import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/home/widgets/home_quick_shortcuts_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Baris 4 aksi cepat di bawah Hero Card Beranda (3 pintasan kustom + Lainnya).
class HomeQuickActions extends ConsumerWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shortcuts = ref.watch(homeQuickShortcutsProvider);
    final colors = context.duwitkuColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          for (final shortcut in shortcuts) ...[
            _QuickActionButton(
              buttonKey: ValueKey('home_quick_action_${shortcut.id}'),
              icon: styleForHomeShortcut(context, shortcut).icon,
              label: shortcut.label,
              accent: styleForHomeShortcut(context, shortcut).accent,
              onTap: () => navigateHomeShortcut(context, ref, shortcut),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          _QuickActionButton(
            buttonKey: const ValueKey('home_quick_action_more'),
            icon: Icons.grid_view_rounded,
            label: 'Lainnya',
            accent: colors.subtleText,
            onTap: () => HomeQuickShortcutsSheet.show(context),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;

    return Expanded(
      child: Material(
        color: colors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(color: colors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: buttonKey,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md,
              horizontal: AppSpacing.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
