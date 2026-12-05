import 'package:meta/meta.dart';

import 'framework.dart';
import 'material_localizations.dart';
import 'media_query.dart';

/// Before or after noon, as a Flutter `DayPeriod`.
enum DayPeriod {
  /// Before noon.
  am,

  /// After noon.
  pm,
}

/// A time of the day, without a date or a time zone, as a Flutter
/// `TimeOfDay`: what [showTimePicker] gives.
@immutable
class TimeOfDay implements Comparable<TimeOfDay> {
  /// Creates a time of [hour] (0 to 23) and [minute] (0 to 59).
  const TimeOfDay({required this.hour, required this.minute});

  /// The time of the day of [time].
  TimeOfDay.fromDateTime(DateTime time)
    : hour = time.hour,
      minute = time.minute;

  /// The time now, in the local time zone.
  TimeOfDay.now() : this.fromDateTime(DateTime.now());

  /// The hours of a day.
  static const int hoursPerDay = 24;

  /// The hours of a period (am, pm).
  static const int hoursPerPeriod = 12;

  /// The minutes of an hour.
  static const int minutesPerHour = 60;

  /// The hour, 0 to 23.
  final int hour;

  /// The minute, 0 to 59.
  final int minute;

  /// A copy with the given fields replaced.
  TimeOfDay replacing({int? hour, int? minute}) {
    assert(hour == null || (hour >= 0 && hour < hoursPerDay));
    assert(minute == null || (minute >= 0 && minute < minutesPerHour));
    return TimeOfDay(hour: hour ?? this.hour, minute: minute ?? this.minute);
  }

  /// Before or after noon.
  DayPeriod get period => hour < hoursPerPeriod ? DayPeriod.am : DayPeriod.pm;

  /// The hour on a clock of 12 hours (12 for midnight and noon).
  int get hourOfPeriod => hour == 0 || hour == 12 ? 12 : hour - periodOffset;

  /// The hour the [period] starts at: 0 or 12.
  int get periodOffset => period == DayPeriod.am ? 0 : hoursPerPeriod;

  /// Whether this time is before [other].
  bool isBefore(TimeOfDay other) => compareTo(other) < 0;

  /// Whether this time is after [other].
  bool isAfter(TimeOfDay other) => compareTo(other) > 0;

  /// Whether this time is [other].
  bool isAtSameTimeAs(TimeOfDay other) => compareTo(other) == 0;

  @override
  int compareTo(TimeOfDay other) {
    final hours = hour.compareTo(other.hour);
    return hours == 0 ? minute.compareTo(other.minute) : hours;
  }

  /// This time as the locale of [context] writes it (`3:05 PM`, `15:05`).
  String format(BuildContext context) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        this,
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  @override
  bool operator ==(Object other) =>
      other is TimeOfDay && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'TimeOfDay(${two(hour)}:${two(minute)})';
  }
}

/// How a locale writes a time of the day, as a Flutter `TimeOfDayFormat`.
enum TimeOfDayFormat {
  /// `PM 3:05`.
  // ignore: constant_identifier_names
  a_space_h_colon_mm,

  /// `15 h 05`.
  frenchCanadian,

  /// `15:05`, `3:05` in the morning.
  // ignore: constant_identifier_names
  H_colon_mm,

  /// `3:05 PM`.
  // ignore: constant_identifier_names
  h_colon_mm_space_a,

  /// `15:05`, `03:05` in the morning.
  // ignore: constant_identifier_names
  HH_colon_mm,

  /// `15.05`.
  // ignore: constant_identifier_names
  HH_dot_mm,
}

/// How a [TimeOfDayFormat] writes the hour, as a Flutter `HourFormat`.
enum HourFormat {
  /// 00 to 23.
  // ignore: constant_identifier_names
  HH,

  /// 0 to 23.
  H,

  /// 1 to 12.
  h,
}

/// The hour format of a [TimeOfDayFormat].
HourFormat hourFormat({required TimeOfDayFormat of}) => switch (of) {
  TimeOfDayFormat.h_colon_mm_space_a ||
  TimeOfDayFormat.a_space_h_colon_mm => HourFormat.h,
  TimeOfDayFormat.H_colon_mm => HourFormat.H,
  TimeOfDayFormat.HH_dot_mm ||
  TimeOfDayFormat.HH_colon_mm ||
  TimeOfDayFormat.frenchCanadian => HourFormat.HH,
};
