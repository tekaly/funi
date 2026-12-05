/// French dates (as `toLocaleDateString('fr-FR')` writes them).
library;

const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

const _shortMonths = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

const _weekdays = ['lun', 'mar', 'mer', 'jeu', 'ven', 'sam', 'dim'];

DateTime? _day(String text) {
  final day = DateTime.tryParse(text);
  return day == null ? null : DateTime(day.year, day.month, day.day);
}

/// `27 novembre 2026` (the text itself if not a date).
String frDate(String text) {
  final day = _day(text);
  if (day == null) {
    return text;
  }
  return '${day.day} ${_months[day.month - 1]} ${day.year}';
}

/// `jeu` (empty if not a date).
String frWeekday(String text) {
  final day = _day(text);
  return day == null ? '' : _weekdays[day.weekday - 1];
}

/// `déc.` (empty if not a date).
String frShortMonth(String text) {
  final day = _day(text);
  return day == null ? '' : _shortMonths[day.month - 1];
}

/// `03` (empty if not a date).
String dayOfMonth(String text) {
  final day = _day(text);
  return day == null ? '' : day.day.toString().padLeft(2, '0');
}

const _enMonths = [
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

const _enShortMonths = [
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

const _enWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// [text] (`yyyy-mm-dd`) in [language] (`fr`, `en`): `27 novembre 2026`,
/// `November 27, 2026` (the text itself if not a date).
String longDate(String text, String language) {
  final day = _day(text);
  if (day == null || language != 'en') {
    return frDate(text);
  }
  return '${_enMonths[day.month - 1]} ${day.day}, ${day.year}';
}

/// The day of the week of [text] in [language]: `jeu`, `Thu` (empty if not
/// a date).
String shortWeekday(String text, String language) {
  final day = _day(text);
  if (day == null || language != 'en') {
    return frWeekday(text);
  }
  return _enWeekdays[day.weekday - 1];
}

/// The month of [text] in [language]: `déc.`, `Dec` (empty if not a date).
String shortMonth(String text, String language) {
  final day = _day(text);
  if (day == null || language != 'en') {
    return frShortMonth(text);
  }
  return _enShortMonths[day.month - 1];
}

/// A time `14:30` in [language]: `14h30` in French.
String timeOfDay(String text, String language) =>
    language == 'en' ? text : text.replaceFirst(':', 'h');

/// [day] as `yyyy-mm-dd`.
String isoDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';
