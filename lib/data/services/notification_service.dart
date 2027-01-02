import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Kontrak scheduler notifikasi agar mudah di-mock di unit & widget test.
abstract class NotificationSchedulerClient {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Future<void> syncAllSchedules(List<NotificationSchedule> schedules);
  Future<void> cancelSchedule(NotificationSchedule schedule);
  Future<void> sendTestNotification({
    required String title,
    required String body,
  });
}

/// Implementasi `flutter_local_notifications` dengan timezone lokal perangkat (`flutter_timezone`).
class FlutterLocalNotificationService implements NotificationSchedulerClient {
  FlutterLocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'duwitku_reminders';
  static const String _channelName = 'Pengingat Duwitku';
  static const String _channelDescription =
      'Pengingat kustom untuk mencatat pemasukan, pengeluaran, dan mengecek anggaran.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get _isSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  @override
  Future<void> initialize() async {
    if (_initialized || !_isSupportedPlatform) return;

    try {
      tzdata.initializeTimeZones();
      String timezoneName = 'Asia/Jakarta';
      try {
        final localTz = await FlutterTimezone.getLocalTimezone();
        if (localTz.isNotEmpty) {
          timezoneName = localTz;
        }
      } catch (_) {
        // Fallback aman ke WIB bila API timezone platform tidak mengembalikan nilai.
      }
      try {
        tz.setLocalLocation(tz.getLocation(timezoneName));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );

      await _plugin.initialize(settings);
      _initialized = true;
    } catch (e) {
      debugPrint('Notification initialize skipped: $e');
    }
  }

  @override
  Future<bool> requestPermissions() async {
    if (!_isSupportedPlatform) return false;
    await initialize();

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? false;
      }

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (e) {
      debugPrint('Notification permission error: $e');
    }
    return false;
  }

  @override
  Future<void> syncAllSchedules(List<NotificationSchedule> schedules) async {
    if (!_isSupportedPlatform) return;
    await initialize();

    try {
      await _plugin.cancelAll();
      final now = DateTime.now();
      final details = _notificationDetails();

      for (final schedule in schedules) {
        if (!schedule.isEnabled || schedule.weekdays.isEmpty) continue;

        for (final weekday in schedule.weekdays) {
          final nextLocal = NotificationSchedule.nextOccurrence(
            now: now,
            hour: schedule.hour,
            minute: schedule.minute,
            weekday: weekday,
          );
          final scheduledDate = tz.TZDateTime(
            tz.local,
            nextLocal.year,
            nextLocal.month,
            nextLocal.day,
            nextLocal.hour,
            nextLocal.minute,
          );

          await _plugin.zonedSchedule(
            schedule.notificationIdForWeekday(weekday),
            schedule.title,
            schedule.body,
            scheduledDate,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
    } catch (e) {
      debugPrint('Notification sync error: $e');
    }
  }

  @override
  Future<void> cancelSchedule(NotificationSchedule schedule) async {
    if (!_isSupportedPlatform) return;
    await initialize();

    try {
      for (final slotId in schedule.allNotificationIds) {
        await _plugin.cancel(slotId);
      }
    } catch (e) {
      debugPrint('Notification cancel error: $e');
    }
  }

  @override
  Future<void> sendTestNotification({
    required String title,
    required String body,
  }) async {
    if (!_isSupportedPlatform) return;
    await initialize();

    try {
      await _plugin.show(999999, title, body, _notificationDetails());
    } catch (e) {
      debugPrint('Notification test error: $e');
    }
  }
}
