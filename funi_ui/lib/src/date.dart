import 'material_localizations.dart';

/// Whether [day] can be picked in a date picker.
typedef SelectableDayPredicate = bool Function(DateTime day);

/// How a date picker starts, as a Flutter `DatePickerEntryMode`.
enum DatePickerEntryMode {
  /// A calendar, with a button to type the date instead.
  calendar,

  /// A text field, with a button to show the calendar instead.
  input,

  /// A calendar only.
  calendarOnly,

  /// A text field only.
  inputOnly,
}

/// What the calendar of a date picker shows first, as a Flutter
/// `DatePickerMode`.
enum DatePickerMode {
  /// The days of a month.
  day,

  /// The years.
  year,
}

/// Dates without a time, as Flutter's `DateUtils`.
abstract final class DateUtils {
  /// [date] at midnight.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Whether both are the same day (or both null).
  static bool isSameDay(DateTime? dateA, DateTime? dateB) =>
      dateA?.year == dateB?.year &&
      dateA?.month == dateB?.month &&
      dateA?.day == dateB?.day;

  /// Whether both are in the same month (or both null).
  static bool isSameMonth(DateTime? dateA, DateTime? dateB) =>
      dateA?.year == dateB?.year && dateA?.month == dateB?.month;

  /// The months from the month of [startDate] to the month of [endDate].
  static int monthDelta(DateTime startDate, DateTime endDate) =>
      (endDate.year - startDate.year) * 12 + endDate.month - startDate.month;

  /// The first day of the month [monthsToAdd] after the one of
  /// [monthDate].
  static DateTime addMonthsToMonthDate(DateTime monthDate, int monthsToAdd) =>
      DateTime(monthDate.year, monthDate.month + monthsToAdd);

  /// [date] plus [days], at midnight.
  static DateTime addDaysToDate(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// The empty cells before the first day of a month in a calendar whose
  /// weeks start as [localizations] says.
  static int firstDayOffset(
    int year,
    int month,
    MaterialLocalizations localizations,
  ) {
    // Monday is 0.
    final weekdayFromMonday = DateTime(year, month).weekday - 1;
    final firstDayOfWeek = (localizations.firstDayOfWeekIndex - 1) % 7;
    return (weekdayFromMonday - firstDayOfWeek) % 7;
  }

  /// The days of [month] (1 to 12) of [year].
  static int getDaysInMonth(int year, int month) {
    if (month == DateTime.february) {
      final leap = (year % 4 == 0) && (year % 100 != 0) || (year % 400 == 0);
      return leap ? 29 : 28;
    }
    const days = [31, -1, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return days[month - 1];
  }
}
