import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Baris 4 aksi cepat ala Finora di bawah Hero Card Beranda.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          _QuickActionButton(
            icon: Icons.edit_note_rounded,
            label: 'Catat',
            accent: colorScheme.primary,
            onTap: () => context.push('/transaction_form'),
          ),
          const SizedBox(width: AppSpacing.sm),
          _QuickActionButton(
            icon: Icons.document_scanner_rounded,
            label: 'Struk',
            accent: colors.categoryColor(1),
            onTap: () => context.push('/scan_struk'),
          ),
          const SizedBox(width: AppSpacing.sm),
          _QuickActionButton(
            icon: Icons.mic_rounded,
            label: 'Suara',
            accent: colors.categoryColor(3),
            onTap: () => context.push('/voice_input'),
          ),
          const SizedBox(width: AppSpacing.sm),
          _QuickActionButton(
            icon: Icons.swap_horiz_rounded,
            label: 'Transfer',
            accent: colors.warning,
            onTap: () => context.push('/transfer'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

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
