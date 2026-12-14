# funi_ui

A Flutter-like ui api in pure Dart: widgets, state, theme, router and
localization with Flutter's names and semantics, and no platform
dependency (no Flutter, no jaspr, no `dart:io`). An app written against it
runs with Flutter ([funi_ui_flutter](../funi_ui_flutter)) or as html with
jaspr ([funi_ui_jaspr](../funi_ui_jaspr)).

One of the packages of [funi](https://github.com/tekaly/funi): the README
of the repository has the examples and the live demos, its `doc/design.md`
the api and what differs between the two renderers. Experimental, not on
pub.dev.

## Setup

```yaml
dependencies:
  funi_ui:
    git:
      url: https://github.com/tekaly/funi
      path: funi_ui
```

## Usage

The app is a pure Dart package depending on `funi_ui` only:

```dart
import 'package:funi_ui/funi_ui_material.dart';

class HelloApp extends StatelessWidget {
  const HelloApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Hello',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
    home: const Scaffold(
      appBar: AppBar(title: Text('Hello')),
      body: Center(child: Text('Hello funi')),
    ),
  );
}
```

Two runner apps next to it, one line each, run it:
`funiUiFlutter.runApp(const HelloApp())` in a Flutter app,
`funiUiJaspr.runApp(const HelloApp())` in a jaspr app.

## Libraries

- `funi_ui_material.dart`: the Material layer, as Flutter's
  `material.dart` (`MaterialApp`, `Scaffold`, the buttons, the theme,
  `Icons`), with the widgets layer: the import of app code.
- `funi_ui.dart`: the widgets layer alone, as Flutter's `widgets.dart`
  (framework, layout, text, painting, `MediaQuery`, `Localizations`, the
  router).
- `link.dart`: `Link`, as url_launcher's.
- `responsive.dart`: `ResponsiveGrid` (columns of the same width) and
  `ResponsiveRow` (children side by side while they fit, each at least
  its width, then below one another), layouts both renderers give
  without script.
- `vector_shape.dart`: `VectorShape`, a drawing from the data of an svg
  path (a fill, an outline): a `CustomPaint` in Flutter, an inline `<svg>`
  in html.

`LayoutBuilder` (widgets layer) is exact in Flutter but **only an
approximation in html**: the page measures the box and builds again,
it gives **the width only** (`maxHeight` infinite), and **a page
rendered on the server gets an assumed 800px width**, then jumps when
its script starts. Read its doc comment before using it; an indexed
page uses `ResponsiveGrid` or `ResponsiveRow` instead.
- `funi_ui_web.dart`: `DocumentHead`, the head of a web page (Flutter
  passes its child through).
- `services.dart`: `Clipboard`, and `LogicalKeyboardKey` (the keys of a
  `CallbackShortcuts`).
- `url_launcher.dart`: `launchUrl`, as url_launcher's (a new tab on the
  web, the browser of the device in Flutter; `javascript:` refused).
- `gen_l10n.dart`: `funiGenL10nSource`, for the files `flutter gen-l10n`
  generates.
- `funi_ui_renderer.dart`: the side of the renderers, not for app code.

## Agent skills

`skills/` holds [package skills](https://dart.dev/ai/package-skills) for a
coding agent working on an app that depends on this package (`dart run
skills@ get` installs them): `funi-ui-app` (the app and its widgets),
`funi-ui-theme` (theme, dark mode, fonts), `funi-ui-router` (urls, links),
`funi-ui-forms` (fields, forms, pickers), `funi-ui-l10n` (messages),
`funi-ui-web-pages` (the head, headings, responsive grid).
