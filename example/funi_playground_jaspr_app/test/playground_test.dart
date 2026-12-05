// jaspr_test's component tester: the VM only (run_ci also runs chrome).
@TestOn('vm')
library;

import 'package:funi_playground/funi_playground.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

/// The element of [attribute] [value] around [text] (jaspr_test does not
/// bubble the events).
Finder _around(Finder text, String attribute, String value) => find
    .ancestor(
      of: text,
      matching: find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?[attribute] == value,
      ),
    )
    .first;

/// The ink well around [text].
Finder _button(Finder text) => _around(text, 'role', 'button');

/// The elements of the style [property] [value].
Finder _styled(String property, String value) => find.byComponentPredicate(
  (component) =>
      component is DomComponent &&
      component.styles?.properties[property] == value,
);

class _MemoryStore implements PlaygroundSettingsStore {
  final values = <String, String>{};

  @override
  String? read(String key) => values[key];

  @override
  void write(String key, String? value) {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

void main() {
  testComponents('home, a widget page, back', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const PlaygroundApp(
          settings: PlaygroundSettings(language: 'en'),
          renderer: 'jaspr',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('One app, two renderers'), findsOneComponent);
    expect(find.text('Rendered by jaspr'), findsOneComponent);
    await tester.click(_button(find.text('ListTile')));
    expect(find.text('Inbox'), findsComponents);
    // The back button: its icon is labeled.
    await tester.click(
      _button(
        find.byComponentPredicate(
          (component) =>
              component is DomComponent &&
              component.attributes?['aria-label'] == 'Back',
        ),
      ),
    );
    expect(find.text('One app, two renderers'), findsOneComponent);
  });

  for (final demo in playgroundDemos) {
    testComponents('the page of ${demo.id}, at its url', (tester) async {
      tester.pumpComponent(
        funiUiJaspr.component(
          const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
          location: Uri.parse('/widgets/${demo.id}'),
        ),
      );
      await tester.pump();
      expect(find.text(demo.title), findsComponents);
    });
  }

  testComponents('the registration form: the pickers in a dialog', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
        location: Uri.parse('/widgets/registration'),
      ),
    );
    await tester.pump();
    Finder tooltip(String text) => find.byComponentPredicate(
      (component) =>
          component is DomComponent &&
          component.attributes?['aria-label'] == text,
    );
    Finder buttonOf(String text) =>
        find.ancestor(of: find.text(text), matching: find.tag('button'));
    Finder dialogText(String text) =>
        find.descendant(of: find.tag('dialog'), matching: find.text(text));

    expect(find.tag('dialog'), findsNothing);
    // Saturday chosen: the arrival on it (the VM writes the dates in US
    // English).
    await tester.click(
      find.ancestor(of: find.text('Saturday'), matching: find.tag('button')),
    );
    await tester.click(tooltip('Pick the day'));
    expect(find.tag('dialog'), findsOneComponent);
    expect(dialogText('Arrival day'), findsOneComponent);
    expect(dialogText('Sat, Jul 10'), findsOneComponent);
    expect(dialogText('July 2027'), findsOneComponent);
    await tester.click(buttonOf('OK'));
    expect(find.tag('dialog'), findsNothing);
    expect(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.tag == 'input' &&
            component.attributes?['value'] == 'Sat, Jul 10',
      ),
      findsOneComponent,
    );
    // The time: two fields, OK.
    await tester.click(tooltip('Pick the time'));
    expect(dialogText('Arrival time'), findsOneComponent);
    expect(
      find.descendant(of: find.tag('dialog'), matching: find.tag('input')),
      findsNComponents(2),
    );
    await tester.click(buttonOf('OK'));
    expect(find.tag('dialog'), findsNothing);
    // The date of birth: its years first.
    await tester.click(tooltip('Pick the date'));
    expect(dialogText('Date of birth'), findsOneComponent);
    expect(dialogText('${DateTime.now().year}'), findsOneComponent);
    await tester.click(buttonOf('Cancel'));
    expect(find.tag('dialog'), findsNothing);
  });

  testComponents('the floating button of the Scaffold page', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
        location: Uri.parse('/widgets/scaffold'),
      ),
    );
    await tester.pump();
    expect(find.text('Tap the round button'), findsOneComponent);
    await tester.click(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?['aria-label'] == 'Add',
      ),
    );
    expect(find.text('The button was tapped once'), findsOneComponent);
  });

  testComponents('settings: dark, French, another preset, kept', (
    tester,
  ) async {
    final store = _MemoryStore();
    tester.pumpComponent(
      funiUiJaspr.component(
        PlaygroundApp(
          store: store,
          settings: const PlaygroundSettings(language: 'en'),
        ),
        location: Uri.parse('/settings'),
      ),
    );
    await tester.pump();
    // The platform is light on the VM.
    expect(_styled('color-scheme', 'light'), findsOneComponent);
    await tester.click(_button(find.text('Dark')));
    expect(_styled('color-scheme', 'dark'), findsOneComponent);
    await tester.click(_button(find.text('Français')));
    expect(find.text('Luminosité'), findsOneComponent);
    await tester.click(_button(find.text('Océan')));
    expect(store.values, {
      'themeMode': 'dark',
      'language': 'fr',
      'preset': 'ocean',
    });
  });

  testComponents('its font: Poppins, a @font-face per woff2 subset', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
      ),
    );
    await tester.pump();
    // A rule per woff2 subset, at its asset key; no TTF (it is
    // Flutter's), no font host.
    final fontFaces = find.byComponentPredicate(
      (component) =>
          component is RawText &&
          component.text.contains('@font-face') &&
          component.text.contains(
            'url("packages/funi_demo_fonts/fonts/poppins/web/'
            'Poppins-SemiBold.latin.woff2") format("woff2"); '
            'font-weight: 600; font-style: normal; unicode-range: U+0000-00FF',
          ) &&
          component.text.contains('Poppins-Italic.latin.woff2') &&
          !component.text.contains('.ttf') &&
          !component.text.contains('https:'),
    );
    expect(fontFaces, findsOneComponent);
    expect(
      _styled(
        'font-family',
        '"Poppins", Roboto, system-ui, -apple-system, "Segoe UI", sans-serif',
      ),
      findsComponents,
    );
  });

  testComponents('the stored settings', (tester) async {
    final store = _MemoryStore()
      ..values.addAll({'language': 'fr', 'preset': 'forest'});
    tester.pumpComponent(
      funiUiJaspr.component(PlaygroundApp(store: store, renderer: 'jaspr')),
    );
    await tester.pump();
    expect(find.text('Une app, deux rendus'), findsOneComponent);
    expect(find.text('Thème : Forêt, Automatique'), findsOneComponent);
  });
}
