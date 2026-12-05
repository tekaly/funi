---
name: funi-ui-flutter-test
description: >-
  Use when writing or fixing widget tests of a funi_ui app or widget with
  flutter_test through package:funi_ui_flutter: pumpWidget of
  funiUiFlutter.widget, finders on the native widgets (find.text,
  find.byIcon and find.byType with package:material_ui), entering text,
  the window size, the dark mode and the locale of the test device,
  funiUiFlutter.loadFonts in setUpAll, lazy lists (scrollUntilVisible),
  MaterialApp.router apps (the system back button, a url opened, a tap on
  a Link), pickers, a hot reload (reassembleApplication). Covers the
  import clashes between funi and Flutter names. Not the html renderer's
  tests: see the test skill of funi_ui_jaspr.
---

# funi_ui_flutter: widget tests

`funi_ui` has no tester of its own: a funi widget is tested through a
renderer. With Flutter, `funiUiFlutter.widget(...)` gives the Flutter
widget of a funi one, and flutter_test does the rest: the funi tree is
then native Flutter widgets (a funi `Text` is a Flutter `Text`, a funi
`FilledButton` a `FilledButton` of `package:material_ui`), found and
tapped as in any widget test.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

class Counter extends funi.StatefulWidget {
  const Counter({super.key});

  @override
  funi.State<Counter> createState() => _CounterState();
}

class _CounterState extends funi.State<Counter> {
  var _count = 0;

  @override
  funi.Widget build(funi.BuildContext context) => funi.MaterialApp(
    home: funi.Scaffold(
      body: funi.Center(child: funi.Text('$_count')),
      floatingActionButton: funi.FloatingActionButton(
        tooltip: 'Add',
        onPressed: () => setState(() => _count++),
        child: const funi.Icon(funi.Icons.add),
      ),
    ),
  );
}

void main() {
  testWidgets('the counter increments', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(const Counter()));
    expect(find.text('0'), findsOneWidget);

    // The native icon: material_ui's Icons, not funi's.
    await tester.tap(find.byIcon(m.Icons.add));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(find.byType(m.FloatingActionButton), findsOneWidget);
    expect(find.byTooltip('Add'), findsOneWidget);
  });
}
```

## Guidelines

### Setup

* The tests live in the Flutter runner app of the funi app (or in any
  Flutter package): dev dependencies `flutter_test` (sdk) and, to name
  native Material types or icons, `material_ui` (pub.dev). The packages of
  funi are not on pub.dev: `funi_ui_flutter` by git (`url:
  https://github.com/tekaly/funi`, `path: funi_ui_flutter`), `funi_ui`
  the same way when the test names funi classes.
* Run them with `flutter test`. No device, no platform folder needed.

### Imports

* funi and Flutter share their class names. A test of a whole app needs
  few of them: import the shared package, `funi_ui_flutter`, and
  `flutter_test`; take single Flutter names with `show`
  (`import 'package:flutter/widgets.dart' show Size, Text;`).
* A test building funi widgets and naming native ones imports with
  prefixes: `package:funi_ui/funi_ui_material.dart` as `funi`,
  `package:material_ui/material_ui.dart` as `m`.
* The native Material classes are those of
  `package:material_ui/material_ui.dart`: `find.byType(m.FilledButton)`,
  `find.byIcon(m.Icons.add)`. A type of `package:flutter/material.dart`
  finds nothing; `find.byIcon(funi.Icons.add)` does not compile.

### Pumping and finding

* `await tester.pumpWidget(funiUiFlutter.widget(const MyApp()))`. A widget
  alone needs its app around it: `funi.MaterialApp(home:
  funi.Material(child: ...))`.
* Then the usual finders: `find.text`, `find.textContaining`,
  `find.byTooltip`, `find.byType(m.Checkbox)`, `find.byWidgetPredicate`;
  `tester.widget<Text>(find.text('Hi')).style` reads the native text.
* A funi key is found as `find.byKey(ValueKey<funi.Key>(key))`: the native
  widget carries the funi key wrapped.
* `tester.enterText(find.byType(m.TextField), 'two')` types in a funi
  `TextField` or `TextFormField`; the funi controller and `onChanged`
  follow.
* A `SynchronousFuture` parser shows the first screen of a router app at
  once; `await tester.pump()` after `pumpWidget` when messages or content
  load asynchronously.

### The test device

* The window is 800 x 600. A phone: `tester.view.physicalSize = const
  Size(390 * 3, 844 * 3); tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);` before `pumpWidget`.
  `MediaQuery.sizeOf` of the funi side follows.
* Dark mode: `tester.platformDispatcher.platformBrightnessTestValue =
  Brightness.dark;` with
  `addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue)`.
* The locale of the test device is `en_US`: give the app its language
  (`MaterialApp(locale:)`, or the app's own language parameter) to test
  another one.
* Fonts: the test font draws every glyph as a square of the font size.
  To lay out in the fonts of the app, load them once before the tests:
  `setUpAll(() async { TestWidgetsFlutterBinding.ensureInitialized();
  await funiUiFlutter.loadFonts(appFonts); });`. A `MaterialApp` with
  `fonts` loads them itself otherwise, during the test: the layout changes
  when a file arrives and a frame callback may be left behind.
* Assets load in tests when the pubspec of the package lists them.

### Lists, routes, dialogs

* `ListView.builder` builds what is in view: `await
  tester.scrollUntilVisible(find.text('Item 40'), 200)` (a negative delta
  to go back up; `scrollable: find.byType(Scrollable).first` when there
  are several).
* A `MaterialApp.router` app: the system back button and a url opened are
  messages of the navigation channel (see the example); the delegate's
  `popRoute` and `setNewRoutePath` are then called.
* A tap on a funi `Link` to a route goes through url_launcher and the
  engine's navigation channel, out of the fake async zone: after the tap,
  `await tester.runAsync(() => Future<void>.delayed(const
  Duration(milliseconds: 50)))`, then `pumpAndSettle()`.
* `showDatePicker` and `showTimePicker` are Flutter's dialogs:
  `find.byType(m.DatePickerDialog)`, tap a day (`find.text('15')`), then
  `find.text('OK')`; `pumpAndSettle()` after each.
* A hot reload: `unawaited(tester.binding.reassembleApplication()); await
  tester.pump();` then check the state is still there.

### What to test where

* Models, routes, parsers, themes: `dart test` in the shared package, no
  renderer.
* Behavior (taps, forms, navigation): here, or with jaspr_test on the VM;
  the funi logic is the same in both.
* Sizes and positions (`tester.getRect`, `getSize`) are Flutter's layout:
  the html renderer is tested on its side, in a browser.

## Examples

### A phone in dark mode, a form filled in

```dart
import 'package:flutter/widgets.dart' show Brightness, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

void main() {
  testWidgets('a name is required', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final formKey = funi.GlobalKey<funi.FormState>();
    String? saved;
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          theme: funi.ThemeData.light(),
          darkTheme: funi.ThemeData.dark(),
          home: funi.Scaffold(
            body: funi.Form(
              key: formKey,
              child: funi.TextFormField(
                decoration: const funi.InputDecoration(labelText: 'Name'),
                validator: (value) =>
                    (value ?? '').isEmpty ? 'Required' : null,
                onSaved: (value) => saved = value,
              ),
            ),
          ),
        ),
      ),
    );
    // The dark theme of the app, on the native side.
    final context = tester.element(find.byType(m.TextField));
    expect(m.Theme.of(context).brightness, Brightness.dark);

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(find.byType(m.TextField), 'Ada');
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, 'Ada');
  });
}
```

### A lazy list and the fonts of the app

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

const fonts = [
  funi.FontAsset('Poppins', 'packages/my_theme/fonts/Poppins-Regular.ttf'),
];

void main() {
  // Once, before the tests: no font file arrives during one.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await funiUiFlutter.loadFonts(fonts);
  });

  testWidgets('the list builds what it shows', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          fonts: fonts,
          home: funi.Scaffold(
            body: funi.ListView.builder(
              itemCount: 100,
              itemBuilder: (context, index) =>
                  funi.ListTile(title: funi.Text('Item $index')),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Item 0'), findsOneWidget);
    expect(find.text('Item 60'), findsNothing);
    await tester.scrollUntilVisible(find.text('Item 60'), 200);
    expect(find.text('Item 60'), findsOneWidget);
  });
}
```

### More examples

[references/examples.md](references/examples.md):
* a router app: the back button, a url opened, a link followed

## Common mistakes

* `The name 'Text' is defined in the libraries ...` (an ambiguous
  import): funi and Flutter both imported without a prefix. Prefix one, or
  `show` the few Flutter names.
* `The argument type 'MyApp' can't be assigned to the parameter type
  'Widget'` in `pumpWidget`: wrap the funi widget,
  `funiUiFlutter.widget(const MyApp())`.
* `find.byType(FilledButton)` finds nothing: the type is funi's or
  `package:flutter/material.dart`'s. Use material_ui's.
* `No Material widget found` or no theme: a funi widget pumped without a
  `funi.MaterialApp` (and a `Material` or `Scaffold`) around it.
* A text is found on Flutter but its size is odd: the test font. Load the
  fonts in `setUpAll`, or do not assert sizes of texts.
* A test ends with a pending frame or timer after font loading: the fonts
  were loaded by the app during the test; load them in `setUpAll`.
* A tap on a `Link` changes nothing: missing `tester.runAsync(...)` and
  `pumpAndSettle()` after it.
* An item of a long list is not found: it is not built yet, scroll to it.

## More

* [funi-ui-flutter-app](../funi-ui-flutter-app/SKILL.md): the runner app,
  `FuniWidget`, the fonts.
* The skills of `funi_ui` for the widgets under test, and the test skill
  of `funi_ui_jaspr` for the same app tested as html.
* The tests of the example apps of https://github.com/tekaly/funi.
