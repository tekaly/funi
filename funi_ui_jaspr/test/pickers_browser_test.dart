// The date and time pickers in a real page (`dart test -p chrome`): the
// dialogs funi draws in a modal `<dialog>`, at the geometry
// funi_ui_flutter's pickers_test checks against Flutter's own dialogs, and
// Material's strings and formats from the browser's Intl.
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

const _locales = [funi.Locale('en', 'US'), funi.Locale('fr')];

funi.Widget _app(
  funi.Widget home, {
  funi.Locale locale = const funi.Locale('en', 'US'),
  List<funi.Locale> supportedLocales = _locales,
}) => funi.MaterialApp(
  locale: locale,
  supportedLocales: supportedLocales,
  localizationsDelegates: funi.GlobalMaterialLocalizations.delegates,
  home: home,
);

/// A button showing a picker.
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

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 400));

web.HTMLDialogElement? _dialogOrNull() =>
    web.document.querySelector('dialog.funi-modal') as web.HTMLDialogElement?;

web.HTMLDialogElement _dialog() => _dialogOrNull()!;

List<web.HTMLElement> _all(String selector, [web.Element? root]) {
  final nodes = root == null
      ? web.document.querySelectorAll(selector)
      : root.querySelectorAll(selector);
  return [
    for (var i = 0; i < nodes.length; i++) nodes.item(i)! as web.HTMLElement,
  ];
}

/// The texts being [text], in the dialog when there is one.
List<web.HTMLElement> _texts(String text) => [
  for (final element in _all('.funi-text', _dialogOrNull()))
    if (element.textContent == text) element,
];

web.HTMLElement _text(String text) => _texts(text).single;

/// The button of the page behind the dialogs.
web.HTMLElement _opener() => _all('.funi-button').first;

double _round(num value) => (value * 10).round() / 10;

/// Where [element] is in the dialog: left, top, width, height.
List<double> _place(web.Element element) {
  final rect = element.getBoundingClientRect();
  final dialog = _dialog().getBoundingClientRect();
  return [
    _round(rect.left - dialog.left),
    _round(rect.top - dialog.top),
    _round(rect.width),
    _round(rect.height),
  ];
}

/// The left, top and height of [element] in the dialog.
List<double> _start(web.Element element) {
  final place = _place(element);
  return [place[0], place[1], place[3]];
}

/// The center of [element] in the dialog, to half a pixel (a text is not
/// a whole number of pixels wide).
List<double> _center(web.Element element) {
  final rect = element.getBoundingClientRect();
  final dialog = _dialog().getBoundingClientRect();
  double half(double value) => (value * 2).round() / 2;
  return [
    half(rect.left + rect.width / 2 - dialog.left),
    half(rect.top + rect.height / 2 - dialog.top),
  ];
}

String _computed(web.Element element, String property, [String? pseudo]) =>
    web.window.getComputedStyle(element, pseudo).getPropertyValue(property);

/// What a browser says of [color].
String _css(funi.Color color) => color.alpha == 255
    ? 'rgb(${color.red}, ${color.green}, ${color.blue})'
    : 'rgba(${color.red}, ${color.green}, ${color.blue}, '
          '${_trim(color.alpha / 255)})';

String _trim(double opacity) {
  final text = opacity.toStringAsFixed(2);
  return text.endsWith('0') ? text.substring(0, text.length - 1) : text;
}

/// [element] or the first box around it [test] accepts.
web.HTMLElement _around(
  web.HTMLElement element,
  bool Function(web.HTMLElement element) test,
) {
  web.Element? current = element;
  while (current != null) {
    if (test(current as web.HTMLElement)) {
      return current;
    }
    current = current.parentElement;
  }
  throw StateError('no such box around ${element.textContent}');
}

void _type(web.HTMLInputElement input, String text) {
  input.value = text;
  input.dispatchEvent(web.Event('input', web.EventInit(bubbles: true)));
}

final _scheme = funi.ThemeData().colorScheme;

void main() {
  final day = DateTime(2027, 7, 9);
  final first = DateTime(2027, 7, 7);
  final last = DateTime(2027, 8, 15);
  final today = DateTime(2027, 7, 12);

  for (final locale in _locales) {
    final french = locale.languageCode == 'fr';
    testClient('showDatePicker: a modal dialog, Flutter\'s calendar, $locale', (
      tester,
    ) async {
      final results = <DateTime?>[];
      tester.pumpComponent(
        funiUiJaspr.component(
          _app(
            _Opener(
              (context) async => results.add(
                await funi.showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: first,
                  lastDate: last,
                  currentDate: today,
                ),
              ),
            ),
            locale: locale,
          ),
        ),
      );
      await _settle();
      expect(_dialogOrNull(), isNull);
      // Another suite of the run (another frame of the page) may take the
      // focus of this one: Chrome then forgets what was focused here.
      var focusTaken = false;
      _opener().addEventListener(
        'blur',
        ((web.FocusEvent event) {
          focusTaken = focusTaken || event.relatedTarget == null;
        }).toJS,
      );
      _opener().focus();
      _opener().click();
      await _settle();

      // Over the page, in its middle: Material 3's dialog surface.
      final dialog = _dialog();
      expect(dialog.open, isTrue);
      expect(dialog.matches(':modal'), isTrue);
      final rect = dialog.getBoundingClientRect();
      expect([rect.width, rect.height], [360, 568]);
      expect(_round(rect.left), _round((web.window.innerWidth - 360) / 2));
      expect(_round(rect.top), _round((web.window.innerHeight - 568) / 2));
      expect(
        _computed(dialog, 'background-color'),
        _css(_scheme.surfaceContainerHigh),
      );
      expect(_computed(dialog, 'border-radius'), '28px');
      expect(_computed(dialog, 'box-shadow'), isNot('none'));
      expect(
        _computed(dialog, 'background-color', '::backdrop'),
        'rgba(0, 0, 0, 0.54)',
      );
      // The focus is on the dialog, not on a button of it (no overlay).
      expect(web.document.activeElement, dialog);

      // Flutter's layout (funi_ui_flutter pickers_test).
      expect(_start(_text(french ? 'Sélectionner une date' : 'Select date')), [
        24,
        16,
        20,
      ]);
      final headline = _text(french ? 'ven. 9 juil.' : 'Fri, Jul 9');
      expect(_start(headline), [24, 64, 40]);
      expect(_computed(headline, 'font-size'), '32px');
      final month = _text(french ? 'juillet 2027' : 'July 2027');
      expect(_start(month), [24, 136, 20]);
      expect(
        _computed(month, 'color'),
        _css(_scheme.onSurface.withValues(alpha: 0.6)),
      );
      // The buttons of the months: 40 in a target of 48.
      final previous = _all(
        '[aria-label="${french ? 'Mois précédent' : 'Previous month'}"]',
        dialog,
      ).single;
      final next = _all(
        '[aria-label="${french ? 'Mois suivant' : 'Next month'}"]',
        dialog,
      ).single;
      expect(_place(previous), [264, 126, 40, 40]);
      expect(_place(next), [312, 126, 40, 40]);
      expect((previous as web.HTMLButtonElement).disabled, isTrue);
      expect((next as web.HTMLButtonElement).disabled, isFalse);
      // The letters of the days, the week of the locale.
      final letters = french ? 'LMMJVSD' : 'SMTWTFS';
      final headers = [
        for (final element in _all('.funi-text', dialog))
          if (_place(element)[1] == 184) element,
      ];
      expect(
        [for (final header in headers) header.textContent].join(),
        letters,
      );
      expect(
        [for (final header in headers) _center(header)],
        [
          for (var i = 0; i < 7; i++) [36.0 + 48 * i, 196.0],
        ],
      );
      // The days: rows of 48 from 220, the first under its day (a
      // Thursday).
      final column = french ? 3 : 4;
      for (var number = 1; number <= 31; number++) {
        final index = column + number - 1;
        expect(_center(_text('$number')), [
          36.0 + 48 * (index % 7),
          244.0 + 48 * (index ~/ 7),
        ], reason: 'day $number');
      }
      expect(_text('1').getBoundingClientRect().height, 24);
      expect(_computed(_text('9'), 'color'), _css(_scheme.onPrimary));
      expect(_computed(_text('12'), 'color'), _css(_scheme.primary));
      expect(_computed(_text('13'), 'color'), _css(_scheme.onSurface));
      expect(
        _computed(_text('6'), 'color'),
        _css(_scheme.onSurface.withValues(alpha: 0.38)),
      );
      // The day selected: a disc of 40 around its number; today: a ring.
      final disc = _around(
        _text('9'),
        (element) =>
            _computed(element, 'background-color') == _css(_scheme.primary),
      );
      expect(_place(disc).sublist(2), [40, 40]);
      expect(_center(disc), _center(_text('9')));
      expect(_computed(disc, 'border-top-left-radius'), '20px');
      final ring = _around(
        _text('12'),
        (element) => _computed(element, 'border-top-width') == '1px',
      );
      expect(_place(ring).sublist(2), [40, 40]);
      expect(_computed(ring, 'border-top-color'), _css(_scheme.primary));
      // Its buttons: 40 high in a row of 52, 8 from the edges.
      final ok = _around(_text('OK'), (element) => element.tagName == 'BUTTON');
      final cancel = _around(
        _text(french ? 'Annuler' : 'Cancel'),
        (element) => element.tagName == 'BUTTON',
      );
      expect(_place(ok), [288, 522, 64, 40]);
      final cancelPlace = _place(cancel);
      expect(_round(cancelPlace[0] + cancelPlace[2]), 280);
      expect([cancelPlace[1], cancelPlace[3]], [522, 40]);

      // A day that cannot be picked, then one that can.
      _text('6').click();
      await _settle();
      expect(_texts(french ? 'ven. 9 juil.' : 'Fri, Jul 9'), hasLength(1));
      _text('14').click();
      await _settle();
      expect(_texts(french ? 'mer. 14 juil.' : 'Wed, Jul 14'), hasLength(1));
      // The next month, the last: no further.
      next.click();
      await _settle();
      expect(_texts(french ? 'août 2027' : 'August 2027'), hasLength(1));
      expect(next.disabled, isTrue);
      expect(previous.disabled, isFalse);
      // After the last day (the 15th): shown, not picked.
      expect(
        _computed(_text('16'), 'color'),
        _css(_scheme.onSurface.withValues(alpha: 0.38)),
      );
      _text('15').click();
      await _settle();
      _text('16').click();
      await _settle();
      expect(results, isEmpty);
      var closed = false;
      dialog.addEventListener('close', ((web.Event _) => closed = true).toJS);
      _text('OK').click();
      await _settle();
      expect(results, [DateTime(2027, 8, 15)]);
      expect(_dialogOrNull(), isNull);
      // Closed, not only removed: the focus is back where it was.
      expect(closed, isTrue);
      if (!focusTaken) {
        expect(web.document.activeElement, _opener());
      }

      // Escape (a `cancel` event), a click outside, Cancel: null.
      _opener().click();
      await _settle();
      _dialog().dispatchEvent(
        web.Event('cancel', web.EventInit(cancelable: true)),
      );
      await _settle();
      expect(_dialogOrNull(), isNull);
      _opener().click();
      await _settle();
      // Inside: nothing.
      _text(french ? 'ven. 9 juil.' : 'Fri, Jul 9').click();
      await _settle();
      expect(_dialogOrNull(), isNotNull);
      _dialog().click();
      await _settle();
      expect(_dialogOrNull(), isNull);
      _opener().click();
      await _settle();
      _text(french ? 'Annuler' : 'Cancel').click();
      await _settle();
      expect(_dialogOrNull(), isNull);
      expect(results, [DateTime(2027, 8, 15), null, null, null]);
    });
  }

  testClient('showDatePicker: the years, a page of 18; its texts', (
    tester,
  ) async {
    final results = <DateTime?>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          _Opener(
            (context) async => results.add(
              await funi.showDatePicker(
                context: context,
                initialDate: day,
                firstDate: DateTime(1996),
                lastDate: DateTime(2030, 8, 15),
                currentDate: DateTime(2026, 12, 4),
                helpText: 'Arrival',
                cancelText: 'Back',
                confirmText: 'Pick',
                barrierDismissible: false,
                initialDatePickerMode: funi.DatePickerMode.year,
              ),
            ),
          ),
        ),
      ),
    );
    await _settle();
    _opener().click();
    await _settle();
    final dialog = _dialog();
    expect(_texts('Arrival'), hasLength(1));
    expect(_texts('Back'), hasLength(1));
    expect(_texts('Pick'), hasLength(1));
    // The page of the year selected: 2014 to 2030 (the last), pills of
    // 72x36 in cells of 104x52 from (16, 180), as Flutter's.
    expect(_texts('2013'), isEmpty);
    expect(_texts('2031'), isEmpty);
    for (var year = 2014; year <= 2030; year++) {
      final index = year - 2014;
      final pill = _around(
        _text('$year'),
        (element) => _computed(element, 'border-top-left-radius') == '18px',
      );
      expect(_place(pill), [
        32.0 + 112 * (index % 3),
        188.0 + 52 * (index ~/ 3),
        72,
        36,
      ], reason: '$year');
      expect(_center(_text('$year')), _center(pill), reason: '$year');
    }
    expect(_computed(_text('2027'), 'color'), _css(_scheme.onPrimary));
    expect(_computed(_text('2026'), 'color'), _css(_scheme.primary));
    expect(_computed(_text('2028'), 'color'), _css(_scheme.onSurfaceVariant));
    expect(_text('2014').getBoundingClientRect().height, 24);
    // The lines: under the header, above and under the years (Flutter's
    // dividers), the width of the dialog.
    final lines = [
      for (final element in _all('div', dialog))
        if (_computed(element, 'background-color') ==
                _css(_scheme.outlineVariant) &&
            element.getBoundingClientRect().height == 1)
          _place(element),
    ];
    expect(lines, hasLength(3));
    expect([for (final line in lines) line[2]], [360, 360, 360]);
    // Flutter paints its lines across a pixel boundary: 119.5 to 120.5.
    expect(lines[0][1], closeTo(119.5, 0.6));
    expect(lines[1][1], closeTo(179.5, 0.6));
    expect(lines[2][1], closeTo(499.5, 0.6));
    // The arrow of the month: up on the years.
    expect(
      _all('svg', dialog).any(
        (svg) => (svg.innerHTML as JSString).toDart.contains('m7 14 5-5 5 5z'),
      ),
      isTrue,
    );
    // Not dismissed by a click outside.
    dialog.click();
    await _settle();
    expect(_dialogOrNull(), isNotNull);
    expect(results, isEmpty);
    // The page before, a year of it: its month, the day kept.
    _all('[aria-label="Previous month"]', dialog).single.click();
    await _settle();
    expect(_texts('1996'), hasLength(1));
    expect(_texts('2013'), hasLength(1));
    expect(_texts('2014'), isEmpty);
    expect(
      (_all('[aria-label="Previous month"]', dialog).single
              as web.HTMLButtonElement)
          .disabled,
      isTrue,
    );
    _text('2001').click();
    await _settle();
    expect(_texts('July 2001'), hasLength(1));
    expect(_texts('Fri, Jul 9'), hasLength(1));
    _text('20').click();
    await _settle();
    expect(_texts('Fri, Jul 20'), hasLength(1));
    // Back to the years by the month: the year of the day selected.
    _text('July 2001').click();
    await _settle();
    expect(_computed(_text('2001'), 'color'), _css(_scheme.onPrimary));
    _text('2001').click();
    await _settle();
    _text('Pick').click();
    await _settle();
    expect(results, [DateTime(2001, 7, 20)]);
  });

  for (final locale in _locales) {
    final french = locale.languageCode == 'fr';
    testClient('showTimePicker: two fields, Flutter\'s input mode, $locale', (
      tester,
    ) async {
      final results = <funi.TimeOfDay?>[];
      tester.pumpComponent(
        funiUiJaspr.component(
          _app(
            _Opener(
              (context) async => results.add(
                await funi.showTimePicker(
                  context: context,
                  initialTime: const funi.TimeOfDay(hour: 15, minute: 5),
                ),
              ),
            ),
            locale: locale,
          ),
        ),
      );
      await _settle();
      _opener().click();
      await _settle();
      final dialog = _dialog();
      expect(dialog.matches(':modal'), isTrue);
      final rect = dialog.getBoundingClientRect();
      // A locale of 24 hours has no AM and PM: narrower.
      final width = french ? 296.0 : 328.0;
      final field = french ? 112.0 : 96.0;
      expect([rect.width, rect.height], [width, 264]);
      expect(_start(_text(french ? 'Saisir une heure' : 'Enter time')), [
        24,
        24,
        20,
      ]);
      final boxes = _all('.funi-field-box', dialog);
      expect(
        [for (final box in boxes) _place(box)],
        [
          [24, 64, field, 72],
          [24 + field + 24, 64, field, 72],
        ],
      );
      for (final box in boxes) {
        expect(
          _computed(box, 'background-color'),
          _css(_scheme.surfaceContainerHighest),
        );
        expect(_computed(box, 'border-top-left-radius'), '8px');
      }
      final inputs = [
        for (final input in _all('input', dialog))
          input as web.HTMLInputElement,
      ];
      expect(
        [for (final input in inputs) input.value],
        [if (french) '15' else '3', '05'],
      );
      // The hour has the focus; a number keyboard on a phone.
      expect(web.document.activeElement, inputs.first);
      for (final input in inputs) {
        expect(input.inputMode, 'numeric');
        expect(_computed(input, 'text-align'), 'center');
        expect(_computed(input, 'font-size'), '45px');
        expect(_round(input.getBoundingClientRect().height), 52);
        expect(_center(input)[1], 100, reason: 'in the middle of its field');
      }
      final separator = _text(':');
      expect(_center(separator), [24 + field + 12, 100]);
      expect(_computed(separator, 'font-size'), '57px');
      expect(_start(_text(french ? 'Heure' : 'Hour')), [24, 146, 16]);
      expect(_start(_text('Minute')), [24 + field + 24, 146, 16]);
      final ok = _around(_text('OK'), (element) => element.tagName == 'BUTTON');
      expect(_place(ok), [width - 88, 196, 64, 40]);

      if (!french) {
        // AM and PM: two halves of an outlined box of 52x72.
        final am = _text('AM');
        final pm = _text('PM');
        expect(_center(am), [278, 82]);
        expect(_center(pm), [278, 118]);
        final box = _around(
          am,
          (element) => _computed(element, 'border-top-width') == '1px',
        );
        expect(_place(box), [252, 64, 52, 72]);
        expect(_computed(box, 'border-top-color'), _css(_scheme.outline));
        expect(_computed(box, 'border-top-left-radius'), '8px');
        expect(_computed(pm, 'color'), _css(_scheme.onTertiaryContainer));
        expect(_computed(am, 'color'), _css(_scheme.onSurfaceVariant));
        expect(
          _around(
            pm,
            (element) =>
                _computed(element, 'background-color') ==
                _css(_scheme.tertiaryContainer),
          ),
          isNotNull,
        );
      } else {
        expect(_texts('AM'), isEmpty);
      }

      // Not a time: an error in place of the labels, nothing sent.
      _type(inputs.first, '31');
      _text('OK').click();
      await _settle();
      expect(results, isEmpty);
      final error = _text(
        french ? 'Veuillez indiquer une heure valide' : 'Enter a valid time',
      );
      expect(_start(error), [24, 146, 16]);
      expect(_computed(error, 'color'), _css(_scheme.error));
      expect(_texts('Minute'), isEmpty);
      // Digits only, two at most.
      _type(inputs.first, '0x9');
      await _settle();
      expect(inputs.first.value, '09');
      expect(_texts('Minute'), hasLength(1));
      _type(inputs.last, '407');
      await _settle();
      expect(inputs.last.value, '40');
      if (!french) {
        _text('AM').click();
        await _settle();
        expect(
          _computed(_text('AM'), 'color'),
          _css(_scheme.onTertiaryContainer),
        );
      }
      // Enter in a field: OK.
      inputs.last.dispatchEvent(
        web.KeyboardEvent(
          'keydown',
          web.KeyboardEventInit(key: 'Enter', bubbles: true),
        ),
      );
      await _settle();
      expect(results, [const funi.TimeOfDay(hour: 9, minute: 40)]);
      expect(_dialogOrNull(), isNull);

      // Escape: null.
      _opener().click();
      await _settle();
      _dialog().dispatchEvent(
        web.Event('cancel', web.EventInit(cancelable: true)),
      );
      await _settle();
      expect(_dialogOrNull(), isNull);
      expect(results, [const funi.TimeOfDay(hour: 9, minute: 40), null]);
    });
  }

  testClient('two pickers: the last on top, each its result', (tester) async {
    final results = <Object?>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          _Opener((context) async {
            final date = funi.showDatePicker(
              context: context,
              initialDate: day,
              firstDate: first,
              lastDate: last,
            );
            final time = funi.showTimePicker(
              context: context,
              initialTime: const funi.TimeOfDay(hour: 8, minute: 30),
            );
            results
              ..add(await time)
              ..add(await date);
          }),
        ),
      ),
    );
    await _settle();
    _opener().click();
    await _settle();
    final dialogs = _all('dialog.funi-modal');
    expect(dialogs, hasLength(2));
    expect(_all('input', dialogs.last), hasLength(2));
    // The time picker is on top: its OK, then the one of the date picker.
    final okTime = [
      for (final element in _all('.funi-text', dialogs.last))
        if (element.textContent == 'OK') element,
    ].single;
    okTime.click();
    await _settle();
    expect(_all('dialog.funi-modal'), hasLength(1));
    _text('OK').click();
    await _settle();
    expect(_all('dialog.funi-modal'), isEmpty);
    expect(results, [const funi.TimeOfDay(hour: 8, minute: 30), day]);
  });

  testClient('MaterialLocalizations.of: the formats of the browser', (
    tester,
  ) async {
    const time = funi.TimeOfDay(hour: 15, minute: 5);
    Future<(funi.MaterialLocalizations, String)> of(funi.Locale locale) async {
      late funi.MaterialLocalizations localizations;
      late String formatted;
      // jaspr 0.24.0-beta.3 refuses a second root: the first one unmounted.
      tester.binding.detachRootComponent();
      tester.pumpComponent(
        funiUiJaspr.component(
          _app(
            _Formats((context) {
              localizations = funi.MaterialLocalizations.of(context);
              formatted = time.format(context);
            }),
            locale: locale,
            supportedLocales: [locale],
          ),
        ),
      );
      await _settle();
      return (localizations, formatted);
    }

    // What Flutter's GlobalMaterialLocalizations give.
    var (l, formatted) = await of(const funi.Locale('en', 'US'));
    expect(formatted, '3:05 PM');
    expect(l.formatTimeOfDay(time, alwaysUse24HourFormat: true), '15:05');
    expect(l.timeOfDayFormat(), funi.TimeOfDayFormat.h_colon_mm_space_a);
    expect(l.formatCompactDate(day), '7/9/2027');
    expect(l.formatShortDate(day), 'Jul 9, 2027');
    expect(l.formatMediumDate(day), 'Fri, Jul 9');
    expect(l.formatFullDate(day), 'Friday, July 9, 2027');
    expect(l.formatMonthYear(day), 'July 2027');
    expect(l.formatShortMonthDay(day), 'Jul 9');
    expect(l.formatYear(day), '2027');
    expect(l.formatDecimal(1234567), '1,234,567');
    expect(l.narrowWeekdays.join(), 'SMTWTFS');
    expect(l.firstDayOfWeekIndex, 0);
    expect(l.anteMeridiemAbbreviation, 'AM');
    expect(l.postMeridiemAbbreviation, 'PM');
    expect(l.datePickerHelpText, 'Select date');
    expect(l.okButtonLabel, 'OK');

    (l, formatted) = await of(const funi.Locale('fr'));
    expect(formatted, '15:05');
    expect(l.timeOfDayFormat(), funi.TimeOfDayFormat.HH_colon_mm);
    expect(l.formatCompactDate(day), '09/07/2027');
    expect(l.formatShortDate(day), '9 juil. 2027');
    expect(l.formatMediumDate(day), 'ven. 9 juil.');
    expect(l.formatFullDate(day), 'vendredi 9 juillet 2027');
    expect(l.formatMonthYear(day), 'juillet 2027');
    expect(l.narrowWeekdays.join(), 'DLMMJVS');
    expect(l.firstDayOfWeekIndex, 1);
    expect(l.datePickerHelpText, 'Sélectionner une date');
    expect(l.cancelButtonLabel, 'Annuler');
    expect(l.timePickerInputHelpText, 'Saisir une heure');
    expect(l.invalidTimeLabel, 'Veuillez indiquer une heure valide');
    // The last day of a year, whatever the time zone of the browser.
    expect(
      l.formatFullDate(DateTime(2027, 12, 31)),
      'vendredi 31 décembre 2027',
    );
    expect(l.formatFullDate(DateTime(2028)), 'samedi 1 janvier 2028');

    // The other languages of its table, the way each writes a time.
    for (final (code, help, format, firstDay) in const [
      ('es', 'Seleccionar fecha', funi.TimeOfDayFormat.H_colon_mm, 1),
      ('de', 'Datum auswählen', funi.TimeOfDayFormat.HH_colon_mm, 1),
      ('it', 'Seleziona data', funi.TimeOfDayFormat.HH_colon_mm, 1),
      ('pt', 'Selecione a data', funi.TimeOfDayFormat.HH_colon_mm, 0),
      ('nl', 'Datum selecteren', funi.TimeOfDayFormat.HH_colon_mm, 1),
    ]) {
      (l, formatted) = await of(funi.Locale(code));
      expect(l.datePickerHelpText, help);
      expect(l.timeOfDayFormat(), format, reason: code);
      expect(l.firstDayOfWeekIndex, firstDay, reason: code);
      expect(formatted, '15:05', reason: code);
    }
    (l, formatted) = await of(const funi.Locale('fr', 'CA'));
    expect(l.timeOfDayFormat(), funi.TimeOfDayFormat.frenchCanadian);
    expect(formatted, '15 h 05');
    expect(l.firstDayOfWeekIndex, 0);
    expect(l.datePickerHelpText, 'Sélectionner une date');
    // A language without strings of its own: English, its own formats.
    (l, formatted) = await of(const funi.Locale('sv'));
    expect(l.datePickerHelpText, 'Select date');
    expect(l.formatMonthYear(day), 'juli 2027');
    expect(l.firstDayOfWeekIndex, 1);
    expect(formatted, '15:05');
  });
}
