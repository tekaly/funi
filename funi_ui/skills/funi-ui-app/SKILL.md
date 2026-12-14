---
name: funi-ui-app
description: >-
  Use when starting or writing a funi app or screen with package:funi_ui
  (funi_ui_material.dart, funi_ui.dart, services.dart): the shared pure Dart
  app package and its Flutter and jaspr runner apps, the git dependency,
  StatelessWidget, StatefulWidget, State, InheritedWidget, GlobalKey,
  ChangeNotifier, ValueNotifier, ListenableBuilder, MaterialApp, Scaffold,
  AppBar, Text, Text.rich, Row, Column, Container, Stack, ListView, Image,
  Opacity, Transform, DefaultTextStyle.merge, AnimatedOpacity,
  AnimatedPositioned, AnimatedScale, AnimatedSlide, findRenderObject,
  Scrollable.ensureVisible (scroll to a widget),
  VectorShape (a drawing from svg path data), Card, ListTile, InkWell, the
  buttons, CallbackShortcuts (keys), FocusNode, ExcludeFocus, Semantics and
  ExcludeSemantics,
  MediaQuery (less motion asked by the system), Clipboard, and what of
  Flutter funi does not have. Not the theme and fonts, the router and links,
  the forms, the localization nor the head of a web page: the other funi_ui
  skills cover them.
---

# funi_ui app

`funi_ui` is a Flutter-like widget api in pure Dart: an app is written once
against it, then run by Flutter (`funi_ui_flutter`) or as html by jaspr
(`funi_ui_jaspr`). A funi widget is an immutable configuration; funi has no
element tree, each renderer hosts the widgets in its own. The names and the
semantics are Flutter's, the classes are funi's own and the set is smaller.

```dart
import 'package:funi_ui/funi_ui_material.dart';

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Counter',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    ),
    home: const CounterPage(),
  );
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  var _count = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Counter'), centerTitle: false),
    body: Center(
      child: Text('$_count', style: Theme.of(context).textTheme.headlineMedium),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => setState(() => _count++),
      tooltip: 'Increment',
      child: const Icon(Icons.add),
    ),
  );
}
```

## Guidelines

### Packages and setup

* Write the app in a pure Dart package depending on `funi_ui` only: no
  Flutter, no jaspr, no `dart:io`, no `dart:html`. Two thin runner apps
  depend on it, one per renderer, each a one line `main`
  (`funiUiFlutter.runApp(const MyApp())`, `funiUiJaspr.runApp(const
  MyApp())`).
* The packages are not on pub.dev: depend on them by git.

  ```yaml
  dependencies:
    funi_ui:
      git:
        url: https://github.com/tekaly/funi
        path: funi_ui
  ```

  The Flutter runner adds `funi_ui_flutter`, the jaspr runner
  `funi_ui_jaspr`, the same way with `path: funi_ui_flutter` and
  `path: funi_ui_jaspr`.
* Usual layout, three packages side by side:

  ```
  my_app/              funi_ui only: the widgets, the models, the assets (lib/)
  my_app_flutter_app/  funi_ui_flutter: lib/main.dart
  my_app_jaspr_app/    funi_ui_jaspr: lib/main.client.dart, web/index.html
  ```
* What only one platform can do (the local storage of the browser, a
  file) goes behind an interface of the shared package, implemented in
  each runner app and given to the root widget (see the store example).

### Libraries

* Import `package:funi_ui/funi_ui_material.dart` in app code: Material
  (`MaterialApp`, `Scaffold`, the buttons, the theme, `Icons`) and the
  widgets layer it re-exports. `package:funi_ui/funi_ui.dart` alone is the
  widgets layer (framework, layout, text, painting, `MediaQuery`,
  `Localizations`, the router), as Flutter's `widgets.dart`.
* Separate imports: `link.dart` (`Link`), `responsive.dart`
  (`ResponsiveGrid`, `ResponsiveRow`), `vector_shape.dart` (`VectorShape`: a drawing from
  the data of an svg path, see below), `funi_ui_web.dart` (`DocumentHead`), `services.dart`
  (`Clipboard`, `LogicalKeyboardKey`), `url_launcher.dart` (`launchUrl`), `file_selector.dart`
  (`openFile`, `saveFile`, `XFile`, `XTypeGroup`), `desktop_drop.dart`
  (`DropTarget`), `gen_l10n.dart` (a tool function). A markdown text: `MarkdownBody` of package:funi_markdown.
* Never import `funi_ui_renderer.dart` in app code: it is the side of the
  renderers. A test may use its `funiPlatformServices`.
* Never import `package:flutter/...` in the shared package, and never mix a
  Flutter value with a funi one: `Color`, `TextStyle`, `EdgeInsets`,
  `Widget` are funi's classes, converted by the renderer.

### Flutter names, a subset

* Write from the real signatures, not from Flutter memory: a class has
  Flutter's name and often fewer parameters. The whole list is in
  [references/widgets.md](references/widgets.md).
* `Color`: `Color(0xAARRGGBB)`, `Color.fromARGB`, int `alpha`, `red`,
  `green`, `blue`, `toARGB32()`, `withAlpha(int)`, `withValues(alpha:
  0.12)`, `computeLuminance()`, `Color.alphaBlend`, `Color.lerp`. No `.a`,
  `.r`, `withOpacity`, `Color.from`.
* `Icons` holds forty icons; another `IconData` draws a question mark in
  Flutter and its name as text in html. Check the list before using one.
* `Colors` holds ten colors (`transparent`, `black`, `white`, `red`,
  `deepPurple`, `indigo`, `blue`, `teal`, `green`, `orange`), no shades:
  write `Color(0xFF...)` or read the `ColorScheme`.
* Not in funi: `Navigator` and routes (screens follow the url with
  `MaterialApp.router`), `showDialog`, `AlertDialog`, `SnackBar`,
  `Drawer`, `BottomNavigationBar`, `TabBar`, `GridView`,
  `PageView`, `FutureBuilder`, `StreamBuilder`, `ValueListenableBuilder`,
  `AnimationController` and the explicit animations, `Transform.rotate`,
  `CustomPaint` (a drawing is a `VectorShape`, below), `SafeArea`,
  `AspectRatio`, `ConstrainedBox`, `Tooltip`, `Slider`, `Focus`,
  `FocusScope`, `Shortcuts` and `Actions` (keys are a
  `CallbackShortcuts`, the focus a `FocusNode`, below), `MergeSemantics`,
  `ScrollController`. Compose them from what exists (a bottom bar is a
  `Row` given to `Scaffold.bottomNavigationBar`) or keep the feature out.

### Framework

* `StatelessWidget`, `StatefulWidget` and `State` are Flutter's: `initState`,
  `didChangeDependencies`, `didUpdateWidget`, `reassemble`, `dispose`,
  `setState`, `mounted`, `context`, `widget`. The state lives in the native
  element: it survives a rebuild of its parent and a hot reload.
* `setState` must not get an async callback (asserted): do the async work,
  check `mounted`, then call it.
* `BuildContext` has `widget`, `mounted` and
  `dependOnInheritedWidgetOfExactType<T>()` only. Share data down with an
  `InheritedWidget` and a static `of`; there is no `findAncestorStateOfType`
  and no `context.size`.
* `GlobalKey<T>` gives `currentState`, `currentContext`, `currentWidget`
  for a `StatefulWidget` only (`GlobalKey<FormState>`). Other keys:
  `ValueKey`. No `UniqueKey`, no `ObjectKey`.
* Rebuild on a change with a `ChangeNotifier` or a `ValueNotifier` and a
  `ListenableBuilder`; dispose of the notifiers a `State` creates.

### Layout that holds on both renderers

* Flutter passes constraints down, html sizes from the content up; funi
  maps the widgets it has, tested on both sides. Stay with them.
* `Expanded` and `Flexible` must be children of their `Row` or `Column`,
  `Positioned` of its `Stack`: only stateless or stateful widgets may come
  between, never a `Padding` or a `Container`.
* A `Column` in a `Center` or an `Align`: give it `mainAxisSize:
  MainAxisSize.min` (a max one takes the whole height in Flutter, only its
  children's in html).
* `Scaffold.body` does not scroll: put a `ListView` or a
  `SingleChildScrollView` in it. Both scroll vertically; a
  `SingleChildScrollView(scrollDirection: Axis.horizontal)` scrolls a child
  wider than the box (a table); `Wrap` is horizontal only.
* Do not rely on an overflow: a `Row` too wide is an error in Flutter, html
  shrinks and wraps it. Wrap long texts in `Expanded` or `Flexible`.
* `ListView.builder` and `ListView.separated` are lazy: Flutter builds what
  is in view (and disposes of the rest), html builds by batches of 20 near
  the end and keeps them. `itemCount` null: the list ends where the builder
  returns null.
* Set `AppBar.centerTitle` (null centers on iOS and macOS only). A back or
  close button is yours: `AppBar(leading: IconButton(...))` (no navigator,
  so none is implied).
* `LayoutBuilder` exists but is **an approximation in html**: the page
  measures the box after a build and builds it again. Read its doc
  comment first. Rules:
  - choose by `constraints.maxWidth` only: in html `maxHeight` is
    always infinite (`hasBoundedHeight` false) and the minimums are 0;
  - never in a page rendered on the server (`renderFuniPage`, an
    indexed page): the server builds it for an assumed 800px window
    and the page jumps when its script starts; use `ResponsiveGrid`,
    `ResponsiveRow`, `Wrap`, `Expanded` there;
  - its parent gives it a width that does not depend on its content
    (a stretched column, a `Center`, an `Expanded`, a box without a
    width, a body); in a `Row`, wrap it in an `Expanded` (otherwise
    an infinite width, as in Flutter);
  - a cheap builder that starts nothing: it runs twice at the first
    build in a browser, then at each change of the width;
  - never in an `IntrinsicHeight` or a `ResponsiveGrid` item (Flutter
    throws).

### Effects and motion

* `Opacity`, `Transform.translate`, `Transform.scale` (`alignment`),
  `IgnorePointer`: as Flutter's; a transform does not change the layout.
* Four implicit animations, no controller: `AnimatedOpacity`,
  `AnimatedPositioned`, `AnimatedScale` and `AnimatedSlide` (`duration`,
  `curve`: `Curves.linear`, `ease`, `easeIn`, `easeOut`, `easeInOut`, or a
  `Cubic`). Flutter runs them with its controller, html with a css
  transition: the same values at the same time on both (tested). The
  offset of an `AnimatedSlide` is in sizes of its child (`Offset(0, 1)`:
  one height lower), not in pixels.
* `DefaultTextStyle.merge(style:, child:)` gives the texts below the
  fields its style sets, the others stay (a `Text` with its own style
  merges it over). Only the merging form: no plain `DefaultTextStyle(...)`.
* What fades or slides in stays in the tree, invisible (opacity 0, or
  placed outside a clipping `Stack`): a first build never animates, and a
  distance that is null before or after the change jumps.
* An invisible widget still takes the pointer: put an `IgnorePointer`
  right under its `Positioned` (or as the child of the `Stack`); in html a
  `Padding` or an `Opacity` between the two stays in the way of the
  pointer.
* Closing what is still opening (back to the value it was leaving) takes
  the whole duration in Flutter, the time already spent in html.
* Less motion asked by the system (`prefers-reduced-motion` in a browser,
  the accessibility setting of a device): the four implicit animations
  follow it by themselves, a twentieth of their duration in Flutter, at
  once in html. Anything else that moves (a timer, a sequence of states)
  reads `MediaQuery.disableAnimationsOf(context)` and adapts; the widget
  is rebuilt when the setting changes.
* Not there: `AnimationController`, `AnimatedContainer`,
  `AnimatedSwitcher`, `AnimatedAlign`, `Hero`, rotation.

### Where a widget is

* `context.findRenderObject() as RenderBox?` is the box of what the widget
  built: its `size`, `localToGlobal(point)` (on the screen) and
  `localToGlobal(point, ancestor: otherBox)` (in that box, in its own
  pixels). Flutter's names, the same values on both renderers, under a
  `Transform.scale` too (tested).
* Ask once it is laid out: in
  `WidgetsBinding.instance.addPostFrameCallback((_) { ... })` or from an
  event, never during `build`. The callback asks for no frame: call
  `setState` when nothing else rebuilds.

  ```dart
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final box = context.findRenderObject() as RenderBox?;
    final scene = sceneKey.currentContext?.findRenderObject();
    if (box != null && scene != null) {
      final topLeft = box.localToGlobal(Offset.zero, ancestor: scene);
    }
  });
  ```
* Null out of the tree, for a widget that shows nothing, and always in a
  page rendered on a server. Keep the context (or a `GlobalKey`:
  `key.currentContext`), not the box.
* In html the box is the first element the widget built.
* `Scrollable.ensureVisible(key.currentContext!, duration: ...,
  alignment: 0.5)` scrolls the lists around a widget until it shows
  (Flutter's call; html: the element's `scrollIntoView`, smooth with a
  duration, the browser's motion; a jump when the system asks for less
  motion). From a tap, not a build. For a page without a script, give
  the target `Semantics(identifier: 'part-x')` (its html `id`) and link
  to it with `Link(uri: Uri(fragment: 'part-x'))`.

### Taps

* A tappable area is an `InkWell` in a `Material` or a `Card` of the color
  of the area: a colored `Container` between them hides the ink. A
  `ListTile` with `onTap` follows the same rule.
* `GestureDetector` has `onTap`, `onDoubleTap`, `onLongPress` and the pan
  callbacks (`onPanStart`, `onPanUpdate` with its `delta`, `onPanEnd`,
  `onPanCancel`), no ink, no keyboard: for a button use a Material button
  or an `InkWell`. A pan starts where the pointer went down; in html the
  pointer is captured and the page does not scroll under it. Put a
  `MouseRegion(cursor: SystemMouseCursors.grab, ...)` around a handle.
* A null `onPressed` (and `onLongPress`) disables a button. Style one with
  `FilledButton.styleFrom(...)` or a `ButtonStyle` of
  `WidgetStateProperty`s; html follows the rest, hovered, focused, pressed
  and disabled states, one at a time.

### Keys

* `CallbackShortcuts(bindings: {...}, child: ...)` calls a callback when a
  key goes down while the focus is in its child. A key is a
  `SingleActivator(LogicalKeyboardKey.arrowRight)`, with `control: true`,
  `shift`, `alt`, `meta` when held (exactly those), `includeRepeats:
  false` to leave out a key held down. `LogicalKeyboardKey` comes from
  `package:funi_ui/services.dart`: the space bar, the digits, the letters,
  `backspace`, `tab`, `enter`, `escape`, `delete`, the four arrows, `home`,
  `end`, `pageUp`, `pageDown`.
* The focus must be in the child, on a button. Tab reaches a button; a
  click focuses a button in most browsers, never with Flutter: give it
  from the press (a `FocusNode`, below). Do not make a feature depend on
  keys alone.
* A binding takes its key from the controls below. Never bind the space
  bar or Enter around buttons (they are how a keyboard presses one), nor
  a key a text field below needs.
* The nearest `CallbackShortcuts` that binds a key gets it, not the ones
  around it.
* `ExcludeFocus(child: ...)` takes what is in it out of the focus: Tab
  passes over it, nothing in it can be focused. In html it is `inert`:
  the pointer and the screen readers go with the focus, with Flutter they
  stay. So use it for what is shown and not used (buttons drawn in a
  picture), with an `IgnorePointer` and an `ExcludeSemantics` around to
  get the same on both. Never around something to click or to read.
* A `FocusNode` gives the focus from code. Make it in a `State` and
  dispose it there; give it to the `focusNode` of a button, an
  `IconButton` or an `InkWell`. `node.requestFocus()` in the press of
  that control makes the keys bound around it work after a click, on
  both renderers. A control that is turned off loses the focus: hand it
  to another one first (`other.requestFocus()`). `hasFocus` tells whether
  the control has it; with Flutter it is given at the next frame, so do
  not read it right after asking. A node is for one control at a time.
  Not there: `focusNode` on the fields, `autofocus` on the buttons, the
  `Focus` widget.

### Screen readers

* `Semantics(label:, child:)` names its child; add `image: true` when it
  is one thing to look at (a browser reads a label only with a role), or
  make it a heading (`header: true`, `headingLevel: 1` to 6).
* `ExcludeSemantics(child: ...)` hides what is only for the eye, or what
  a label above already says: a picture made of widgets is
  `Semantics(container: true, label: ..., image: true, child:
  ExcludeSemantics(child: ...))`. It does not take the keyboard away:
  with buttons drawn in it, add an `ExcludeFocus` (Keys, above).
* `Semantics(container: true, liveRegion: true, child: Text(status))` has
  its text said when it changes (a status, a caption), not when it first
  appears. Not announced by Flutter on iOS.
* `container: true` makes it a node of its own. Without it Flutter merges
  a `Semantics` into the node around it when it can (in a
  `CallbackShortcuts`, an image and a live region become one node); html
  never does. Give it to an image and to a live region. Leave it out for
  the name of a button: `InkWell(child: Semantics(label: ..., image: true,
  child: ...))` names the button on both.
* An `Icon` and a `VectorShape` take a `semanticLabel`; an `IconButton`
  its `tooltip`.

### Images and assets

* An asset is a file of the `lib/` folder of the shared package:
  `Image.asset('assets/logo.webp', package: 'my_app')` is
  `my_app/lib/assets/logo.webp`, its key `packages/my_app/assets/logo.webp`.
* Declare the folder in both runner apps: `flutter: assets: -
  packages/my_app/assets/` in the Flutter one, `funi: assets: -
  packages/my_app/assets/` in the jaspr one.
* `Image.asset` and `Image.network` are not const; `const Image(image:
  AssetImage('assets/logo.webp', package: 'my_app'))` is. Give an image its
  `width` and `height` (a failed one keeps its box, empty) and a
  `semanticLabel` (the `alt` in html).

### A drawing

* No `CustomPaint`. A drawing is a `VectorShape`
  (`package:funi_ui/vector_shape.dart`, funi's own, not a Flutter name):
  the data of one svg path (the `d` of a `<path>`) in a space of its own,
  a fill, an outline. A `CustomPaint` in Flutter, an inline `<svg>` in
  html.

  ```dart
  const VectorShape(
    'M2 2V18.2L5.8 14.6L8.9 21.6L11.4 20.5L8.4 13.7H13.7Z', // a mouse arrow
    viewBox: Size(16, 24), // the space of the path, from 0, 0
    width: 32, // the height follows: 48
    color: Color(0xFF1D1B20),
    strokeColor: Color(0xFFFFFFFF),
    strokeWidth: 1.5, // in the units of the space
  )
  ```
* Its size: a `width` or a `height` alone and the other follows the
  proportions of the space; both and it is scaled to fit, centered; none
  and it is the size of the space.
* No `color`: not filled. No `strokeColor`: no outline. Both are given
  (from `Theme.of(context).colorScheme` for a themed one): it is not an
  `Icon` and takes no `IconTheme`.
* Nothing is clipped: an outline on an edge of the space is half outside
  the box. One path per shape; several shapes in a `Stack`.
* A `semanticLabel` makes it an image for a screen reader; without one it
  is hidden from it.
* Data that is not valid is drawn up to its first error, without an
  exception, on both sides.

### The platform

* `MediaQuery` has `size`, `platformBrightness`,
  `alwaysUse24HourFormat` and `disableAnimations` only
  (`MediaQuery.sizeOf(context)`,
  `MediaQuery.platformBrightnessOf(context)`,
  `MediaQuery.disableAnimationsOf(context)`). Without a browser (a server
  render, a test on the VM) the size is 800 x 600, the brightness light
  and no less motion is asked.
* `Clipboard.setData(const ClipboardData(text: '...'))` from a tap: a
  browser refuses a copy without a user gesture, and the call then throws.
* `openFile(acceptedTypeGroups: [...])` from a tap too (a browser opens
  its file picker only in a user gesture), null when cancelled;
  `saveFile(XFile.fromData(bytes, name: ..., mimeType: ...))` asks for a
  location on a desktop and downloads in a browser. A `DropTarget` gives
  the files dropped on it (`details.files`, `readAsBytes()`). In a test:
  `FuniMemoryPlatformServices` (`filesToOpen`, `savedFiles`).

### Tests

* funi_ui has no widget tester. Test the pure parts of the shared package
  with `dart test`: models, routes, the values (`ThemeData` and the other
  values compare by value).
* A widget test goes through a renderer, in the runner apps:
  `funiUiFlutter.widget(const MyApp())` with flutter_test,
  `funiUiJaspr.component(const MyApp())` with jaspr_test (on the VM, no
  Flutter needed). See the test skills of `funi_ui_flutter` and
  `funi_ui_jaspr`.

## Examples

More in [references/widgets.md](references/widgets.md): a decorated box
with a badge in a stack, the buttons and their styles, a rich text with a
link, an inherited widget.

### A screen: a list of cards with a tap

```dart
import 'package:funi_ui/funi_ui_material.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key, required this.titles, required this.onOpen});

  final List<String> titles;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('News'), centerTitle: false),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: titles.length,
        itemBuilder: (context, index) => Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onOpen(index),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.article_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      titles[index],
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

### Testing the pure parts

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:test/test.dart';

void main() {
  test('the theme of the app, light or dark', () {
    final light = ThemeData.light();
    final dark = ThemeData.dark();
    final app = MaterialApp(theme: light, darkTheme: dark);
    expect(app.themeFor(Brightness.dark), dark);
    expect(app.themeFor(Brightness.light), light);
    // Values: two themes of the same fields are equal.
    expect(ThemeData.light(), light);
    expect(const Color(0xFF3157D5).withValues(alpha: 0.12).alpha, 31);
  });
}
```

### More examples

[references/examples.md](references/examples.md):
* a setting kept by the platform: a store, a notifier, a builder

## Common mistakes

* `The getter 'a' isn't defined for the type 'Color'` (or `withOpacity`):
  Flutter's newer or older `Color` api. Use `alpha` (an int),
  `withValues(alpha:)`, `withAlpha`.
* `const Image.asset(...)` does not compile: not a const constructor, drop
  the `const`.
* An `UnsupportedError` "is not a funi widget" at run time: a class
  extending `Widget` directly. Extend `StatelessWidget`, `StatefulWidget`
  or `InheritedWidget`; only funi's own primitives are mapped by the
  renderers.
* `showDatePicker needs the context of a widget in a funi app`: the
  context given was not one a renderer built (a fake one of a test).
* The ink of an `InkWell` or a `ListTile` does not show in Flutter: a
  colored `Container` sits between it and the nearest `Material`. Give the
  color to a `Material` or a `Card` right above it.
* A screen looks right in Flutter and collapses in html (or the reverse): a
  `Flexible` or `Positioned` under a `Padding`, a max `Column` in a
  `Center`, a row relying on an overflow. See the layout rules.
* An icon is a question mark (Flutter) or a word (html): its `IconData` is
  not one of funi's `Icons`.

## More

* [references/widgets.md](references/widgets.md): every widget and value of
  the widgets and Material layers, with its parameters and what differs
  between the renderers.
* [funi-ui-theme](../funi-ui-theme/SKILL.md) (theme, dark mode, fonts),
  [funi-ui-router](../funi-ui-router/SKILL.md) (urls, links),
  [funi-ui-forms](../funi-ui-forms/SKILL.md) (fields, forms, pickers),
  [funi-ui-l10n](../funi-ui-l10n/SKILL.md) (messages),
  [funi-ui-web-pages](../funi-ui-web-pages/SKILL.md) (the head, headings,
  responsive grid).
* The README and `doc/design.md` of https://github.com/tekaly/funi: the
  examples, the architecture, the known differences between Flutter and
  html.
