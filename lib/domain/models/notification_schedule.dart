import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Model jadwal pengingat notifikasi kustom pengguna (disimpan lokal).
@immutable
class NotificationSchedule {
  const NotificationSchedule({
    required this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
    required this.weekdays,
    this.isEnabled = true,
  });

  /// ID unik `1..99999` agar slot ID per hari (`id * 10 + weekday`) tidak bertabrakan.
  final int id;
  final String title;
  final String body;
  final int hour;
  final int minute;

  /// Hari aktif `1..7` mengikuti standar `DateTime.monday`..`DateTime.sunday`.
  final Set<int> weekdays;
  final bool isEnabled;

  static const Set<int> everyDay = {1, 2, 3, 4, 5, 6, 7};
  static const Set<int> weekDaysOnly = {1, 2, 3, 4, 5};
  static const Set<int> weekendOnly = {6, 7};

  static const Map<int, String> shortDayLabels = {
    1: 'Sen',
    2: 'Sel',
    3: 'Rab',
    4: 'Kam',
    5: 'Jum',
    6: 'Sab',
    7: 'Min',
  };

  String get formattedTime =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get weekdaysLabel {
    if (weekdays.isEmpty) return 'Tidak ada hari dipilih';
    if (setEquals(weekdays, everyDay)) return 'Setiap hari';
    if (setEquals(weekdays, weekDaysOnly)) return 'Hari kerja (Sen–Jum)';
    if (setEquals(weekdays, weekendOnly)) return 'Akhir pekan (Sab–Min)';

    final sorted = weekdays.toList()..sort();
    return sorted.map((d) => shortDayLabels[d] ?? '$d').join(', ');
  }

  /// ID notifikasi platform deterministik untuk satu hari (`1..7`).
  int notificationIdForWeekday(int weekday) => id * 10 + weekday;

  /// Seluruh kemungkinan ID notifikasi milik jadwal ini (untuk pembatalan bersih).
  List<int> get allNotificationIds =>
      List<int>.generate(7, (index) => notificationIdForWeekday(index + 1));

  /// Menghitung jadwal berikutnya yang cocok dengan `(weekday, hour, minute)` setelah [now].
  static DateTime nextOccurrence({
    required DateTime now,
    required int hour,
    required int minute,
    required int weekday,
  }) {
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);
    final daysUntil = (weekday - candidate.weekday + 7) % 7;
    candidate = candidate.add(Duration(days: daysUntil));

    if (!candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 7));
    }
    return candidate;
  }

  NotificationSchedule copyWith({
    int? id,
    String? title,
    String? body,
    int? hour,
    int? minute,
    Set<int>? weekdays,
    bool? isEnabled,
  }) {
    return NotificationSchedule(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekdays: weekdays ?? this.weekdays,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    final sortedDays = weekdays.toList()..sort();
    return {
      'id': id,
      'title': title,
      'body': body,
      'hour': hour,
      'minute': minute,
      'weekdays': sortedDays,
      'is_enabled': isEnabled,
    };
  }

  factory NotificationSchedule.fromJson(Map<String, dynamic> json) {
    final rawDays = json['weekdays'];
    final parsedDays = <int>{};
    if (rawDays is List) {
      for (final item in rawDays) {
        final day = item is int ? item : int.tryParse('$item');
        if (day != null && day >= 1 && day <= 7) {
          parsedDays.add(day);
        }
      }
    }

    return NotificationSchedule(
      id: (json['id'] as num?)?.toInt() ?? 1,
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      hour: ((json['hour'] as num?)?.toInt() ?? 20).clamp(0, 23),
      minute: ((json['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      weekdays: parsedDays.isEmpty ? everyDay : parsedDays,
      isEnabled: json['is_enabled'] as bool? ?? true,
    );
  }

  static String encodeList(List<NotificationSchedule> schedules) {
    return jsonEncode(schedules.map((s) => s.toJson()).toList());
  }

  static List<NotificationSchedule> decodeList(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                NotificationSchedule.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationSchedule &&
        other.id == id &&
        other.title == title &&
        other.body == body &&
        other.hour == hour &&
        other.minute == minute &&
        setEquals(other.weekdays, weekdays) &&
        other.isEnabled == isEnabled;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    body,
    hour,
    minute,
    Object.hashAll(weekdays.toList()..sort()),
    isEnabled,
  );
}
