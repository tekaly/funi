---
name: funi-ui-jaspr-test
description: >-
  Use when writing or fixing tests of a funi_ui app or widget rendered as
  html by package:funi_ui_jaspr with jaspr_test: component tests on the
  Dart VM (testComponents, pumpComponent of funiUiJaspr.component,
  find.text, find.tag, find.ancestor, byComponentPredicate on DomComponent
  attributes, tester.click, dispatchEvent), router apps without a browser
  (location, urlStrategy), the defaults of the VM (800x600, light, first
  locale, 20 list items), and tests in a real page (testClient, dart test
  -p chrome, universal_web DOM queries, typing in an input, sizes). No
  Flutter needed: the fastest tests of a funi app. Not flutter_test: see
  the test skill of funi_ui_flutter.
---

# funi_ui_jaspr: tests

`funi_ui` has no tester of its own: a funi widget is tested through a
renderer. With jaspr, `funiUiJaspr.component(...)` gives the jaspr
component of a funi widget and jaspr_test runs it, two ways:

* on the Dart VM (`testComponents`), without a browser nor Flutter: the
  tree of components, their attributes, clicks. Fast: use it for the
  behavior of the app;
* in a real page (`testClient`, `dart test -p chrome`): the DOM, the css
  layout, typing, focus.

```dart
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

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
  testComponents('the counter increments', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(const Counter()));
    expect(find.text('0'), findsOneComponent);
    expect(find.text('1'), findsNothing);

    // The only <button> of the page.
    await tester.click(find.tag('button'));
    expect(find.text('1'), findsOneComponent);
  });
}
```

## Guidelines

### Setup

* The tests live in the jaspr runner app of the funi app (or in any Dart
  package): dev dependency `jaspr_test` (`>=0.24.0-beta.0`, it exports
  `package:test`). The packages of funi are not on pub.dev:
  `funi_ui_jaspr` by git (`url: https://github.com/tekaly/funi`, `path:
  funi_ui_jaspr`), `funi_ui` the same way when the test names funi
  classes. A browser test also needs `universal_web`.
* Start each file with `@TestOn('vm')` or `@TestOn('browser')` and a
  `library;` line: a VM test does not run in a browser, and the reverse.
  Name the browser ones apart (`*_browser_test.dart`).
* Run: `dart test` (the VM tests), `dart test -p chrome` (the browser
  ones), `dart test -p vm,chrome` (both). Chrome must be installed.
* Import funi with a prefix (`as funi`) when the test also names jaspr
  classes (`Component`, `Key`, `Text` exist in both).

### Component tests on the VM

* `import 'package:jaspr_test/jaspr_test.dart';`, then
  `testComponents('...', (tester) async { ... })`.
* `tester.pumpComponent(funiUiJaspr.component(const MyApp()))` is
  synchronous. `await tester.pump()` after it for a router app, messages
  that load, or anything that completes after the first build.
* Finders: `find.text('exact text')`, `find.textContaining`,
  `find.tag('button')`, `find.byKey`, `find.ancestor(of:, matching:)`,
  `find.descendant`, `find.byComponentPredicate`, `.first`, `.last`,
  `.at(i)`. Matchers: `findsOneComponent`, `findsNothing`,
  `findsComponents`, `findsNComponents(n)`.
* An element is a `DomComponent` (`package:jaspr/jaspr.dart`): its `tag`,
  `attributes`, `classes`, `styles`. Find by attribute with a predicate
  (an `aria-label` for a tooltip or a `Semantics` label, a `role`, an
  `href`), and read one from `finder.evaluate().single.component`.
* What funi widgets are: a button a `<button>`, a `Link` an `<a href>`, a
  tappable `InkWell` or `ListTile` an element of `role="button"`, a field
  an `<input>` or a `<textarea>`, a heading an `<h1>`..`<h6>`, a picker a
  `<dialog>`. Prefer these and the texts to the `funi-...` class names.
* `await tester.click(finder)` sends a click to the element found: events
  do not bubble on the VM. Click the element holding the listener (the
  `<button>`, the `<a>`, the `role="button"` ancestor of a text), not the
  text inside.
* `tester.dispatchEvent(finder, 'cancel')` sends another event (the
  Escape of a `<dialog>`); `await tester.pump()` after it.
* State is reached through funi: a `GlobalKey<FormState>`
  (`formKey.currentState!.validate()`, then `pump`), a callback, a
  notifier given to the app.

### The VM is not a browser

* No window: `MediaQuery.sizeOf` is 800 x 600, the brightness light, the
  locale `MaterialApp.locale` or the first of `supportedLocales`.
* A router app starts at `/`, or at the `location:` given to
  `funiUiJaspr.component` (with `urlStrategy:` and `basePath:`, which
  shape the `href` of its links); its links are followed in memory.
* `ListView.builder` builds its first 20 items only.
* No layout, no css: a size, a wrap, a scroll position, a hover is a
  browser test.
* No DOM element behind a field: typing is a browser test, and changing
  the `TextEditingController` of a mounted field throws on the VM (it
  writes to the element). Test the validators and the saved values with
  `initialValue` there.
* Dates and Material's texts are the English defaults of the VM for the
  formats (`Fri, Jul 9`), with the strings of the locale: check exact
  date texts in a browser test.

### Tests in a page

* `import 'package:jaspr_test/client_test.dart';`, then
  `testClient('...', (tester) async { ... })` and the same
  `tester.pumpComponent(funiUiJaspr.component(...))`: the app is in the
  document of the test page.
* Query the DOM with `package:universal_web/web.dart`
  (`web.document.querySelector`, `getBoundingClientRect()`,
  `web.window.getComputedStyle`), click with `(element as
  web.HTMLElement).click()`.
* Type as a browser does: set `input.value`, then dispatch
  `web.Event('input', web.EventInit(bubbles: true))`; Enter is a
  `web.KeyboardEvent('keydown', web.KeyboardEventInit(key: 'Enter',
  bubbles: true))`.
* Wait for the page after a change: `await Future<void>.delayed(const
  Duration(milliseconds: 100))` (a frame, the fonts), longer after a
  transition; poll for what grows (a lazy list).
* The window of the test page is the browser's: do not assert absolute
  window sizes, compare elements with each other.
* Headless Chrome does not hover: the hover styles are not testable
  there.

### What to test where

* Models, routes, parsers, themes: `dart test` in the shared package.
* Behavior of the app: VM component tests here (or flutter_test on the
  Flutter side: the funi logic is the same).
* What only html does (anchors and their `href`, headings, the head of
  the document, css layout, the browser's fields): here, in a page.
* A page rendered on the server: a plain `test` on the string
  `renderFuniPage` returns.

## Examples

### A form and the defaults of the VM

```dart
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

void main() {
  testComponents('a form, a list, the defaults', (tester) async {
    final formKey = funi.GlobalKey<funi.FormState>();
    String? saved;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          supportedLocales: const [funi.Locale('fr'), funi.Locale('en')],
          darkTheme: funi.ThemeData.dark(),
          home: funi.Scaffold(
            body: funi.Column(
              children: [
                funi.Builder(
                  builder: (context) => funi.Text(
                    '${funi.MediaQuery.sizeOf(context)} '
                    '${funi.Theme.of(context).brightness.name} '
                    '${funi.Localizations.localeOf(context)}',
                  ),
                ),
                funi.Form(
                  key: formKey,
                  child: funi.TextFormField(
                    initialValue: '',
                    decoration: const funi.InputDecoration(labelText: 'Name'),
                    validator: (value) =>
                        (value ?? '').isEmpty ? 'Required' : null,
                    onSaved: (value) => saved = value,
                  ),
                ),
                funi.Expanded(
                  child: funi.ListView.builder(
                    itemCount: 100,
                    itemBuilder: (context, index) => funi.Text('item $index'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // No window, the light theme, the first supported language.
    expect(find.text('Size(800.0, 600.0) light fr'), findsOneComponent);

    expect(find.tag('input'), findsOneComponent);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneComponent);
    formKey.currentState!.save();
    expect(saved, '');

    // The first batch of a lazy list.
    expect(find.text('item 19'), findsOneComponent);
    expect(find.text('item 20'), findsNothing);
  });
}
```

### A field in a real page (`dart test -p chrome`)

```dart
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// Lets the page lay out (a frame, the fonts).
Future<void> settle() =>
    Future<void>.delayed(const Duration(milliseconds: 100));

void main() {
  testClient('a field in a real page', (tester) async {
    final changes = <String>[];
    final controller = funi.TextEditingController(text: 'one');
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Scaffold(
            body: funi.Column(
              crossAxisAlignment: funi.CrossAxisAlignment.start,
              children: [
                funi.SizedBox(
                  width: 300,
                  child: funi.TextField(
                    controller: controller,
                    onChanged: changes.add,
                    decoration: const funi.InputDecoration(labelText: 'Name'),
                  ),
                ),
                funi.FilledButton(
                  onPressed: controller.clear,
                  child: const funi.Text('Clear'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await settle();
    // The app box fills the window.
    final app = web.document.querySelector('.funi-app')!;
    expect(app.getBoundingClientRect().width, web.window.innerWidth);

    // Typing: the value, then the event the browser sends.
    final input = web.document.querySelector('input')! as web.HTMLInputElement;
    expect(input.value, 'one');
    expect(input.getBoundingClientRect().width, lessThanOrEqualTo(300));
    input.value = 'two';
    input.dispatchEvent(web.Event('input', web.EventInit(bubbles: true)));
    expect(controller.text, 'two');
    expect(changes, ['two']);

    // A real click, then the controller in the element.
    (web.document.querySelector('button')! as web.HTMLElement).click();
    await settle();
    expect(controller.text, '');
    expect(input.value, '');
  });
}
```

### More examples

[references/examples.md](references/examples.md):
* attributes, links and a router app on the VM

## Common mistakes

* A click changes nothing on the VM: it was sent to the text. Click the
  `<button>`, the `<a>` or the `role="button"` element around it.
* `find.text('Hello')` finds nothing for a text of several spans or a
  partial text: it matches a whole text node; use `find.textContaining`.
* The first screen of a router or localized app is not there: missing
  `await tester.pump()` after `pumpComponent`.
* `Unsupported operation: Cannot use web or js_interop apis on native
  platforms`: a VM test reached the DOM (a browser api of the app, or the
  text of a mounted field changed through its controller). Move it to a
  browser test, or keep the browser code behind an interface.
* `await tester.pumpComponent(...)`: it returns nothing; the analyzer
  reports the await.
* A browser test run on the VM (or the reverse) fails to load: missing
  `@TestOn`.
* Asserting a layout on the VM (`styles` of a component hold what the
  renderer wrote, not what the browser computed): use a browser test and
  `getBoundingClientRect()`.

## More

* [funi-ui-jaspr-app](../funi-ui-jaspr-app/SKILL.md): the client app;
  [funi-ui-jaspr-server](../funi-ui-jaspr-server/SKILL.md): the rendered
  pages and their tests.
* The skills of `funi_ui` for the widgets under test, and the test skill
  of `funi_ui_flutter` for the same app with flutter_test.
* The tests of `funi_ui_jaspr` and of the example apps of
  https://github.com/tekaly/funi.
