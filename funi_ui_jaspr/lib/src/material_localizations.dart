import 'package:funi_ui/funi_ui_material.dart' as funi;

import 'locale_formats.dart';

/// Material's own strings of a language (Flutter's: its
/// `GlobalMaterialLocalizations`).
class _Strings {
  const _Strings({
    required this.ok,
    required this.cancel,
    required this.datePickerHelp,
    required this.unspecifiedDate,
    required this.previousMonth,
    required this.nextMonth,
    required this.selectYear,
    required this.timePickerDialHelp,
    required this.timePickerInputHelp,
    required this.hour,
    required this.minute,
    required this.invalidTime,
  });

  final String ok;
  final String cancel;
  final String datePickerHelp;
  final String unspecifiedDate;
  final String previousMonth;
  final String nextMonth;
  final String selectYear;
  final String timePickerDialHelp;
  final String timePickerInputHelp;
  final String hour;
  final String minute;
  final String invalidTime;
}

/// By language code; English for the others (their dates and times are
/// still the locale's, see [LocaleFormats]).
const _strings = <String, _Strings>{
  'fr': _Strings(
    ok: 'OK',
    cancel: 'Annuler',
    datePickerHelp: 'Sélectionner une date',
    unspecifiedDate: 'Date',
    previousMonth: 'Mois précédent',
    nextMonth: 'Mois suivant',
    selectYear: 'Sélectionner une année',
    timePickerDialHelp: 'Sélectionner une heure',
    timePickerInputHelp: 'Saisir une heure',
    hour: 'Heure',
    minute: 'Minute',
    invalidTime: 'Veuillez indiquer une heure valide',
  ),
  'es': _Strings(
    ok: 'ACEPTAR',
    cancel: 'Cancelar',
    datePickerHelp: 'Seleccionar fecha',
    unspecifiedDate: 'Fecha',
    previousMonth: 'Mes anterior',
    nextMonth: 'Mes siguiente',
    selectYear: 'Seleccionar año',
    timePickerDialHelp: 'Seleccionar hora',
    timePickerInputHelp: 'Introducir hora',
    hour: 'Hora',
    minute: 'Minuto',
    invalidTime: 'Indica una hora válida',
  ),
  'de': _Strings(
    ok: 'OK',
    cancel: 'Abbrechen',
    datePickerHelp: 'Datum auswählen',
    unspecifiedDate: 'Datum',
    previousMonth: 'Vorheriger Monat',
    nextMonth: 'Nächster Monat',
    selectYear: 'Jahr auswählen',
    timePickerDialHelp: 'Uhrzeit auswählen',
    timePickerInputHelp: 'Uhrzeit eingeben',
    hour: 'Stunde',
    minute: 'Minute',
    invalidTime: 'Geben Sie eine gültige Uhrzeit ein',
  ),
  'it': _Strings(
    ok: 'OK',
    cancel: 'Annulla',
    datePickerHelp: 'Seleziona data',
    unspecifiedDate: 'Data',
    previousMonth: 'Mese precedente',
    nextMonth: 'Mese successivo',
    selectYear: 'Seleziona anno',
    timePickerDialHelp: 'Seleziona ora',
    timePickerInputHelp: 'Inserisci ora',
    hour: 'Ora',
    minute: 'Minuto',
    invalidTime: 'Inserisci un orario valido',
  ),
  'pt': _Strings(
    ok: 'OK',
    cancel: 'Cancelar',
    datePickerHelp: 'Selecione a data',
    unspecifiedDate: 'Data',
    previousMonth: 'Mês anterior',
    nextMonth: 'Próximo mês',
    selectYear: 'Selecione o ano',
    timePickerDialHelp: 'Selecione o horário',
    timePickerInputHelp: 'Insira o horário',
    hour: 'Hora',
    minute: 'Minuto',
    invalidTime: 'Insira um horário válido',
  ),
  'nl': _Strings(
    ok: 'OK',
    cancel: 'Annuleren',
    datePickerHelp: 'Datum selecteren',
    unspecifiedDate: 'Datum',
    previousMonth: 'Vorige maand',
    nextMonth: 'Volgende maand',
    selectYear: 'Jaar selecteren',
    timePickerDialHelp: 'Tijd selecteren',
    timePickerInputHelp: 'Tijd opgeven',
    hour: 'Uur',
    minute: 'Minuut',
    invalidTime: 'Geef een geldige tijd op',
  ),
};

final _cache = <String, funi.MaterialLocalizations>{};

/// Material's strings and formats in html for [locale]: the dates, times
/// and numbers of the browser (`Intl`: any locale; US English on the VM),
/// Material's own strings for seven languages (English for the others).
funi.MaterialLocalizations jasprMaterialLocalizations(funi.Locale locale) =>
    _cache[locale.toLanguageTag()] ??= _JasprMaterialLocalizations(
      _strings[locale.languageCode],
      localeFormats(locale.toLanguageTag()),
    );

class _JasprMaterialLocalizations extends funi.DefaultMaterialLocalizations {
  const _JasprMaterialLocalizations(this._own, this._formats);

  final _Strings? _own;
  final LocaleFormats? _formats;

  @override
  String get okButtonLabel => _own?.ok ?? super.okButtonLabel;

  @override
  String get cancelButtonLabel => _own?.cancel ?? super.cancelButtonLabel;

  @override
  String get datePickerHelpText =>
      _own?.datePickerHelp ?? super.datePickerHelpText;

  @override
  String get unspecifiedDate => _own?.unspecifiedDate ?? super.unspecifiedDate;

  @override
  String get previousMonthTooltip =>
      _own?.previousMonth ?? super.previousMonthTooltip;

  @override
  String get nextMonthTooltip => _own?.nextMonth ?? super.nextMonthTooltip;

  @override
  String get selectYearSemanticsLabel =>
      _own?.selectYear ?? super.selectYearSemanticsLabel;

  @override
  String get timePickerDialHelpText =>
      _own?.timePickerDialHelp ?? super.timePickerDialHelpText;

  @override
  String get timePickerInputHelpText =>
      _own?.timePickerInputHelp ?? super.timePickerInputHelpText;

  @override
  String get timePickerHourLabel => _own?.hour ?? super.timePickerHourLabel;

  @override
  String get timePickerMinuteLabel =>
      _own?.minute ?? super.timePickerMinuteLabel;

  @override
  String get invalidTimeLabel => _own?.invalidTime ?? super.invalidTimeLabel;

  @override
  String get anteMeridiemAbbreviation =>
      _formats?.anteMeridiemAbbreviation ?? super.anteMeridiemAbbreviation;

  @override
  String get postMeridiemAbbreviation =>
      _formats?.postMeridiemAbbreviation ?? super.postMeridiemAbbreviation;

  @override
  List<String> get narrowWeekdays =>
      _formats?.narrowWeekdays ?? super.narrowWeekdays;

  @override
  int get firstDayOfWeekIndex =>
      _formats?.firstDayOfWeekIndex ?? super.firstDayOfWeekIndex;

  @override
  funi.TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) {
    final format = _formats?.timeOfDayFormat;
    if (format == null) {
      return super.timeOfDayFormat(
        alwaysUse24HourFormat: alwaysUse24HourFormat,
      );
    }
    return alwaysUse24HourFormat &&
            funi.hourFormat(of: format) == funi.HourFormat.h
        ? funi.TimeOfDayFormat.HH_colon_mm
        : format;
  }

  @override
  String formatDecimal(int number) =>
      _formats?.formatDecimal(number) ?? super.formatDecimal(number);

  @override
  String formatYear(DateTime date) =>
      _formats?.formatYear(date) ?? super.formatYear(date);

  @override
  String formatCompactDate(DateTime date) =>
      _formats?.formatCompactDate(date) ?? super.formatCompactDate(date);

  @override
  String formatShortDate(DateTime date) =>
      _formats?.formatShortDate(date) ?? super.formatShortDate(date);

  @override
  String formatMediumDate(DateTime date) =>
      _formats?.formatMediumDate(date) ?? super.formatMediumDate(date);

  @override
  String formatFullDate(DateTime date) =>
      _formats?.formatFullDate(date) ?? super.formatFullDate(date);

  @override
  String formatMonthYear(DateTime date) =>
      _formats?.formatMonthYear(date) ?? super.formatMonthYear(date);

  @override
  String formatShortMonthDay(DateTime date) =>
      _formats?.formatShortMonthDay(date) ?? super.formatShortMonthDay(date);
}
