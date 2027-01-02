import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter/material.dart';

/// Hero Card Total Aset di layar Dompet (Finora Deep Emerald + quick actions).
class WalletHeroCard extends StatelessWidget {
  const WalletHeroCard({
    super.key,
    required this.totalBalance,
    required this.isVisible,
    required this.canTransfer,
    required this.onToggleVisibility,
    required this.onTransfer,
    required this.onOpenGroups,
    this.onOpenHistory,
  });

  final double totalBalance;
  final bool isVisible;
  final bool canTransfer;
  final VoidCallback onToggleVisibility;
  final VoidCallback onTransfer;
  final VoidCallback onOpenGroups;
  final VoidCallback? onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final onHero = colors.onHero;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.heroGradientStart, colors.heroGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -36,
              right: -28,
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: onHero.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -44,
              left: -24,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: onHero.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg + 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Aset',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: onHero.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        tooltip: isVisible
                            ? 'Sembunyikan saldo'
                            : 'Tampilkan saldo',
                        icon: Icon(
                          isVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: onHero.withValues(alpha: 0.90),
                          size: 20,
                        ),
                        onPressed: onToggleVisibility,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  CurrencyText(
                    totalBalance,
                    isVisible: isVisible,
                    style: AppTypography.heroAmount(context, color: onHero),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroActionButton(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Transfer',
                          onTap: canTransfer ? onTransfer : null,
                          onHero: onHero,
                        ),
                      ),
                      if (onOpenHistory != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _HeroActionButton(
                            key: const ValueKey('wallet_hero_history_button'),
                            icon: Icons.history_rounded,
                            label: 'Riwayat',
                            onTap: onOpenHistory,
                            onHero: onHero,
                          ),
                        ),
                      ],
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _HeroActionButton(
                          icon: Icons.folder_rounded,
                          label: 'Grup',
                          onTap: onOpenGroups,
                          onHero: onHero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.onHero,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color onHero;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = enabled ? onHero : onHero.withValues(alpha: 0.45);

    return Material(
      color: onHero.withValues(alpha: enabled ? 0.16 : 0.08),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 11,
            horizontal: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
