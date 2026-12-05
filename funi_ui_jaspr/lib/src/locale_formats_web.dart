import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:funi_ui/funi_ui_material.dart' as funi;

import 'locale_formats.dart';

@JS('Intl.DateTimeFormat')
extension type _DateTimeFormat._(JSObject _) implements JSObject {
  external factory _DateTimeFormat(JSString locale, JSObject options);
  external JSString format(JSObject date);
  external JSArray<JSObject> formatToParts(JSObject date);
}

@JS('Intl.NumberFormat')
extension type _NumberFormat._(JSObject _) implements JSObject {
  external factory _NumberFormat(JSString locale);
  external JSString format(JSNumber number);
}

@JS('Intl.Locale')
extension type _Locale._(JSObject _) implements JSObject {
  external factory _Locale(JSString tag);
}

@JS('Date')
extension type _Date._(JSObject _) implements JSObject {
  external factory _Date(JSNumber millisecondsSinceEpoch);

  @JS('UTC')
  external static JSNumber utc(
    JSNumber year,
    JSNumber monthIndex,
    JSNumber day,
    JSNumber hour,
    JSNumber minute,
  );
}

final _cache = <String, LocaleFormats?>{};

/// The formats of the locale of [languageTag], from the browser's `Intl`;
/// null when it does not know the tag.
LocaleFormats? localeFormats(String languageTag) =>
    _cache.putIfAbsent(languageTag, () {
      try {
        final formats = _IntlFormats(languageTag);
        // Throws on a tag Intl refuses.
        formats.formatYear(DateTime(2000));
        return formats;
      } on Object {
        return null;
      }
    });

class _IntlFormats implements LocaleFormats {
  _IntlFormats(this.tag);

  final String tag;
  final _formats = <String, _DateTimeFormat>{};

  /// The fields of [date] as a UTC instant: formatted in UTC, whatever the
  /// time zone of the browser.
  static _Date _instant(DateTime date, [int hour = 0, int minute = 0]) => _Date(
    _Date.utc(
      date.year.toJS,
      (date.month - 1).toJS,
      date.day.toJS,
      hour.toJS,
      minute.toJS,
    ),
  );

  _DateTimeFormat _of(Map<String, Object> options) =>
      _formats['$options'] ??= _DateTimeFormat(
        tag.toJS,
        {...options, 'timeZone': 'UTC'}.jsify()! as JSObject,
      );

  String _date(Map<String, Object> options, DateTime date) =>
      _of(options).format(_instant(date)).toDart;

  /// The parts of a time (`hour`, `literal`, `minute`, `dayPeriod`).
  List<(String, String)> _timeParts(
    Map<String, Object> options,
    int hour,
    int minute,
  ) => [
    for (final part in _of(
      options,
    ).formatToParts(_instant(DateTime(2023), hour, minute)).toDart)
      ((part['type']! as JSString).toDart, (part['value']! as JSString).toDart),
  ];

  @override
  String formatYear(DateTime date) => _date(const {'year': 'numeric'}, date);

  @override
  String formatCompactDate(DateTime date) => _date(const {
    'year': 'numeric',
    'month': 'numeric',
    'day': 'numeric',
  }, date);

  @override
  String formatShortDate(DateTime date) => _date(const {
    'year': 'numeric',
    'month': 'short',
    'day': 'numeric',
  }, date);

  @override
  String formatMediumDate(DateTime date) => _date(const {
    'weekday': 'short',
    'month': 'short',
    'day': 'numeric',
  }, date);

  @override
  String formatFullDate(DateTime date) => _date(const {
    'weekday': 'long',
    'year': 'numeric',
    'month': 'long',
    'day': 'numeric',
  }, date);

  @override
  String formatMonthYear(DateTime date) =>
      _date(const {'year': 'numeric', 'month': 'long'}, date);

  @override
  String formatShortMonthDay(DateTime date) =>
      _date(const {'month': 'short', 'day': 'numeric'}, date);

  late final _numbers = _NumberFormat(tag.toJS);

  @override
  String formatDecimal(int number) => _numbers.format(number.toJS).toDart;

  // The first of January 2023 is a Sunday.
  @override
  late final List<String> narrowWeekdays = [
    for (var day = 1; day <= DateTime.daysPerWeek; day++)
      _date(const {'weekday': 'narrow'}, DateTime(2023, 1, day)),
  ];

  @override
  late final int firstDayOfWeekIndex = () {
    try {
      final locale = _Locale(tag.toJS);
      // A method in the standard, a getter in the browsers before it.
      final info = locale.has('getWeekInfo')
          ? locale.callMethod<JSObject?>('getWeekInfo'.toJS)
          : locale['weekInfo'] as JSObject?;
      final firstDay = info?['firstDay'];
      if (firstDay != null) {
        // 1 (Monday) to 7 (Sunday).
        return (firstDay as JSNumber).toDartInt % DateTime.daysPerWeek;
      }
    } on Object {
      // Below.
    }
    // A browser without the week of a locale: Sunday where most of its
    // speakers start the week on it, else Monday.
    final language = tag.split('-').first;
    return tag == 'en' ||
            tag == 'en-US' ||
            tag == 'en-CA' ||
            const {'pt', 'ja', 'zh', 'ko', 'he', 'hi'}.contains(language) &&
                tag != 'pt-PT'
        ? 0
        : 1;
  }();

  late final (funi.TimeOfDayFormat, String, String) _time = () {
    // The short time of the locale (`5:07 PM`, `17:07`, `17 h 07`).
    const options = {'timeStyle': 'short'};
    final parts = _timeParts(options, 15, 5);
    final types = [for (final (type, _) in parts) type];
    final hour = types.indexOf('hour');
    final minute = types.indexOf('minute');
    final period = types.indexOf('dayPeriod');
    String periodOf(int hour) =>
        _timeParts(const {'hour': 'numeric', 'hour12': true}, hour, 0)
            .where((part) => part.$1 == 'dayPeriod')
            .map((part) => part.$2)
            .firstOrNull ??
        (hour < 12 ? 'AM' : 'PM');
    final am = periodOf(3);
    final pm = periodOf(15);
    if (period >= 0) {
      return (
        period < hour
            ? funi.TimeOfDayFormat.a_space_h_colon_mm
            : funi.TimeOfDayFormat.h_colon_mm_space_a,
        am,
        pm,
      );
    }
    final separator = hour >= 0 && minute > hour
        ? parts.sublist(hour + 1, minute).map((part) => part.$2).join()
        : ':';
    if (separator.contains('h')) {
      return (funi.TimeOfDayFormat.frenchCanadian, am, pm);
    }
    if (separator.contains('.')) {
      return (funi.TimeOfDayFormat.HH_dot_mm, am, pm);
    }
    // Five in the morning: `05` or `5`.
    final morning = _timeParts(options, 5, 7);
    final padded = morning.any(
      (part) => part.$1 == 'hour' && part.$2.length == 2,
    );
    return (
      padded
          ? funi.TimeOfDayFormat.HH_colon_mm
          : funi.TimeOfDayFormat.H_colon_mm,
      am,
      pm,
    );
  }();

  @override
  funi.TimeOfDayFormat get timeOfDayFormat => _time.$1;

  @override
  String get anteMeridiemAbbreviation => _time.$2;

  @override
  String get postMeridiemAbbreviation => _time.$3;
}
