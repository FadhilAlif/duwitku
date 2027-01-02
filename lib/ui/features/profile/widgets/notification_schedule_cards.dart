import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Banner ringkasan status pengingat aktif dan tombol uji coba notifikasi.
class NotificationHeaderBanner extends StatelessWidget {
  const NotificationHeaderBanner({
    super.key,
    required this.totalCount,
    required this.activeCount,
    required this.onTest,
  });

  final int totalCount;
  final int activeCount;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    final onHero = colors.onHero;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.heroGradientStart, colors.heroGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: onHero.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(
                Icons.notifications_active_rounded,
                color: onHero,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$activeCount dari $totalCount Jadwal Aktif',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: onHero,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Atur jam & pesan sesuai kebiasaan Anda',
                    style: AppTypography.caption(
                      context,
                      color: onHero.withValues(alpha: 0.86),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonal(
              onPressed: onTest,
              style: FilledButton.styleFrom(
                backgroundColor: onHero.withValues(alpha: 0.2),
                foregroundColor: onHero,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Tes'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu satu jadwal pengingat kustom beserta sakelar aktif dan tombol hapus.
class NotificationScheduleCard extends StatelessWidget {
  const NotificationScheduleCard({
    super.key,
    required this.schedule,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final NotificationSchedule schedule;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final active = schedule.isEnabled;

    return DuwitkuCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                schedule.formattedTime,
                style: AppTypography.heroAmount(
                  context,
                  color: active ? colorScheme.primary : colors.subtleText,
                ).copyWith(fontSize: 28),
              ),
              const Spacer(),
              Switch.adaptive(value: active, onChanged: onToggle),
              IconButton(
                tooltip: 'Hapus jadwal',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colorScheme.error,
                  size: 20,
                ),
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            schedule.title,
            style: AppTypography.cardTitle(
              context,
              color: active ? colorScheme.onSurface : colors.subtleText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            schedule.body,
            style: AppTypography.caption(context, color: colors.subtleText),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 2,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: active
                  ? colorScheme.primaryContainer.withValues(alpha: 0.65)
                  : colors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              schedule.weekdaysLabel,
              style: AppTypography.caption(
                context,
                color: active ? colorScheme.primary : colors.subtleText,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan kosong beserta template cepat jadwal pengingat notifikasi.
class NotificationEmptyView extends StatelessWidget {
  const NotificationEmptyView({
    super.key,
    required this.onCreateCustom,
    required this.onApplyDailyTemplate,
    required this.onApplyWeekendTemplate,
  });

  final VoidCallback onCreateCustom;
  final VoidCallback onApplyDailyTemplate;
  final VoidCallback onApplyWeekendTemplate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DuwitkuCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Icon(
                Icons.alarm_add_rounded,
                size: 48,
                color: colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Belum Ada Pengingat',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Mulai cepat dari template di bawah atau buat jadwal kustom Anda sendiri.',
                textAlign: TextAlign.center,
                style: AppTypography.caption(context, color: colors.subtleText),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: onCreateCustom,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Buat Jadwal Baru'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Template Cepat', style: AppTypography.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        DuwitkuCard(
          onTap: onApplyDailyTemplate,
          child: Row(
            children: [
              Icon(Icons.nights_stay_rounded, color: colorScheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catat Pengeluaran Harian • 20:00',
                      style: AppTypography.cardTitle(context),
                    ),
                    Text(
                      'Setiap hari',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.add_circle_outline_rounded,
                color: colorScheme.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        DuwitkuCard(
          onTap: onApplyWeekendTemplate,
          child: Row(
            children: [
              Icon(Icons.weekend_rounded, color: colorScheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cek Anggaran Akhir Pekan • Sab 09:00',
                      style: AppTypography.cardTitle(context),
                    ),
                    Text(
                      'Setiap Sabtu',
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.add_circle_outline_rounded,
                color: colorScheme.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
