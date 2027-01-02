import 'package:duwitku/core/providers/notification_provider.dart';
import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/profile/widgets/notification_schedule_cards.dart';
import 'package:duwitku/ui/features/profile/widgets/notification_schedule_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Layar pengelola jadwal pengingat notifikasi kustom pengguna (Multi-Schedule).
class NotificationSchedulerScreen extends ConsumerWidget {
  const NotificationSchedulerScreen({super.key});

  void _openForm(BuildContext context, [NotificationSchedule? existing]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: NotificationScheduleFormSheet(existing: existing),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    NotificationSchedule schedule,
  ) async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Jadwal Pengingat'),
        content: Text(
          'Hapus jadwal "${schedule.title}" pukul ${schedule.formattedTime}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(notificationSchedulesProvider.notifier)
          .deleteSchedule(schedule.id);
    }
  }

  Future<void> _sendTest(BuildContext context, WidgetRef ref) async {
    final service = ref.read(notificationServiceProvider);
    await service.requestPermissions();
    await service.sendTestNotification(
      title: 'Pengingat Duwitku Aktif',
      body: 'Notifikasi pengingat keuangan Anda sudah siap digunakan.',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notifikasi uji coba telah dikirim.'),
        backgroundColor: context.duwitkuColors.income,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final schedules = ref.watch(notificationSchedulesProvider);
    final activeCount = schedules.where((s) => s.isEnabled).length;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(title: const Text('Pengingat Kustom'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          96,
        ),
        children: [
          NotificationHeaderBanner(
            totalCount: schedules.length,
            activeCount: activeCount,
            onTest: () => _sendTest(context, ref),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (schedules.isEmpty)
            NotificationEmptyView(
              onCreateCustom: () => _openForm(context),
              onApplyDailyTemplate: () => ref
                  .read(notificationSchedulesProvider.notifier)
                  .addSchedule(
                    title: 'Catat Pengeluaran Harian',
                    body:
                        'Yuk luangkan 1 menit untuk mencatat transaksi hari ini.',
                    hour: 20,
                    minute: 0,
                    weekdays: NotificationSchedule.everyDay,
                  ),
              onApplyWeekendTemplate: () => ref
                  .read(notificationSchedulesProvider.notifier)
                  .addSchedule(
                    title: 'Cek Anggaran Akhir Pekan',
                    body: 'Tinjau sisa anggaran dan pengeluaran minggu ini.',
                    hour: 9,
                    minute: 0,
                    weekdays: const {6},
                  ),
            )
          else ...[
            Text(
              'Jadwal Tersimpan',
              style: AppTypography.sectionTitle(context),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final schedule in schedules)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: NotificationScheduleCard(
                  schedule: schedule,
                  onTap: () => _openForm(context, schedule),
                  onToggle: (value) async {
                    if (value) {
                      await ref
                          .read(notificationServiceProvider)
                          .requestPermissions();
                    }
                    await ref
                        .read(notificationSchedulesProvider.notifier)
                        .toggleSchedule(schedule.id, value);
                  },
                  onDelete: () => _confirmDelete(context, ref, schedule),
                ),
              ),
          ],
          if (schedules.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Semua jadwal menggunakan zona waktu lokal perangkat Anda.',
              textAlign: TextAlign.center,
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('notif_add_fab'),
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text('Tambah Jadwal'),
      ),
    );
  }
}
