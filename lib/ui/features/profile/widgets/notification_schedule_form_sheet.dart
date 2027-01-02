import 'package:duwitku/core/providers/notification_provider.dart';
import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom sheet untuk membuat atau mengubah jadwal pengingat notifikasi kustom.
class NotificationScheduleFormSheet extends ConsumerStatefulWidget {
  const NotificationScheduleFormSheet({super.key, this.existing});

  final NotificationSchedule? existing;

  @override
  ConsumerState<NotificationScheduleFormSheet> createState() =>
      _NotificationScheduleFormSheetState();
}

class _NotificationScheduleFormSheetState
    extends ConsumerState<NotificationScheduleFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late TimeOfDay _selectedTime;
  late Set<int> _selectedDays;
  bool _isSubmitting = false;
  String? _dayError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _bodyController = TextEditingController(text: existing?.body ?? '');
    _selectedTime = TimeOfDay(
      hour: existing?.hour ?? 20,
      minute: existing?.minute ?? 0,
    );
    _selectedDays = existing != null
        ? Set<int>.from(existing.weekdays)
        : Set<int>.from(NotificationSchedule.everyDay);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  String get _formattedTime =>
      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _toggleDay(int day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
      _dayError = null;
    });
  }

  void _applyPreset(Set<int> days) {
    setState(() {
      _selectedDays = Set<int>.from(days);
      _dayError = null;
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return; // BR-11
    final validForm = _formKey.currentState!.validate();
    if (_selectedDays.isEmpty) {
      setState(() => _dayError = 'Pilih minimal 1 hari.');
      return;
    }
    if (!validForm) return;

    setState(() {
      _isSubmitting = true;
      _dayError = null;
    });

    try {
      final notifier = ref.read(notificationSchedulesProvider.notifier);
      final existing = widget.existing;
      if (existing != null) {
        await notifier.updateSchedule(
          existing.copyWith(
            title: _titleController.text.trim(),
            body: _bodyController.text.trim(),
            hour: _selectedTime.hour,
            minute: _selectedTime.minute,
            weekdays: Set<int>.from(_selectedDays),
          ),
        );
      } else {
        await notifier.addSchedule(
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
          hour: _selectedTime.hour,
          minute: _selectedTime.minute,
          weekdays: Set<int>.from(_selectedDays),
        );
      }
      if (!mounted) return;
      final colors = context.duwitkuColors;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            existing != null
                ? 'Jadwal pengingat diperbarui'
                : 'Jadwal pengingat ditambahkan',
          ),
          backgroundColor: colors.income,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan jadwal: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;
    final isEdit = widget.existing != null;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEdit ? 'Ubah Jadwal Pengingat' : 'Jadwal Pengingat Baru',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: _isSubmitting ? null : _pickTime,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _formattedTime,
                        style: AppTypography.heroAmount(
                          context,
                          color: colorScheme.primary,
                        ).copyWith(fontSize: 38),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ketuk untuk mengubah jam',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const ValueKey('notif_title_field'),
                controller: _titleController,
                enabled: !_isSubmitting,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul Pengingat',
                  hintText: 'Contoh: Catat Pengeluaran Hari Ini',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Judul tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const ValueKey('notif_body_field'),
                controller: _bodyController,
                enabled: !_isSubmitting,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Pesan Notifikasi',
                  hintText: 'Jangan lupa catat jajan & kopi hari ini ya!',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Pesan tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Ulangi pada Hari', style: AppTypography.cardTitle(context)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  _PresetChip(
                    label: 'Setiap Hari',
                    selected: setEquals(
                      _selectedDays,
                      NotificationSchedule.everyDay,
                    ),
                    onTap: () => _applyPreset(NotificationSchedule.everyDay),
                  ),
                  _PresetChip(
                    label: 'Hari Kerja',
                    selected: setEquals(
                      _selectedDays,
                      NotificationSchedule.weekDaysOnly,
                    ),
                    onTap: () =>
                        _applyPreset(NotificationSchedule.weekDaysOnly),
                  ),
                  _PresetChip(
                    label: 'Akhir Pekan',
                    selected: setEquals(
                      _selectedDays,
                      NotificationSchedule.weekendOnly,
                    ),
                    onTap: () => _applyPreset(NotificationSchedule.weekendOnly),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var day = 1; day <= 7; day++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: _DayChip(
                          label: NotificationSchedule.shortDayLabels[day]!,
                          selected: _selectedDays.contains(day),
                          onTap: _isSubmitting ? null : () => _toggleDay(day),
                        ),
                      ),
                    ),
                ],
              ),
              if (_dayError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _dayError!,
                  style: AppTypography.caption(
                    context,
                    color: colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                key: const ValueKey('notif_save_button'),
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md + 2,
                  ),
                ),
                child: _isSubmitting
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : Text(isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primaryContainer,
      backgroundColor: colors.surfaceMuted,
      labelStyle: AppTypography.caption(
        context,
        color: selected ? colorScheme.primary : colors.subtleText,
      ).copyWith(fontWeight: FontWeight.w700),
      shape: const StadiumBorder(),
      side: BorderSide(
        color: selected ? colorScheme.primary : colors.cardBorder,
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    return Material(
      color: selected ? colorScheme.primary : colors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Center(
            child: Text(
              label,
              style: AppTypography.caption(
                context,
                color: selected ? colorScheme.onPrimary : colors.subtleText,
              ).copyWith(fontWeight: FontWeight.w700, fontSize: 11),
            ),
          ),
        ),
      ),
    );
  }
}
