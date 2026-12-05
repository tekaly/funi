import 'framework.dart';
import 'pickers.dart';
import 'time.dart';

/// Material's own strings and formats of dates and times, as a Flutter
/// `MaterialLocalizations` (those funi uses): `MaterialLocalizations.of(
/// context).formatMediumDate(date)`.
///
/// The renderer gives them for the locale of the context: Flutter's own on
/// Flutter, the formats of the browser (`Intl`) in html.
abstract class MaterialLocalizations {
  /// The localizations of [context]: those of its renderer
  /// ([DefaultMaterialLocalizations] without one).
  static MaterialLocalizations of(BuildContext context) =>
      context is PlatformBuildContext
      ? context.materialLocalizations
      : const DefaultMaterialLocalizations();

  /// `OK`.
  String get okButtonLabel;

  /// `Cancel`.
  String get cancelButtonLabel;

  /// `Select date`, above a date picker.
  String get datePickerHelpText;

  /// `Date`: the headline of a date picker without a date.
  String get unspecifiedDate;

  /// `Previous month`.
  String get previousMonthTooltip;

  /// `Next month`.
  String get nextMonthTooltip;

  /// `Select year`.
  String get selectYearSemanticsLabel;

  /// `Select time`, above the dial of a time picker.
  String get timePickerDialHelpText;

  /// `Enter time`, above the fields of a time picker.
  String get timePickerInputHelpText;

  /// `Hour`.
  String get timePickerHourLabel;

  /// `Minute`.
  String get timePickerMinuteLabel;

  /// `Enter a valid time`.
  String get invalidTimeLabel;

  /// `AM`.
  String get anteMeridiemAbbreviation;

  /// `PM`.
  String get postMeridiemAbbreviation;

  /// The letters of the days of a week, Sunday first: `S`, `M`, `T`...
  List<String> get narrowWeekdays;

  /// The day a week starts on, an index of [narrowWeekdays].
  int get firstDayOfWeekIndex;

  /// How the locale writes a time ([alwaysUse24HourFormat]: on a clock of
  /// 24 hours whatever the locale).
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false});

  /// A whole number (`1,234`).
  String formatDecimal(int number);

  /// The hour of [timeOfDay] (`3`, `15`, `03`).
  String formatHour(TimeOfDay timeOfDay, {bool alwaysUse24HourFormat = false});

  /// The minute of [timeOfDay], on two digits.
  String formatMinute(TimeOfDay timeOfDay);

  /// A time (`3:05 PM`, `15:05`).
  String formatTimeOfDay(
    TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  });

  /// `2027`.
  String formatYear(DateTime date);

  /// `7/9/2027`.
  String formatCompactDate(DateTime date);

  /// `Jul 9, 2027`.
  String formatShortDate(DateTime date);

  /// `Fri, Jul 9`.
  String formatMediumDate(DateTime date);

  /// `Friday, July 9, 2027`.
  String formatFullDate(DateTime date);

  /// `July 2027`.
  String formatMonthYear(DateTime date);

  /// `Jul 9`.
  String formatShortMonthDay(DateTime date);
}

/// US English, as Flutter's `DefaultMaterialLocalizations`: without a
/// renderer, and what a renderer falls back on.
class DefaultMaterialLocalizations implements MaterialLocalizations {
  /// US English.
  const DefaultMaterialLocalizations();

  static const _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String _two(int value) => value.toString().padLeft(2, '0');

  @override
  String get okButtonLabel => 'OK';

  @override
  String get cancelButtonLabel => 'Cancel';

  @override
  String get datePickerHelpText => 'Select date';

  @override
  String get unspecifiedDate => 'Date';

  @override
  String get previousMonthTooltip => 'Previous month';

  @override
  String get nextMonthTooltip => 'Next month';

  @override
  String get selectYearSemanticsLabel => 'Select year';

  @override
  String get timePickerDialHelpText => 'Select time';

  @override
  String get timePickerInputHelpText => 'Enter time';

  @override
  String get timePickerHourLabel => 'Hour';

  @override
  String get timePickerMinuteLabel => 'Minute';

  @override
  String get invalidTimeLabel => 'Enter a valid time';

  @override
  String get anteMeridiemAbbreviation => 'AM';

  @override
  String get postMeridiemAbbreviation => 'PM';

  @override
  List<String> get narrowWeekdays => const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  int get firstDayOfWeekIndex => 0;

  @override
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) =>
      alwaysUse24HourFormat
      ? TimeOfDayFormat.HH_colon_mm
      : TimeOfDayFormat.h_colon_mm_space_a;

  @override
  String formatDecimal(int number) {
    final digits = number.abs().toString();
    final buffer = StringBuffer(number < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  String formatHour(
    TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  }) => switch (hourFormat(
    of: timeOfDayFormat(alwaysUse24HourFormat: alwaysUse24HourFormat),
  )) {
    HourFormat.HH => _two(timeOfDay.hour),
    HourFormat.H => '${timeOfDay.hour}',
    HourFormat.h => '${timeOfDay.hourOfPeriod}',
  };

  @override
  String formatMinute(TimeOfDay timeOfDay) => _two(timeOfDay.minute);

  @override
  String formatTimeOfDay(
    TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  }) {
    final hour = formatHour(
      timeOfDay,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
    );
    final minute = formatMinute(timeOfDay);
    final period = timeOfDay.period == DayPeriod.am
        ? anteMeridiemAbbreviation
        : postMeridiemAbbreviation;
    return switch (timeOfDayFormat(
      alwaysUse24HourFormat: alwaysUse24HourFormat,
    )) {
      TimeOfDayFormat.h_colon_mm_space_a => '$hour:$minute $period',
      TimeOfDayFormat.a_space_h_colon_mm => '$period $hour:$minute',
      TimeOfDayFormat.H_colon_mm ||
      TimeOfDayFormat.HH_colon_mm => '$hour:$minute',
      TimeOfDayFormat.HH_dot_mm => '$hour.$minute',
      TimeOfDayFormat.frenchCanadian => '$hour h $minute',
    };
  }

  @override
  String formatYear(DateTime date) => '${date.year}';

  @override
  String formatCompactDate(DateTime date) =>
      '${_two(date.month)}/${_two(date.day)}/${date.year}';

  @override
  String formatShortDate(DateTime date) =>
      '${_shortMonths[date.month - 1]} ${date.day}, ${date.year}';

  @override
  String formatMediumDate(DateTime date) =>
      '${_shortWeekdays[date.weekday - 1]}, '
      '${_shortMonths[date.month - 1]} ${date.day}';

  @override
  String formatFullDate(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} '
      '${date.day}, ${date.year}';

  @override
  String formatMonthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  @override
  String formatShortMonthDay(DateTime date) =>
      '${_shortMonths[date.month - 1]} ${date.day}';
}
