import 'package:funi_ui/funi_ui_material.dart' as funi;

export 'locale_formats_stub.dart'
    if (dart.library.js_interop) 'locale_formats_web.dart';

/// How a locale writes dates, times and numbers: the browser's own
/// (`Intl`), so every locale it knows, without a byte of data in the app.
abstract class LocaleFormats {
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

  /// `1,234`.
  String formatDecimal(int number);

  /// The letters of the days, Sunday first.
  List<String> get narrowWeekdays;

  /// The day a week starts on (0: Sunday).
  int get firstDayOfWeekIndex;

  /// How a time is written.
  funi.TimeOfDayFormat get timeOfDayFormat;

  /// `AM`.
  String get anteMeridiemAbbreviation;

  /// `PM`.
  String get postMeridiemAbbreviation;
}
