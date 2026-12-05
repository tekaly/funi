// The date and time pickers on the VM (a test, a server render): the
// dialog is an open `<dialog>` in the page, Material's strings are the
// language's, the dates US English (no Intl there). The real thing:
// pickers_browser_test.
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

class _Opener extends funi.StatelessWidget {
  const _Opener(this.open);

  final Future<void> Function(funi.BuildContext context) open;

  @override
  funi.Widget build(funi.BuildContext context) => funi.TextButton(
    onPressed: () => open(context),
    child: const funi.Text('Open'),
  );
}

funi.Widget _app(funi.Widget home, {funi.Locale? locale}) => funi.MaterialApp(
  locale: locale,
  supportedLocales: const [funi.Locale('en', 'US'), funi.Locale('fr')],
  localizationsDelegates: funi.GlobalMaterialLocalizations.delegates,
  home: home,
);

/// The button around [text].
Finder _button(String text) =>
    find.ancestor(of: find.text(text), matching: find.tag('button'));

/// The ink well around [text].
Finder _ink(String text) => find
    .ancestor(
      of: find.text(text),
      matching: find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            (component.classes ?? '').split(' ').contains('funi-ink'),
      ),
    )
    .first;

void main() {
  final day = DateTime(2027, 7, 9);

  testComponents('showDatePicker: an open dialog, the day picked', (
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
                firstDate: DateTime(2027, 7, 7),
                lastDate: DateTime(2027, 8, 15),
              ),
            ),
          ),
          locale: const funi.Locale('fr'),
        ),
      ),
    );
    await tester.pump();
    expect(find.tag('dialog'), findsNothing);
    await tester.click(find.tag('button'));
    final dialog = find.tag('dialog');
    expect(dialog, findsOneComponent);
    final component = dialog.evaluate().single.component as DomComponent;
    expect(component.classes, 'funi-modal');
    expect(component.attributes, containsPair('open', ''));
    expect(
      component.styles?.properties['width'],
      'min(360px, calc(100vw - 32px))',
    );
    // The strings of the language, the dates of the VM.
    expect(find.text('Sélectionner une date'), findsOneComponent);
    expect(find.text('Fri, Jul 9'), findsOneComponent);
    expect(find.text('July 2027'), findsOneComponent);
    await tester.click(_ink('14'));
    expect(find.text('Wed, Jul 14'), findsOneComponent);
    await tester.click(_button('OK'));
    expect(find.tag('dialog'), findsNothing);
    expect(results, [DateTime(2027, 7, 14)]);

    // Dismissed (Escape in a browser): null.
    await tester.click(find.tag('button'));
    expect(find.tag('dialog'), findsOneComponent);
    tester.dispatchEvent(find.tag('dialog'), 'cancel');
    await tester.pump();
    expect(find.tag('dialog'), findsNothing);
    expect(results, [DateTime(2027, 7, 14), null]);
  });

  testComponents('showTimePicker: an open dialog, the time picked', (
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
                helpText: 'Arrival time',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.click(find.tag('button'));
    final dialog = find.tag('dialog');
    expect(dialog, findsOneComponent);
    expect(
      (dialog.evaluate().single.component as DomComponent)
          .styles
          ?.properties['width'],
      'min(328px, calc(100vw - 32px))',
    );
    expect(find.text('Arrival time'), findsOneComponent);
    expect(find.text('Hour'), findsOneComponent);
    expect(find.tag('input'), findsNComponents(2));
    await tester.click(_ink('AM'));
    await tester.click(_button('OK'));
    expect(find.tag('dialog'), findsNothing);
    expect(results, [const funi.TimeOfDay(hour: 3, minute: 5)]);
  });

  testComponents('MaterialLocalizations.of, TimeOfDay.format on the VM', (
    tester,
  ) async {
    late funi.MaterialLocalizations localizations;
    late String formatted;
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.Builder(
            builder: (context) {
              localizations = funi.MaterialLocalizations.of(context);
              formatted = const funi.TimeOfDay(
                hour: 15,
                minute: 5,
              ).format(context);
              return const funi.SizedBox();
            },
          ),
          locale: const funi.Locale('fr'),
        ),
      ),
    );
    await tester.pump();
    expect(localizations.cancelButtonLabel, 'Annuler');
    expect(localizations.timePickerHourLabel, 'Heure');
    expect(localizations.formatMediumDate(day), 'Fri, Jul 9');
    expect(formatted, '3:05 PM');
  });
}
