---
name: funi-ui-flutter-app
description: >-
  Use when running a funi_ui app with Flutter through package:funi_ui_flutter
  or putting funi widgets in a Flutter app: the runner app (pubspec, git
  dependencies, lib/main.dart), funiUiFlutter.runApp and its urlStrategy
  (FuniUrlStrategy.hash or path on the web), the assets and fonts of the
  shared package, funiUiFlutter.loadFonts, the platform folders, the web
  build tool of build.dart (ensureFuniFlutterWeb, FuniFlutterWebHead),
  FuniWidget in an existing Flutter app with its theme and locale, the
  converters (funiThemeData, flutterThemeData, funiLocale, flutterLocale),
  and why the Flutter classes are those of package:material_ui. Not the
  widget tests: see funi-ui-flutter-test.
---

# funi_ui_flutter: running a funi app with Flutter

`funi_ui_flutter` turns funi widgets (the pure Dart `funi_ui` api) into
Flutter widgets: a funi `FilledButton` is Flutter's `FilledButton`, a funi
`StatefulWidget` a Flutter one holding its state. A funi app so runs on
every Flutter platform, with hot reload and DevTools. The app itself lives
in a shared pure Dart package; the Flutter side is a thin runner app:

```dart
// my_app_flutter_app/lib/main.dart
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:my_app/my_app.dart';

void main() => funiUiFlutter.runApp(const MyApp());
```

## Guidelines

### The runner app

* A Flutter app package next to the shared one, depending on it, on
  `flutter` and on `funi_ui_flutter`. The packages are not on pub.dev:
  depend on them by git.

  ```yaml
  name: my_app_flutter_app
  publish_to: none
  environment:
    sdk: ^3.12.0
    flutter: ">=3.38.0"
  dependencies:
    flutter:
      sdk: flutter
    my_app:
      path: ../my_app
    funi_ui_flutter:
      git:
        url: https://github.com/tekaly/funi
        path: funi_ui_flutter
  dev_dependencies:
    flutter_test:
      sdk: flutter
  flutter:
    uses-material-design: true
    assets:
      - packages/my_app/assets/
  ```

  The shared package depends on `funi_ui` the same way (`path: funi_ui`).
* `uses-material-design: true` is required: funi's `Icons` are drawn with
  Flutter's Material icon font.
* `lib/main.dart` is the one line above. `funiUiFlutter.runApp(app)` takes
  the funi root widget (a `MaterialApp` or a widget building one), not a
  Flutter widget. Do what must happen before the first frame in an async
  `main`, before it (`WidgetsFlutterBinding.ensureInitialized()`, opening a
  store, `loadFonts`).
* Keep the Flutter-only code here: the implementations of the interfaces
  the shared package declares (preferences, files, a plugin), given to the
  root widget.
* Create a platform folder when it is needed, from the app folder:
  `flutter create --platforms linux .` (or `android`, `ios`, `macos`,
  `windows`, `web`), then `flutter run -d linux`. The app needs what any
  Flutter app does: the INTERNET permission on Android and the
  `com.apple.security.network.client` entitlement on macOS for
  `Image.network`.

### Assets and fonts

* The assets of the shared package (files of its `lib/`) are declared
  here, as package assets: `- packages/my_app/assets/` for
  `my_app/lib/assets/`. A funi `Image.asset('assets/logo.webp', package:
  'my_app')` then loads.
* Fonts are declared by the app in `MaterialApp(fonts: [FontAsset(...)])`,
  not in a `flutter: fonts:` section; list the folder of the TTF or OTF
  files as assets (`- packages/my_theme/fonts/`). The woff2 files of
  `FontAsset.web` are for html: leave their folder out.
* The fonts load at the first build without waiting, so the first frames
  are in the platform font. `await funiUiFlutter.loadFonts(fonts)` before
  `runApp` to start in them. A file that does not load is reported once
  (`FlutterError.reportError`), the future completes anyway.

### The web build

* `funiUiFlutter.runApp(app, urlStrategy: FuniUrlStrategy.path)` for a
  `MaterialApp.router` app whose host serves the page for every path;
  the default is `FuniUrlStrategy.hash` (`/#/news`). The page can enforce
  one whatever the app asks: `?url-strategy=hash` in its url, or `<meta
  name="url-strategy" content="hash">`. It only matters on the web.
* `web/` can be left out of the repository and created by a build tool:
  `ensureFuniFlutterWeb` of `package:funi_ui_flutter/build.dart` (a
  `dart:io` library for tools, never imported by the app) creates it when
  missing from a throwaway `flutter create` project, then writes the head
  (`FuniFlutterWebHead`: title, description, name, noIndex, themeColor) in
  `web/index.html` and `web/manifest.json` at each run. `iconsPath:` names
  a folder laid out as `web/` (`favicon.png`, `icons/Icon-192.png`,
  `Icon-512.png`, `Icon-maskable-192.png`, `Icon-maskable-512.png`) copied
  over the template's icons at each run: the app's icon, not Flutter's.
  `robotsTxt:` of the head (`funiRobotsTxtAllowAll`) writes
  `web/robots.txt`: give one to an app served at the root of an
  address, a host serving the app page for every missing path (the
  usual `** → /index.html` rewrite) would answer crawlers with the page.
* A Flutter web page is a canvas: search engines read its head only. For
  pages that must be indexed, render the same funi app as html with
  `funi_ui_jaspr`, and give this build `noIndex: true`.

### funi widgets in a Flutter app

* `FuniWidget(const SomeFuniWidget())` is a Flutter widget: put it
  anywhere in a Flutter tree. The funi widgets below see the theme of the
  app (`Theme.of`: its color scheme and type scale, converted), its
  locale, its brightness and its size. `theme:` gives them a funi theme
  instead, `localizationsDelegates:` the delegates of their own messages.
* `funiUiFlutter.widget(widget)` is the same `FuniWidget`, with the
  platform services (the clipboard) set: use it for a whole funi app
  (a test, a funi app shown by a Flutter shell).
* The Flutter app must be built with `package:material_ui/material_ui.dart`
  (pub.dev), the Material library this renderer uses: its `MaterialApp`,
  `Theme` and `Icons`. A `Theme` of `package:flutter/material.dart` is
  another class, which the funi widgets do not see.
* The other way is not possible: a Flutter widget cannot be a child of a
  funi widget. Split the screen so the funi parts are leaves, or build the
  feature in funi.
* Converters, for code on the border: `funiThemeData(m.ThemeData)`,
  `flutterThemeData(funi.ThemeData)`, `funiLocale(m.Locale)`,
  `flutterLocale(funi.Locale)`, `funiButtonStyleOrNull`,
  `flutterButtonStyleOrNull`.

### What the renderer does

* A funi `StatelessWidget` or `StatefulWidget` is a Flutter element of its
  own: its state survives rebuilds and hot reload (`reassemble` is
  called), `GlobalKey<FormState>` works, DevTools shows the native tree.
* A funi key becomes `ValueKey<funi.Key>(key)` on the native widget.
* The theme is the funi `ThemeData` converted, with the standard visual
  density on every platform (the sizes html has); the locale and the
  brightness are the device's unless the app sets them.
* A funi `Link` is url_launcher's; a link to a route of the app is given
  to the `Router`.
* A class extending funi's `Widget` directly (neither stateless, stateful
  nor one of funi's own) throws an `UnsupportedError` when built.

## Examples

### An async main: the fonts loaded, the path url strategy

```dart
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

const fonts = [
  FontAsset('Poppins', 'packages/my_theme/fonts/Poppins-Regular.ttf'),
  FontAsset(
    'Poppins',
    'packages/my_theme/fonts/Poppins-Bold.ttf',
    weight: FontWeight.w700,
  ),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The first frame is in the fonts of the app.
  await funiUiFlutter.loadFonts(fonts);
  funiUiFlutter.runApp(
    MaterialApp(
      theme: ThemeData(fontFamily: 'Poppins'),
      fonts: fonts,
      home: const Scaffold(body: Center(child: Text('Hello'))),
    ),
    // For a MaterialApp.router app on a host serving every path.
    urlStrategy: FuniUrlStrategy.path,
  );
}
```

### A funi widget in an existing Flutter app

```dart
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

/// A funi widget, as a shared package exports it.
class PriceTag extends funi.StatelessWidget {
  const PriceTag(this.price, {super.key});

  final String price;

  @override
  funi.Widget build(funi.BuildContext context) {
    // The theme of the Flutter app, converted.
    final theme = funi.Theme.of(context);
    return funi.Container(
      padding: const funi.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: funi.BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: funi.BorderRadius.circular(8),
      ),
      child: funi.Text(price, style: theme.textTheme.labelLarge),
    );
  }
}

void main() => m.runApp(
  m.MaterialApp(
    theme: m.ThemeData(
      colorScheme: m.ColorScheme.fromSeed(seedColor: const m.Color(0xFF1F7A4D)),
    ),
    home: m.Scaffold(
      appBar: m.AppBar(title: const m.Text('A Flutter screen')),
      body: const m.Column(
        children: [
          m.Text('A Flutter text'),
          FuniWidget(PriceTag('12 €')),
          // With a funi theme of its own.
          // FuniWidget(PriceTag('12 €'), theme: myFuniTheme),
        ],
      ),
    ),
  ),
);

/// A funi theme from a Flutter one, and back.
funi.ThemeData roundTrip(m.ThemeData theme) =>
    funiThemeData(flutterThemeData(funiThemeData(theme)));
```

### The web build tool: tool/build.dart of the runner app

`dev_build` (its `Shell` runs the commands) is a dev dependency.

```dart
import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui_flutter/build.dart';

const webHead = FuniFlutterWebHead(
  title: 'My app',
  description: 'What my app does, in a sentence.',
  themeColor: '#1F7A4D',
  // noIndex: true when an html twin of the app is the indexed one.
);

/// Builds the app for the web in build/web.
Future<void> main(List<String> arguments) async {
  if (arguments.isNotEmpty) {
    stderr.writeln('Unknown arguments: ${arguments.join(' ')}');
    exit(64);
  }
  // Creates web/ when missing, writes the head each time.
  await ensureFuniFlutterWeb(head: webHead, create: _createWeb);
  await Shell().run('flutter build web --release --wasm');
  stdout.writeln('build/web');
}

/// A throwaway Flutter project of the name of the app, web only: its web/
/// becomes the app's.
Future<void> _createWeb(String project) async {
  await Shell().run(
    'flutter create --no-pub --platforms web --org com.example '
    '--project-name my_app_flutter_app ${shellArgument(project)}',
  );
}
```

### More examples

[references/examples.md](references/examples.md):
* a store of the shared package, implemented by the runner app

## Common mistakes

* `The argument type 'MyApp' can't be assigned to 'Widget'` in Flutter's
  `runApp`: a funi widget is not a Flutter one. Call
  `funiUiFlutter.runApp`, or wrap it in a `FuniWidget`.
* The icons are empty boxes: `uses-material-design: true` is missing.
* `Unable to load asset: packages/my_app/assets/...`: the folder of the
  shared package is not under `flutter: assets:` of the runner app, or the
  key has a `lib/` in it.
* The app starts in another font and jumps: the fonts load during the
  first frames. Await `funiUiFlutter.loadFonts` before `runApp`.
* A `FuniWidget` ignores the theme of the app: the app is built with
  `package:flutter/material.dart`. Import
  `package:material_ui/material_ui.dart` for its `MaterialApp` and `Theme`.
* `import 'package:funi_ui_flutter/build.dart'` in `lib/`: it uses
  `dart:io`, the web build fails. It is for `tool/`.
* A deep url of a web build is a 404 with the path strategy: the host does
  not serve `index.html` for every path. Use the hash strategy there.

## More

* [funi-ui-flutter-test](../funi-ui-flutter-test/SKILL.md): widget tests
  of a funi app with flutter_test.
* The skills of `funi_ui` (the widgets, the theme and its fonts, the
  router, forms, localization) and of `funi_ui_jaspr` (the html twin of
  the app).
* The README and `doc/design.md` of https://github.com/tekaly/funi.
