import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationSchedule', () {
    test('formats time and weekday presets cleanly', () {
      const daily = NotificationSchedule(
        id: 1,
        title: 'Catat',
        body: 'Yuk catat transaksi',
        hour: 7,
        minute: 5,
        weekdays: NotificationSchedule.everyDay,
      );
      expect(daily.formattedTime, '07:05');
      expect(daily.weekdaysLabel, 'Setiap hari');

      final weekdays = daily.copyWith(
        weekdays: NotificationSchedule.weekDaysOnly,
      );
      expect(weekdays.weekdaysLabel, 'Hari kerja (Sen–Jum)');

      final weekend = daily.copyWith(
        weekdays: NotificationSchedule.weekendOnly,
      );
      expect(weekend.weekdaysLabel, 'Akhir pekan (Sab–Min)');

      final custom = daily.copyWith(weekdays: {5, 1, 3});
      expect(custom.weekdaysLabel, 'Sen, Rab, Jum');
    });

    test('produces deterministic weekday slot IDs', () {
      const schedule = NotificationSchedule(
        id: 12,
        title: 'Test',
        body: 'Body',
        hour: 20,
        minute: 0,
        weekdays: {1, 3},
      );
      expect(schedule.notificationIdForWeekday(1), 121);
      expect(schedule.notificationIdForWeekday(7), 127);
      expect(schedule.allNotificationIds, [121, 122, 123, 124, 125, 126, 127]);
    });

    test('encodes and decodes list JSON round-trip safely', () {
      const schedules = [
        NotificationSchedule(
          id: 1,
          title: 'Malam',
          body: 'Catat pengeluaran',
          hour: 20,
          minute: 30,
          weekdays: {1, 2, 3, 4, 5},
          isEnabled: true,
        ),
        NotificationSchedule(
          id: 2,
          title: 'Weekend',
          body: 'Cek anggaran',
          hour: 9,
          minute: 0,
          weekdays: {6},
          isEnabled: false,
        ),
      ];

      final encoded = NotificationSchedule.encodeList(schedules);
      final decoded = NotificationSchedule.decodeList(encoded);
      expect(decoded, schedules);
      expect(NotificationSchedule.decodeList('bukan json'), isEmpty);
    });

    test(
      'nextOccurrence resolves future same-day, next-week, and cross-day',
      () {
        // 2027-01-04 adalah Senin (weekday = 1) pukul 10:00
        final monday10am = DateTime(2027, 1, 4, 10, 0);

        // Senin 20:00 -> hari yang sama
        expect(
          NotificationSchedule.nextOccurrence(
            now: monday10am,
            hour: 20,
            minute: 0,
            weekday: DateTime.monday,
          ),
          DateTime(2027, 1, 4, 20, 0),
        );

        // Senin 08:00 -> sudah lewat, pindah ke Senin minggu depan
        expect(
          NotificationSchedule.nextOccurrence(
            now: monday10am,
            hour: 8,
            minute: 0,
            weekday: DateTime.monday,
          ),
          DateTime(2027, 1, 11, 8, 0),
        );

        // Rabu 09:00 -> +2 hari
        expect(
          NotificationSchedule.nextOccurrence(
            now: monday10am,
            hour: 9,
            minute: 0,
            weekday: DateTime.wednesday,
          ),
          DateTime(2027, 1, 6, 9, 0),
        );
      },
    );
  });
}
