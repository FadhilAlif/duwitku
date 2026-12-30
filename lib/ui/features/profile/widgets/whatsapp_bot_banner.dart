import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Banner status koneksi WhatsApp Bot di layar Profil.
class WhatsAppBotBanner extends ConsumerWidget {
  const WhatsAppBotBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.duwitkuColors;
    final theme = Theme.of(context);
    final profileAsync = ref.watch(profileStreamProvider);
    final phone = profileAsync.asData?.value.phoneNumber?.trim();
    final isConnected = phone != null && phone.isNotEmpty;

    if (isConnected) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Material(
          color: colors.heroGradientStart,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.heroGradientStart, colors.heroGradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: InkWell(
              onTap: () => context.push('/edit_profile'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.onHero.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Icon(
                        Icons.chat_rounded,
                        color: colors.onHero,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WhatsApp Bot Terhubung',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onHero,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '+$phone • Sinkron otomatis dengan WA Bot',
                            style: AppTypography.caption(
                              context,
                              color: colors.onHero.withValues(alpha: 0.88),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onHero.withValues(alpha: 0.9),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DuwitkuCard(
      onTap: () => context.push('/edit_profile'),
      color: colors.warningContainer.withValues(alpha: 0.45),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.warning.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              Icons.link_off_rounded,
              color: colors.warning,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WhatsApp Bot Belum Terhubung',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hubungkan nomor WA agar transaksi bot masuk otomatis',
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: colors.warning,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              'Hubungkan',
              style: AppTypography.caption(
                context,
                color: colors.onHero,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
