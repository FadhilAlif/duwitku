import 'dart:async';

import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/data/services/notification_service.dart';
import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationSchedulerClient>(
  (ref) => FlutterLocalNotificationService(),
);

/// Pengelola daftar jadwal pengingat notifikasi kustom pengguna (persisten lokal).
class NotificationSchedulesNotifier
    extends Notifier<List<NotificationSchedule>> {
  @override
  List<NotificationSchedule> build() {
    final service = ref.watch(localPrefsServiceProvider);
    final loaded = service?.getNotificationSchedules() ?? const [];
    return _sorted(loaded);
  }

  List<NotificationSchedule> _sorted(List<NotificationSchedule> items) {
    final copy = [...items];
    copy.sort((a, b) {
      final hourCmp = a.hour.compareTo(b.hour);
      if (hourCmp != 0) return hourCmp;
      final minCmp = a.minute.compareTo(b.minute);
      if (minCmp != 0) return minCmp;
      return a.id.compareTo(b.id);
    });
    return copy;
  }

  int _nextId(List<NotificationSchedule> existing) {
    if (existing.isEmpty) return 1;
    final used = existing.map((s) => s.id).toSet();
    final maxId = existing.fold<int>(0, (max, s) => s.id > max ? s.id : max);
    if (maxId < 99999) return maxId + 1;
    for (var candidate = 1; candidate <= 99999; candidate++) {
      if (!used.contains(candidate)) return candidate;
    }
    return 1;
  }

  Future<void> _persistAndSync(List<NotificationSchedule> updated) async {
    final sorted = _sorted(updated);
    state = sorted;
    await ref.read(localPrefsServiceProvider)?.setNotificationSchedules(sorted);
    await ref.read(notificationServiceProvider).syncAllSchedules(sorted);
  }

  Future<void> addSchedule({
    required String title,
    required String body,
    required int hour,
    required int minute,
    required Set<int> weekdays,
    bool isEnabled = true,
  }) async {
    final schedule = NotificationSchedule(
      id: _nextId(state),
      title: title.trim(),
      body: body.trim(),
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
      weekdays: Set<int>.from(weekdays),
      isEnabled: isEnabled,
    );
    await _persistAndSync([...state, schedule]);
  }

  Future<void> updateSchedule(NotificationSchedule updated) async {
    final nextList = [
      for (final item in state)
        if (item.id == updated.id) updated else item,
    ];
    await _persistAndSync(nextList);
  }

  Future<void> toggleSchedule(int id, bool isEnabled) async {
    final nextList = [
      for (final item in state)
        if (item.id == id) item.copyWith(isEnabled: isEnabled) else item,
    ];
    await _persistAndSync(nextList);
  }

  Future<void> deleteSchedule(int id) async {
    final target = state.where((s) => s.id == id).firstOrNull;
    final nextList = state.where((s) => s.id != id).toList();
    state = nextList;
    await ref
        .read(localPrefsServiceProvider)
        ?.setNotificationSchedules(nextList);
    if (target != null) {
      unawaited(ref.read(notificationServiceProvider).cancelSchedule(target));
    }
  }
}

final notificationSchedulesProvider =
    NotifierProvider<NotificationSchedulesNotifier, List<NotificationSchedule>>(
      NotificationSchedulesNotifier.new,
    );
