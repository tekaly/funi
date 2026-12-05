// The date and time pickers: Flutter's own dialogs behind funi's
// showDatePicker and showTimePicker, Flutter's Material localizations
// behind funi's, and the dialogs funi draws for the html renderer
// (DatePickerDialogBody, TimePickerDialogBody) laid out as Flutter's.
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

const _locales = [funi.Locale('en', 'US'), funi.Locale('fr')];

/// A portrait view, as a phone: Flutter's pickers have a landscape layout
/// funi does not draw.
void _portrait(WidgetTester tester) {
  tester.view.physicalSize = const m.Size(600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [child] at the top left of a funi app in [locale].
Future<void> _pump(
  WidgetTester tester,
  funi.Widget child, {
  funi.Locale locale = const funi.Locale('en', 'US'),
}) async {
  _portrait(tester);
  await tester.pumpWidget(const m.SizedBox());
  await tester.pumpWidget(
    funiUiFlutter.widget(
      funi.MaterialApp(
        locale: locale,
        supportedLocales: _locales,
        localizationsDelegates: funi.GlobalMaterialLocalizations.delegates,
        home: funi.Material(
          child: funi.Align(alignment: funi.Alignment.topLeft, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Flutter's own [dialog], alone in an app in [locale]; the rectangle of
/// its surface.
Future<m.Rect> _pumpNative(
  WidgetTester tester,
  m.Widget dialog, {
  m.Locale locale = const m.Locale('en', 'US'),
}) async {
  _portrait(tester);
  await tester.pumpWidget(const m.SizedBox());
  await tester.pumpWidget(
    m.MaterialApp(
      locale: locale,
      supportedLocales: const [m.Locale('en', 'US'), m.Locale('fr')],
      localizationsDelegates: m.GlobalMaterialLocalizations.delegates,
      theme: m.ThemeData(visualDensity: m.VisualDensity.standard),
      home: m.Scaffold(body: dialog),
    ),
  );
  await tester.pumpAndSettle();
  return tester.getRect(
    find
        .descendant(
          of: find.byType(m.Dialog),
          matching: find.byType(m.Material),
        )
        .first,
  );
}

/// Where each of [finders] is, from [origin]: left, top, height (and
/// width when [widths]).
Map<String, List<String>> _places(
  WidgetTester tester,
  m.Offset origin,
  Map<String, Finder> finders, {
  bool widths = false,
}) => {
  for (final MapEntry(key: name, value: finder) in finders.entries)
    name: [
      for (final element in finder.evaluate())
        () {
          final rect = tester
              .getRect(find.byElementPredicate((other) => other == element))
              .shift(-origin);
          String round(double value) => (value * 2).round() / 2 == 0
              ? '0.0'
              : ((value * 2).round() / 2).toStringAsFixed(1);
          return '${round(rect.left)},${round(rect.top)} '
              '${widths ? '${round(rect.width)}x' : ''}${round(rect.height)}';
        }(),
    ],
};

/// A button showing a picker, its result in [results].
class _Opener extends funi.StatelessWidget {
  const _Opener(this.open);

  final Future<void> Function(funi.BuildContext context) open;

  @override
  funi.Widget build(funi.BuildContext context) => funi.TextButton(
    onPressed: () => open(context),
    child: const funi.Text('Open'),
  );
}

/// What a context formats, for the test to read.
class _Formats extends funi.StatelessWidget {
  const _Formats(this.onBuild);

  final void Function(funi.BuildContext context) onBuild;

  @override
  funi.Widget build(funi.BuildContext context) {
    onBuild(context);
    return const funi.SizedBox();
  }
}

void main() {
  final day = DateTime(2027, 7, 9);
  final first = DateTime(2027, 7, 7);
  final last = DateTime(2027, 8, 15);
  final today = DateTime(2027, 7, 12);

  testWidgets('showDatePicker: Flutter\'s dialog, the day picked', (
    tester,
  ) async {
    final results = <DateTime?>[];
    await _pump(
      tester,
      _Opener(
        (context) async => results.add(
          await funi.showDatePicker(
            context: context,
            initialDate: day,
            firstDate: first,
            lastDate: last,
            currentDate: today,
            // Sundays off.
            selectableDayPredicate: (day) => day.weekday != DateTime.sunday,
            helpText: 'Arrival',
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(m.DatePickerDialog), findsOneWidget);
    expect(find.text('Arrival'), findsOneWidget);
    expect(find.text('Fri, Jul 9'), findsOneWidget);
    expect(find.text('July 2027'), findsOneWidget);
    // A day before the first, a Sunday: not picked.
    await tester.tap(find.text('6'), warnIfMissed: false);
    await tester.tap(find.text('11'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Fri, Jul 9'), findsOneWidget);
    await tester.tap(find.text('14'));
    await tester.pumpAndSettle();
    expect(find.text('Wed, Jul 14'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(m.DatePickerDialog), findsNothing);
    expect(results, [DateTime(2027, 7, 14)]);

    // Cancelled: null.
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(results, [DateTime(2027, 7, 14), null]);
  });

  testWidgets('showTimePicker: Flutter\'s dialog, the time typed', (
    tester,
  ) async {
    final results = <funi.TimeOfDay?>[];
    await _pump(
      tester,
      _Opener(
        (context) async => results.add(
          await funi.showTimePicker(
            context: context,
            initialTime: const funi.TimeOfDay(hour: 15, minute: 5),
            initialEntryMode: funi.TimePickerEntryMode.input,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(m.TimePickerDialog), findsOneWidget);
    expect(find.text('Enter time'), findsOneWidget);
    await tester.enterText(find.byType(m.EditableText).first, '9');
    await tester.enterText(find.byType(m.EditableText).last, '40');
    await tester.tap(find.text('AM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(results, [const funi.TimeOfDay(hour: 9, minute: 40)]);

    // The dial by default; cancelled: null.
    await _pump(
      tester,
      _Opener(
        (context) async => results.add(
          await funi.showTimePicker(
            context: context,
            initialTime: const funi.TimeOfDay(hour: 15, minute: 5),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Select time'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(results, [const funi.TimeOfDay(hour: 9, minute: 40), null]);
  });

  testWidgets('TimeOfDay: its periods, its order', (tester) async {
    const time = funi.TimeOfDay(hour: 15, minute: 5);
    expect(time.period, funi.DayPeriod.pm);
    expect(time.hourOfPeriod, 3);
    expect(time.periodOffset, 12);
    expect(const funi.TimeOfDay(hour: 0, minute: 0).hourOfPeriod, 12);
    expect(const funi.TimeOfDay(hour: 12, minute: 0).hourOfPeriod, 12);
    expect(
      time.replacing(minute: 30),
      const funi.TimeOfDay(hour: 15, minute: 30),
    );
    expect(time.isAfter(const funi.TimeOfDay(hour: 15, minute: 4)), isTrue);
    expect(time.isBefore(const funi.TimeOfDay(hour: 16, minute: 0)), isTrue);
    expect('$time', '${const m.TimeOfDay(hour: 15, minute: 5)}');
    expect(
      funi.TimeOfDay.fromDateTime(DateTime(2027, 7, 9, 8, 30)),
      const funi.TimeOfDay(hour: 8, minute: 30),
    );
  });

  for (final locale in _locales) {
    testWidgets('MaterialLocalizations.of: Flutter\'s, $locale', (
      tester,
    ) async {
      late funi.MaterialLocalizations localizations;
      late String formatted;
      const time = funi.TimeOfDay(hour: 15, minute: 5);
      await _pump(
        tester,
        _Formats((context) {
          localizations = funi.MaterialLocalizations.of(context);
          formatted = time.format(context);
        }),
        locale: locale,
      );
      final native = m.MaterialLocalizations.of(
        tester.element(find.byType(m.Material).first),
      );
      const nativeTime = m.TimeOfDay(hour: 15, minute: 5);
      expect(localizations.okButtonLabel, native.okButtonLabel);
      expect(localizations.cancelButtonLabel, native.cancelButtonLabel);
      expect(localizations.datePickerHelpText, native.datePickerHelpText);
      expect(
        localizations.timePickerInputHelpText,
        native.timePickerInputHelpText,
      );
      expect(localizations.narrowWeekdays, native.narrowWeekdays);
      expect(localizations.firstDayOfWeekIndex, native.firstDayOfWeekIndex);
      expect(localizations.formatMediumDate(day), native.formatMediumDate(day));
      expect(localizations.formatFullDate(day), native.formatFullDate(day));
      expect(localizations.formatMonthYear(day), native.formatMonthYear(day));
      expect(localizations.formatShortDate(day), native.formatShortDate(day));
      expect(
        localizations.formatCompactDate(day),
        native.formatCompactDate(day),
      );
      expect(
        localizations.formatTimeOfDay(time),
        native.formatTimeOfDay(nativeTime),
      );
      expect(formatted, native.formatTimeOfDay(nativeTime));
      expect(
        localizations.timeOfDayFormat().name,
        native.timeOfDayFormat().name,
      );
      expect(formatted, locale.languageCode == 'fr' ? '15:05' : '3:05 PM');
      expect(
        localizations.formatMediumDate(day),
        locale.languageCode == 'fr' ? 'ven. 9 juil.' : 'Fri, Jul 9',
      );
    });
  }

  test('DefaultMaterialLocalizations: Flutter\'s US English', () {
    const funiDefault = funi.DefaultMaterialLocalizations();
    const native = m.DefaultMaterialLocalizations();
    const time = funi.TimeOfDay(hour: 15, minute: 5);
    const nativeTime = m.TimeOfDay(hour: 15, minute: 5);
    expect(funiDefault.formatMediumDate(day), native.formatMediumDate(day));
    expect(funiDefault.formatFullDate(day), native.formatFullDate(day));
    expect(funiDefault.formatMonthYear(day), native.formatMonthYear(day));
    expect(funiDefault.formatShortDate(day), native.formatShortDate(day));
    expect(funiDefault.formatCompactDate(day), native.formatCompactDate(day));
    expect(
      funiDefault.formatShortMonthDay(day),
      native.formatShortMonthDay(day),
    );
    expect(funiDefault.formatYear(day), native.formatYear(day));
    expect(funiDefault.formatDecimal(1234567), native.formatDecimal(1234567));
    expect(funiDefault.formatDecimal(31), native.formatDecimal(31));
    expect(funiDefault.narrowWeekdays, native.narrowWeekdays);
    expect(funiDefault.firstDayOfWeekIndex, native.firstDayOfWeekIndex);
    for (final always24 in [false, true]) {
      expect(
        funiDefault.formatTimeOfDay(time, alwaysUse24HourFormat: always24),
        native.formatTimeOfDay(nativeTime, alwaysUse24HourFormat: always24),
      );
      expect(
        funiDefault.formatHour(time, alwaysUse24HourFormat: always24),
        native.formatHour(nativeTime, alwaysUse24HourFormat: always24),
      );
    }
    expect(funiDefault.formatMinute(time), native.formatMinute(nativeTime));
    expect(funiDefault.okButtonLabel, native.okButtonLabel);
    expect(funiDefault.cancelButtonLabel, native.cancelButtonLabel);
    expect(funiDefault.datePickerHelpText, native.datePickerHelpText);
    expect(funiDefault.unspecifiedDate, native.unspecifiedDate);
    expect(funiDefault.previousMonthTooltip, native.previousMonthTooltip);
    expect(funiDefault.nextMonthTooltip, native.nextMonthTooltip);
    expect(
      funiDefault.selectYearSemanticsLabel,
      native.selectYearSemanticsLabel,
    );
    expect(funiDefault.timePickerDialHelpText, native.timePickerDialHelpText);
    expect(funiDefault.timePickerInputHelpText, native.timePickerInputHelpText);
    expect(funiDefault.timePickerHourLabel, native.timePickerHourLabel);
    expect(funiDefault.timePickerMinuteLabel, native.timePickerMinuteLabel);
    expect(funiDefault.invalidTimeLabel, native.invalidTimeLabel);
    expect(
      funiDefault.anteMeridiemAbbreviation,
      native.anteMeridiemAbbreviation,
    );
    expect(
      funiDefault.postMeridiemAbbreviation,
      native.postMeridiemAbbreviation,
    );
  });

  test('DateUtils: Flutter\'s', () {
    const localizations = funi.DefaultMaterialLocalizations();
    const native = m.DefaultMaterialLocalizations();
    for (final (year, month) in [(2027, 7), (2028, 2), (2027, 2), (2026, 11)]) {
      expect(
        funi.DateUtils.getDaysInMonth(year, month),
        m.DateUtils.getDaysInMonth(year, month),
      );
      expect(
        funi.DateUtils.firstDayOffset(year, month, localizations),
        m.DateUtils.firstDayOffset(year, month, native),
      );
    }
    expect(
      funi.DateUtils.dateOnly(DateTime(2027, 7, 9, 13, 30)),
      DateTime(2027, 7, 9),
    );
    expect(funi.DateUtils.isSameDay(day, DateTime(2027, 7, 9, 23)), isTrue);
    expect(funi.DateUtils.isSameMonth(day, last), isFalse);
    expect(funi.DateUtils.monthDelta(first, last), 1);
    expect(
      funi.DateUtils.addMonthsToMonthDate(DateTime(2027, 12), 2),
      DateTime(2028, 2),
    );
    expect(funi.DateUtils.addDaysToDate(day, 30), DateTime(2027, 8, 8));
  });

  for (final locale in _locales) {
    final french = locale.languageCode == 'fr';
    testWidgets('DatePickerDialogBody: laid out as Flutter\'s, $locale', (
      tester,
    ) async {
      final finders = {
        'help': find.text(french ? 'Sélectionner une date' : 'Select date'),
        'headline': find.text(french ? 'ven. 9 juil.' : 'Fri, Jul 9'),
        'month': find.text(french ? 'juillet 2027' : 'July 2027'),
        for (final letter
            in french
                ? ['L', 'M', 'J', 'V', 'S', 'D']
                : ['S', 'M', 'T', 'W', 'F'])
          'weekday $letter': find.text(letter),
        for (var i = 1; i <= 31; i++) 'day $i': find.text('$i'),
        'cancel': find.text(french ? 'Annuler' : 'Cancel'),
        'ok': find.text('OK'),
        'drop': find.byIcon(m.Icons.arrow_drop_down),
        'previous': find.byIcon(m.Icons.chevron_left),
        'next': find.byIcon(m.Icons.chevron_right),
      };
      final surface = await _pumpNative(
        tester,
        m.DatePickerDialog(
          initialDate: day,
          firstDate: first,
          lastDate: last,
          currentDate: today,
        ),
        locale: m.Locale(locale.languageCode, locale.countryCode),
      );
      expect(
        surface.size,
        const m.Size(
          funi.DatePickerDialogBody.width,
          funi.DatePickerDialogBody.height,
        ),
      );
      final native = _places(tester, surface.topLeft, finders);
      final nativeButtons = _places(tester, surface.topLeft, {
        'text buttons': find.byType(m.TextButton),
        'icon buttons': find.ancestor(
          of: find.byIcon(m.Icons.chevron_left),
          matching: find.byType(m.IconButton),
        ),
      }, widths: true);

      DateTime? done = DateTime(2000);
      var calls = 0;
      await _pump(
        tester,
        funi.SizedBox(
          width: funi.DatePickerDialogBody.width,
          child: funi.DatePickerDialogBody(
            request: funi.DatePickerRequest(
              initialDate: day,
              firstDate: first,
              lastDate: last,
              currentDate: today,
            ),
            onDone: (value) {
              done = value;
              calls++;
            },
          ),
        ),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
      expect(_places(tester, m.Offset.zero, finders), native);
      expect(
        _places(tester, m.Offset.zero, {
          'text buttons': find.byType(m.TextButton),
          'icon buttons': find.ancestor(
            of: find.byIcon(m.Icons.chevron_left),
            matching: find.byType(m.IconButton),
          ),
        }, widths: true),
        nativeButtons,
      );

      // Its colors: the day selected, today, a day that cannot be picked.
      final scheme = m.Theme.of(tester.element(find.text('9'))).colorScheme;
      m.Color? colorOf(String text) => tester
          .widget<m.RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(m.RichText),
            ),
          )
          .text
          .style
          ?.color;
      expect(colorOf('9'), scheme.onPrimary);
      expect(colorOf('12'), scheme.primary);
      expect(colorOf('13'), scheme.onSurface);
      expect(
        colorOf('6')?.toARGB32(),
        scheme.onSurface.withValues(alpha: 0.38).toARGB32(),
      );
      // The circle of the day selected: 40, around its number.
      final circle = tester.getRect(
        find
            .ancestor(
              of: find.text('9'),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is m.DecoratedBox &&
                    (widget.decoration as m.BoxDecoration).color ==
                        scheme.primary,
              ),
            )
            .first,
      );
      expect(circle.size, const m.Size(40, 40));
      expect(circle.center, tester.getRect(find.text('9')).center);

      // A day that cannot be picked, then one that can.
      await tester.tap(find.text('6'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(finders['headline'], findsOneWidget);
      await tester.tap(find.text('14'));
      await tester.pumpAndSettle();
      expect(
        find.text(french ? 'mer. 14 juil.' : 'Wed, Jul 14'),
        findsOneWidget,
      );
      // The next month, the last: no further.
      await tester.tap(find.byIcon(m.Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text(french ? 'août 2027' : 'August 2027'), findsOneWidget);
      expect(
        tester
            .widget<m.IconButton>(
              find.ancestor(
                of: find.byIcon(m.Icons.chevron_right),
                matching: find.byType(m.IconButton),
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      expect(calls, 0);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(done, DateTime(2027, 8, 15));
      await tester.tap(find.text(french ? 'Annuler' : 'Cancel'));
      await tester.pumpAndSettle();
      expect(done, isNull);
      expect(calls, 2);
    });
  }

  testWidgets('DatePickerDialogBody: a birthday, the years where Flutter '
      'scrolls them', (tester) async {
    // No day yet, the last day today: the rows from 1900, the last full.
    final finders = {
      for (var year = 2008; year <= 2026; year++) '$year': find.text('$year'),
    };
    final surface = await _pumpNative(
      tester,
      m.DatePickerDialog(
        firstDate: DateTime(1900),
        lastDate: DateTime(2026, 12, 4),
        currentDate: DateTime(2026, 12, 4),
        initialCalendarMode: m.DatePickerMode.year,
      ),
    );
    final native = _places(tester, surface.topLeft, {
      ...finders,
      'up': find.byIcon(m.Icons.arrow_drop_down),
    });
    expect(native['2010'], isEmpty);
    expect(native['2011'], hasLength(1));
    // No day: no headline.
    expect(find.text('Date'), findsNothing);
    await _pump(
      tester,
      funi.SizedBox(
        width: funi.DatePickerDialogBody.width,
        child: funi.DatePickerDialogBody(
          request: funi.DatePickerRequest(
            firstDate: DateTime(1900),
            lastDate: DateTime(2026, 12, 4),
            currentDate: DateTime(2026, 12, 4),
            initialDatePickerMode: funi.DatePickerMode.year,
          ),
          onDone: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // Flutter turns its arrow down half a turn, funi draws the arrow up.
    expect(
      _places(tester, m.Offset.zero, {
        ...finders,
        'up': find.byIcon(m.Icons.arrow_drop_up),
      }),
      native,
    );
    expect(find.text('Date'), findsNothing);
    // The page after: none.
    expect(
      tester
          .widget<m.IconButton>(
            find.ancestor(
              of: find.byIcon(m.Icons.chevron_right),
              matching: find.byType(m.IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    // A page before: 18 years before.
    await tester.tap(find.byIcon(m.Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('1993'), findsOneWidget);
    expect(find.text('2010'), findsOneWidget);
    expect(find.text('2011'), findsNothing);
  });

  testWidgets('DatePickerDialogBody: the years, as Flutter\'s pills', (
    tester,
  ) async {
    final finders = {
      for (var year = 2014; year <= 2030; year++) '$year': find.text('$year'),
    };
    final surface = await _pumpNative(
      tester,
      m.DatePickerDialog(
        initialDate: day,
        firstDate: DateTime(1996),
        lastDate: DateTime(2030, 8, 15),
        currentDate: today,
        initialCalendarMode: m.DatePickerMode.year,
      ),
    );
    final native = _places(tester, surface.topLeft, finders);
    // Flutter scrolls its years, funi pages them from the first: the same
    // page here (1996 + 18).
    await _pump(
      tester,
      funi.SizedBox(
        width: funi.DatePickerDialogBody.width,
        child: funi.DatePickerDialogBody(
          request: funi.DatePickerRequest(
            initialDate: day,
            firstDate: DateTime(1996),
            lastDate: DateTime(2030, 8, 15),
            currentDate: today,
            initialDatePickerMode: funi.DatePickerMode.year,
          ),
          onDone: (_) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(_places(tester, m.Offset.zero, finders), native);
    expect(find.text('2031'), findsNothing);
    // The page before, a year of it: its month, the same day kept.
    await tester.tap(find.byIcon(m.Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('1996'), findsOneWidget);
    expect(find.text('2013'), findsOneWidget);
    expect(find.text('2014'), findsNothing);
    await tester.tap(find.text('2001'));
    await tester.pumpAndSettle();
    expect(find.text('July 2001'), findsOneWidget);
    expect(find.text('Fri, Jul 9'), findsOneWidget);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(find.text('Fri, Jul 20'), findsOneWidget);
  });

  for (final locale in _locales) {
    final french = locale.languageCode == 'fr';
    testWidgets('TimePickerDialogBody: laid out as Flutter\'s, $locale', (
      tester,
    ) async {
      final finders = {
        'help': find.text(french ? 'Saisir une heure' : 'Enter time'),
        'separator': find.text(':'),
        'hour': find.text(french ? 'Heure' : 'Hour'),
        'minute': find.text('Minute'),
        if (!french) ...{'am': find.text('AM'), 'pm': find.text('PM')},
        'cancel': find.text(french ? 'Annuler' : 'Cancel'),
        'ok': find.text('OK'),
      };
      final boxes = {
        'fields': find.byType(m.InputDecorator),
        'buttons': find.byType(m.TextButton),
      };
      final surface = await _pumpNative(
        tester,
        const m.TimePickerDialog(
          initialTime: m.TimeOfDay(hour: 15, minute: 5),
          initialEntryMode: m.TimePickerEntryMode.input,
        ),
        locale: m.Locale(locale.languageCode, locale.countryCode),
      );
      final native = _places(tester, surface.topLeft, finders);
      final nativeBoxes = _places(tester, surface.topLeft, boxes, widths: true);

      funi.TimeOfDay? done = const funi.TimeOfDay(hour: 0, minute: 0);
      var calls = 0;
      late double width;
      await _pump(
        tester,
        _Sized(
          (context) => width = funi.TimePickerDialogBody.widthOf(context),
          funi.TimePickerDialogBody(
            request: const funi.TimePickerRequest(
              initialTime: funi.TimeOfDay(hour: 15, minute: 5),
            ),
            onDone: (value) {
              done = value;
              calls++;
            },
          ),
        ),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
      expect(m.Size(width, funi.TimePickerDialogBody.height), surface.size);
      expect(_places(tester, m.Offset.zero, finders), native);
      expect(_places(tester, m.Offset.zero, boxes, widths: true), nativeBoxes);
      final fields = tester
          .widgetList<m.EditableText>(find.byType(m.EditableText))
          .toList();
      expect(
        [for (final field in fields) field.controller.text],
        [if (french) '15' else '3', '05'],
      );

      // Not a time: an error, nothing sent.
      await tester.enterText(find.byType(m.EditableText).first, '31');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(
        find.text(
          french ? 'Veuillez indiquer une heure valide' : 'Enter a valid time',
        ),
        findsOneWidget,
      );
      // Digits only, two at most; then a time.
      await tester.enterText(find.byType(m.EditableText).first, '0x9');
      await tester.pumpAndSettle();
      expect(fields.first.controller.text, '09');
      expect(finders['hour'], findsOneWidget);
      await tester.enterText(find.byType(m.EditableText).last, '40');
      if (!french) {
        await tester.tap(find.text('AM'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(done, const funi.TimeOfDay(hour: 9, minute: 40));
      await tester.tap(find.text(french ? 'Annuler' : 'Cancel'));
      await tester.pumpAndSettle();
      expect(done, isNull);
      expect(calls, 2);
    });
  }

  testWidgets('the icons of the pickers are Flutter\'s', (tester) async {
    await _pump(
      tester,
      const funi.Row(
        children: [
          funi.Icon(funi.Icons.chevron_left),
          funi.Icon(funi.Icons.access_time),
          funi.Icon(funi.Icons.arrow_drop_down),
        ],
      ),
    );
    expect(find.byIcon(m.Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(m.Icons.access_time), findsOneWidget);
    expect(find.byIcon(m.Icons.arrow_drop_down), findsOneWidget);
    expect(funi.Icons.chevron_left.codePoint, m.Icons.chevron_left.codePoint);
    expect(funi.Icons.access_time.codePoint, m.Icons.access_time.codePoint);
  });
}

/// [child] as wide as [width] says of its context.
class _Sized extends funi.StatelessWidget {
  const _Sized(this.width, this.child);

  final double Function(funi.BuildContext context) width;
  final funi.Widget child;

  @override
  funi.Widget build(funi.BuildContext context) =>
      funi.SizedBox(width: width(context), child: child);
}
