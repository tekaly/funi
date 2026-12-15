import 'package:flutter/widgets.dart'
    show Color, EditableText, Scrollable, Size, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_playground/funi_playground.dart';
import 'package:funi_playground/parity.dart';
import 'package:funi_playground_flutter_app/parity_texts.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// A phone: 390 x 844, at the url [path] (the hash on the web).
void _phone(WidgetTester tester, {String? path}) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  if (path != null) {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = path;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
  }
}

/// The Flutter color of a funi one.
Color _color(funi.Color color) => Color(color.toARGB32());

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

/// The Material text field labeled [label] (a type of material_ui, which
/// the app does not depend on).
Finder _field(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (widget) => '${widget.runtimeType}' == 'TextField',
  ),
);

void main() {
  // The font of the app, loaded once before the tests: a font file
  // arriving during a test changes its layout and leaves a frame
  // callback behind.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await funiUiFlutter.loadFonts(playgroundFonts);
  });

  testWidgets('home, a widget page, back', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const PlaygroundApp(
          settings: PlaygroundSettings(language: 'en'),
          renderer: 'Flutter',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('One app, two renderers'), findsOneWidget);
    expect(find.text('Rendered by Flutter'), findsOneWidget);
    expect(find.text('Theme: Baseline, Automatic'), findsOneWidget);
    // The list of the home is lazy: the tile is built once in view.
    await tester.scrollUntilVisible(
      find.text('ListTile'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Built in the cache area below the view: scrolled into it.
    await tester.ensureVisible(find.text('ListTile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ListTile'));
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('One app, two renderers'), findsOneWidget);
  });

  for (final demo in playgroundDemos) {
    testWidgets('the page of ${demo.id}, at its url', (tester) async {
      _phone(tester, path: '/widgets/${demo.id}');
      await tester.pumpWidget(
        funiUiFlutter.widget(
          const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
        ),
      );
      await tester.pump();
      // The title in the app bar, no layout error.
      expect(find.text(demo.title), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('parity mode: the boxes of the page printed once stable', (
    tester,
  ) async {
    _phone(tester, path: '/widgets/vector-shape');
    final lines = <String>[];
    await tester.pumpWidget(
      funiUiFlutter.widget(
        PlaygroundApp(
          // The stored settings are not read in this mode.
          store: _MemoryStore()..values['language'] = 'fr',
          parity: PlaygroundParity(
            output: lines.add,
            texts: flutterParityTexts,
          ),
        ),
      ),
    );
    await tester.pump();
    // Measured every 250 ms, printed after 4 measures alike.
    for (var index = 0; index < 6; index++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    final report = ParityReport.fromLine(lines.single)!;
    expect(report.route, '/widgets/vector-shape');
    expect(report.window, const funi.Size(390, 844));
    // Below the app bar.
    expect(report.origin.dy, greaterThan(50));
    final boxes = {for (final box in report.boxes) box.id: box};
    // English: the settings of the parity mode.
    expect(boxes.keys, containsAll(['page', 'description', 'Sizes/box']));
    expect(boxes['page']!.width, 390 - 32);
    final section = boxes['Sizes']!;
    final box = boxes['Sizes/box']!;
    expect(box.y, greaterThan(section.y));
    expect(box.width, section.width);
    // The texts of the page, in it: the title of a section in its
    // box; not the bar's (above the page).
    final texts = {for (final text in report.texts) text.id: text};
    final title = texts['${parityTextPrefix}Sizes']!;
    expect(title.y, greaterThanOrEqualTo(section.y));
    expect(title.y + title.height, lessThanOrEqualTo(box.y));
    expect(title.height, greaterThan(10));
    expect(report.texts.every((text) => text.y >= 0), isTrue);
    // Nothing more while nothing changes.
    await tester.pump(const Duration(seconds: 2));
    expect(lines, hasLength(1));
  });

  testWidgets('parity mode: the texts painted, not the measuring ones', (
    tester,
  ) async {
    _phone(tester, path: '/widgets/dropdown-menu');
    final lines = <String>[];
    await tester.pumpWidget(
      funiUiFlutter.widget(
        PlaygroundApp(
          parity: PlaygroundParity(
            output: lines.add,
            texts: flutterParityTexts,
          ),
        ),
      ),
    );
    await tester.pump();
    for (var index = 0; index < 6; index++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    final report = ParityReport.fromLine(lines.single)!;
    final ids = {for (final text in report.texts) text.id};
    // The label of a field, its helper (cut by an ellipsis, all its
    // characters).
    expect(
      ids,
      containsAll([
        '${parityTextPrefix}City',
        '${parityTextPrefix}As on the label of the garment',
      ]),
    );
    // Not the entries a DropdownMenu lays out to find its width.
    expect(ids, isNot(contains('${parityTextPrefix}Bordeaux')));
    expect(ids, isNot(contains('${parityTextPrefix}Extra large')));
  });

  testWidgets('the LayoutBuilder page: the card follows its room', (
    tester,
  ) async {
    // A desktop window: the card of the whole width puts its picture
    // beside its text, the one of the 260px box above it.
    _phone(tester, path: '/widgets/layout-builder');
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
      ),
    );
    await tester.pump();
    expect(find.textContaining('wide: side by side'), findsOneWidget);
    expect(
      find.text('260 px wide: the picture above the text'),
      findsOneWidget,
    );
    expect(find.textContaining('maxHeight: ∞'), findsOneWidget);
    // A phone: no room for both side by side.
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    await tester.pump();
    expect(find.textContaining('side by side'), findsNothing);
    expect(
      find.textContaining('wide: the picture above the text'),
      findsNWidgets(2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the registration form: its errors, then what is sent', (
    tester,
  ) async {
    _phone(tester, path: '/widgets/registration');
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
      ),
    );
    await tester.pump();
    Future<void> tap(Finder finder, {bool warnIfMissed = true}) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder, warnIfMissed: warnIfMissed);
      await tester.pumpAndSettle();
    }

    Future<void> enter(String label, String text) async {
      final field = _field(label);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, text);
      await tester.pumpAndSettle();
    }

    String textOf(String label) => tester
        .widget<EditableText>(
          find.descendant(
            of: _field(label),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;

    // Nothing answered: each required answer says so.
    await tap(find.text('Register'));
    expect(find.text('Some answers are missing or wrong'), findsOneWidget);
    // First and last name, email, phone, role.
    expect(find.text('Required'), findsNWidgets(5));
    expect(find.text('Choose an answer'), findsOneWidget);
    // The charter; no health consent without health data.
    expect(find.text('Please agree first'), findsOneWidget);

    await enter('First name', 'Ada');
    await enter('Last name', 'Lovelace');
    await enter('Email', 'ada');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await enter('Email', 'ada@example.com');
    await enter('Phone', '+44 20 7946 0000');
    await enter('City', 'London');
    // The date of birth: typed, then picked in Flutter's calendar from it.
    await enter('Date of birth', '1990-05-17');
    await tap(find.byTooltip('Pick the date'));
    expect(find.text('Thu, May 17'), findsOneWidget);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf('Date of birth'), '1990-05-20');
    // The dropdowns: Flutter's menu.
    await tap(find.text('Country'));
    await tap(find.text('United Kingdom').last);
    // Its hint takes no tap of its own: the field under it does.
    await tap(find.text('Choose a role'), warnIfMissed: false);
    await tap(find.text('Volunteer').last);
    expect(find.text('Required'), findsNothing);

    // The meals of the chosen days.
    expect(find.text('Choose your days first'), findsOneWidget);
    await tap(find.text('Saturday'));
    expect(find.text('Saturday lunch'), findsOneWidget);
    await tap(find.text('Saturday dinner'));
    // The arrival: the days chosen only, then a time typed.
    await tap(find.byTooltip('Pick the day'));
    expect(find.text('Arrival day'), findsOneWidget);
    expect(find.text('Sat, Jul 10'), findsOneWidget);
    expect(find.text('July 2027'), findsOneWidget);
    await tester.tap(find.text('9'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Sat, Jul 10'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf('Day'), 'Sat, Jul 10');
    await tap(find.byTooltip('Pick the time'));
    expect(find.text('Arrival time'), findsOneWidget);
    final timeFields = find.descendant(
      of: find.byWidgetPredicate(
        (widget) => '${widget.runtimeType}' == 'TimePickerDialog',
      ),
      matching: find.byType(EditableText),
    );
    await tester.enterText(timeFields.first, '7');
    await tester.enterText(timeFields.last, '45');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf('Time'), '7:45 PM');
    await tap(find.text('M'));
    // One answer, with a free one.
    expect(find.text('Which one?'), findsNothing);
    await tap(find.text('Another way'));
    expect(find.text('Choose an answer'), findsNothing);
    await enter('Which one?', 'On foot');
    // A number: a usual answer.
    expect(textOf('People coming with you'), '0');
    await tap(find.text('2'));
    expect(textOf('People coming with you'), '2');
    await enter('People coming with you', '12');
    expect(find.text('A number from 0 to 6'), findsOneWidget);
    await tap(find.text('3'));
    expect(find.text('A number from 0 to 6'), findsNothing);

    // Health data: its consent is asked.
    const healthConsent =
        'I agree that this health information is kept for the event';
    expect(find.text(healthConsent), findsNothing);
    await tap(find.text('Vegetarian'));
    expect(find.text(healthConsent), findsOneWidget);
    await tap(find.text('Register'));
    expect(find.text('Some answers are missing or wrong'), findsOneWidget);
    expect(find.text('Please agree first'), findsNWidgets(2));
    await tap(find.text(healthConsent));
    await tap(find.text('The bar'));
    await tap(find.text('Share my phone number with my team'));
    await tap(find.text('I have read and accept the volunteer charter'));
    expect(find.text('Please agree first'), findsNothing);

    await tap(find.text('Register'));
    expect(find.text('Some answers are missing or wrong'), findsNothing);
    expect(find.text('Registered, thank you Ada!'), findsOneWidget);
    for (final value in [
      'Ada Lovelace',
      'ada@example.com',
      '+44 20 7946 0000',
      'London, United Kingdom',
      '1990-05-20',
      'Sat, Jul 10, 7:45 PM',
      'Saturday dinner',
      'On foot',
      'Vegetarian',
      'The bar',
    ]) {
      expect(find.text(value), findsWidgets, reason: value);
    }
    // The role, in its field and in the recap.
    expect(find.text('Volunteer'), findsNWidgets(2));

    await tap(find.text('Reset'));
    expect(find.text('Registered, thank you Ada!'), findsNothing);
    expect(textOf('First name'), isEmpty);
    expect(textOf('People coming with you'), '0');
    expect(textOf('Date of birth'), isEmpty);
    expect(textOf('Day'), isEmpty);
    expect(textOf('Time'), isEmpty);
    expect(find.text('Choose a role'), findsOneWidget);
    expect(find.text('Choose your days first'), findsOneWidget);
    expect(find.text(healthConsent), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the registration form: the arrival follows the days', (
    tester,
  ) async {
    _phone(tester, path: '/widgets/registration');
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const PlaygroundApp(settings: PlaygroundSettings(language: 'fr')),
      ),
    );
    await tester.pump();
    Future<void> tap(Finder finder, {bool warnIfMissed = true}) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder, warnIfMissed: warnIfMissed);
      await tester.pumpAndSettle();
    }

    String textOf(String label) => tester
        .widget<EditableText>(
          find.descendant(
            of: _field(label),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;

    // No day chosen: the three days of the event, Friday first.
    await tap(find.byTooltip('Choisir le jour'));
    expect(find.text("Jour d'arrivée"), findsOneWidget);
    expect(find.text('ven. 9 juil.'), findsOneWidget);
    await tester.tap(find.text('11'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf('Jour'), 'dim. 11 juil.');
    // The time, in 24 hours.
    await tap(find.byTooltip("Choisir l'heure"));
    expect(find.text("Heure d'arrivée"), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(textOf('Heure'), '18:00');
    // Sunday chosen then removed: the arrival on it goes.
    await tap(find.text('Dimanche'));
    expect(textOf('Jour'), 'dim. 11 juil.');
    await tap(find.text('Dimanche'));
    expect(textOf('Jour'), isEmpty);
    expect(textOf('Heure'), '18:00');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the floating button of the Scaffold page', (tester) async {
    _phone(tester, path: '/widgets/scaffold');
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const PlaygroundApp(settings: PlaygroundSettings(language: 'en')),
      ),
    );
    await tester.pump();
    expect(find.text('Tap the round button'), findsOneWidget);
    await tester.tap(find.byTooltip('Add'));
    await tester.pump();
    expect(find.text('The button was tapped once'), findsOneWidget);
  });

  testWidgets('settings: dark, French, another preset, kept', (tester) async {
    _phone(tester, path: '/settings');
    final store = _MemoryStore();
    await tester.pumpWidget(
      funiUiFlutter.widget(
        PlaygroundApp(
          store: store,
          settings: const PlaygroundSettings(language: 'en'),
        ),
      ),
    );
    await tester.pump();
    Color? titleColor(String title) =>
        tester.widget<Text>(find.text(title)).style?.color;
    // The section titles: the primary color of the theme.
    expect(
      titleColor('Brightness'),
      _color(playgroundPreset('baseline').light.colorScheme.primary),
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      titleColor('Brightness'),
      _color(playgroundPreset('baseline').dark.colorScheme.primary),
    );
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text('Réglages'), findsWidgets);
    await tester.tap(find.text('Océan'));
    await tester.pumpAndSettle();
    expect(
      titleColor('Luminosité'),
      _color(playgroundPreset('ocean').dark.colorScheme.primary),
    );
    expect(store.values, {
      'themeMode': 'dark',
      'language': 'fr',
      'preset': 'ocean',
    });
  });
}
