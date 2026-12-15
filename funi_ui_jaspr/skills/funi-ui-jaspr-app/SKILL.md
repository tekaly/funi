---
name: funi-ui-jaspr-app
description: >-
  Use when running a funi_ui app as html in a browser through
  package:funi_ui_jaspr and jaspr in client mode: the runner app (pubspec
  with jaspr, jaspr_builder, build_web_compilers, the jaspr mode and the
  funi assets list), lib/main.client.dart, web/index.html, the base href,
  funiUiJaspr.runApp and its urlStrategy, funiUiJaspr.component in a jaspr
  site, jaspr serve and jaspr build, pruning the build with
  pruneFuniJasprBuild and funiJasprAssets (build.dart), fonts and assets
  of the shared package, browser only code (localStorage through
  universal_web). Not server rendering nor tests: see funi-ui-jaspr-server
  and funi-ui-jaspr-test.
---

# funi_ui_jaspr: running a funi app as html

`funi_ui_jaspr` turns funi widgets (the pure Dart `funi_ui` api) into html
with [jaspr](https://jaspr.site): real elements (`<button>`, `<input>`,
`<a>`, `<h1>`), laid out by css, styled as Material 3. The app itself lives
in a shared pure Dart package; the html side is a thin jaspr app in client
mode, compiled to JavaScript:

```dart
// my_app_jaspr_app/lib/main.client.dart
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:my_app/my_app.dart';

void main() => funiUiJaspr.runApp(const MyApp());
```

## Guidelines

### The runner app

* A Dart package next to the shared one. The packages of funi are not on
  pub.dev: depend on `funi_ui_jaspr` by git (the shared package on
  `funi_ui` the same way, `path: funi_ui`).

  ```yaml
  name: my_app_jaspr_app
  publish_to: none
  environment:
    sdk: ^3.12.0
  dependencies:
    # A caret: `jaspr build` refuses a constraint allowing the next minor.
    jaspr: ^0.24.0-beta.0
    my_app:
      path: ../my_app
    funi_ui_jaspr:
      git:
        url: https://github.com/tekaly/funi
        path: funi_ui_jaspr
  dev_dependencies:
    build_runner: ">=2.15.1"
    build_web_compilers: ">=4.8.11"
    jaspr_builder: ">=0.24.0-beta.0"
    jaspr_cli: ">=0.24.0-beta.0"
  jaspr:
    mode: client
  # The assets of the shared packages the build keeps.
  funi:
    assets:
      - packages/my_app/assets/
  ```
* `lib/main.client.dart` is the one line above (jaspr's entry point name
  in client mode). jaspr_builder generates `lib/main.client.options.dart`
  next to it: keep it in the repository, do not edit it. A build rewrites
  it (jaspr_builder beta.3: `ClientOptions(clients: _$clients)`, which an
  older jaspr rejects): in the funi repository, `git checkout --` it after
  a build (the funi README, Build).
* `web/index.html` is the page: an empty `<body>` and the script, named
  after the entry point.

  ```html
  <!DOCTYPE html>
  <html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My app</title>
    <script defer src="main.client.dart.js"></script>
  </head>
  <body></body>
  </html>
  ```
* `funiUiJaspr.runApp(app)` takes the funi root widget (a `MaterialApp` or
  a widget building one) and runs it in the `<body>`.
* Keep the browser-only code here: the implementations of the interfaces
  the shared package declares (a store on `localStorage`), given to the
  root widget. Use `package:universal_web/web.dart` (a dependency to add)
  for the DOM, so the app still compiles on the VM for its tests.

### Run and build

* Develop with `dart run jaspr_cli:jaspr serve` (jaspr's dev server, which
  rebuilds on a change). For hot reload with the state kept and DevTools,
  run the Flutter twin of the app.
* Build with `dart run jaspr_cli:jaspr build`: the site is `build/jaspr`
  (`index.html`, `main.client.dart.js`, what `web/` holds, and
  `packages/`).
* That `packages/` folder holds the `lib/` of every package of the app,
  Dart sources included. Prune it before publishing:
  `pruneFuniJasprBuild(buildPath: 'build/jaspr')` of
  `package:funi_ui_jaspr/build.dart` (a `dart:io` library for tools) removes
  the sources and build_runner's leftovers and keeps the files under the
  `funi: assets:` entries of the pubspec; it returns the kept files.
  `funiJasprAssets()` reads that list.
* The result is a static site: any static host serves it, from any folder
  (the urls of the page are relative).

### Urls

* `funiUiJaspr.runApp(app, urlStrategy: FuniUrlStrategy.path)` for a
  `MaterialApp.router` app whose host serves the page for every path; the
  default, `FuniUrlStrategy.hash` (`/#/news`), needs nothing.
* The path strategy needs a `<base href="/">` in the page (`/site/` when
  the app is served in a folder): the script and the assets then load from
  a deep url, and the route is the path less that folder.
* The page can enforce a strategy whatever the app asks for:
  `?url-strategy=hash` in its url, or `<meta name="url-strategy"
  content="hash">`. A host unable to serve every path so keeps the same
  build working.

### Assets and fonts

* An asset of the shared package (a file of its `lib/`) is served at
  `packages/<package>/<path in lib>`: what `Image.asset('assets/logo.webp',
  package: 'my_app')` asks for. List its folder (or the file) under `funi:
  assets:`, in Flutter's form, or the pruning removes it.
* Fonts are declared by the app (`MaterialApp(fonts: [FontAsset(...)])`):
  the renderer writes an `@font-face` per file. List the folder of the
  woff2 files (`FontAsset.web`) under `funi: assets:`, not the TTF one.
  Preload the one or two files of the first screen with a `<link
  rel="preload" as="font" type="font/woff2" crossorigin>` in the page.
* An app without a font is drawn in Roboto where the machine has it, in
  the system font elsewhere: declare a font for the same look everywhere.

### What the page is

* A `MaterialApp` writes the `<title>` (its `title`), `<html lang>` (its
  locale, resolved from the languages of the browser), the base css and a
  `div.funi-app` filling the window; a `Scaffold` body scrolls inside it,
  not the document. The theme follows `prefers-color-scheme` live, and
  `MediaQuery` the window size.
* Widgets are elements a browser and a screen reader know: buttons are
  `<button>`, fields `<input>` and `<textarea>`, a funi `Link` an `<a>`,
  the pickers a `<dialog>`. The class names (`funi-...`) are the
  renderer's own: do not style them from the page.
* A funi `StatefulWidget` keeps its state in a jaspr component; a funi key
  becomes `ValueKey<funi.Key>(key)` on its component.
* A class extending funi's `Widget` directly (not stateless, stateful or
  one of funi's own) throws an `UnsupportedError`.
* A `LayoutBuilder` is a box as wide as allowed (`div.funi-layout`),
  measured once in the page then by a `ResizeObserver`: its builder
  runs with the window's width first, then with the width found,
  before the paint. The width only: `maxHeight` is infinite. In a
  parent as wide as its content (a `Column` in a `Center`, a `Stack`,
  a `Wrap`) the width found is not Flutter's. A test reads it after
  an animation frame (`layout_builder_browser_test.dart`).
* `funiUiJaspr.component(app)` is the jaspr component of the app, for a
  jaspr site that mounts it itself or a test; `location:`, `urlStrategy:`
  and `basePath:` say where a router app starts without a browser.

## Examples

### A router app with the path strategy and a store in the browser

```dart
// my_app_jaspr_app/lib/main.client.dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Declared in the shared package: where a setting is kept.
abstract interface class SettingStore {
  String? read();
  void write(String? value);
}

/// The local storage of the browser.
class LocalStorageStore implements SettingStore {
  const LocalStorageStore(this.key);

  final String key;

  @override
  String? read() => web.window.localStorage.getItem(key);

  @override
  void write(String? value) => value == null
      ? web.window.localStorage.removeItem(key)
      : web.window.localStorage.setItem(key, value);
}

/// The root widget of the shared package.
class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.themeStore});

  final SettingStore themeStore;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'My app',
    themeMode: themeStore.read() == 'dark' ? ThemeMode.dark : ThemeMode.system,
    home: const Scaffold(body: Center(child: Text('Hello'))),
  );
}

void main() => funiUiJaspr.runApp(
  const MyApp(themeStore: LocalStorageStore('theme')),
  // For a MaterialApp.router app; the page then has a <base href>.
  urlStrategy: FuniUrlStrategy.path,
);
```

```html
<head>
  <base href="/">
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>My app</title>
  <link rel="preload" href="packages/my_theme/fonts/web/Poppins-Regular.latin.woff2"
        as="font" type="font/woff2" crossorigin>
  <script defer src="main.client.dart.js"></script>
</head>
```

### The build tool: tool/build.dart of the runner app

`dev_build` (its `Shell` runs the commands) is a dev dependency.

```dart
import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui_jaspr/build.dart';

/// Builds the site in build/jaspr.
Future<void> main(List<String> arguments) async {
  if (arguments.isNotEmpty) {
    stderr.writeln('Unknown arguments: ${arguments.join(' ')}');
    exit(64);
  }
  await Shell().run('dart run jaspr_cli:jaspr build');
  // The Dart sources and build_runner's leftovers out, the assets of
  // `funi: assets:` kept.
  final assets = await pruneFuniJasprBuild(buildPath: 'build/jaspr');
  stdout.writeln('assets: ${assets.isEmpty ? 'none' : assets.join(', ')}');
  // What the pubspec declares.
  stdout.writeln('declared: ${funiJasprAssets().join(', ')}');
}
```

### The same app in a jaspr component

```dart
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart';

/// A jaspr component showing a funi app: what `funiUiJaspr.runApp` mounts.
class FuniHost extends StatelessComponent {
  const FuniHost({super.key});

  @override
  Component build(BuildContext context) => funiUiJaspr.component(
    const funi.MaterialApp(
      title: 'Embedded',
      home: funi.Scaffold(body: funi.Center(child: funi.Text('funi'))),
    ),
  );
}
```

## Common mistakes

* `jaspr build` stops on the jaspr constraint: `jaspr: ">=0.24.0-beta.0"`
  allows the next minor. Write a caret, `^0.24.0-beta.0`.
* A blank page and a 404 on `main.client.dart.js`: the entry point is not
  `lib/main.client.dart`, or `jaspr: mode: client` is missing.
* Images or fonts are 404 once deployed but fine with `jaspr serve`: their
  folder is not under `funi: assets:`, the pruning removed them.
* The published site exposes `.dart` files under `packages/`: the build
  was not pruned.
* A deep url (`/news/42`) shows a page without style or script: no `<base
  href>` with the path strategy. A 404 there: the host does not serve the
  page for every path; use the hash strategy.
* `import 'dart:html'` or `package:web` in the shared package: its VM
  tests and the server rendering no longer compile. Keep browser code in
  the runner app, behind an interface, with `universal_web`.
* `import 'package:funi_ui_jaspr/build.dart'` (or `server.dart`) from
  `lib/main.client.dart`: `dart:io` does not compile to JavaScript. They
  are for `tool/`.
* The document does not scroll (`window.scrollY` stays 0): the app box
  fills the window and the body of the `Scaffold` scrolls.

## More

* [funi-ui-jaspr-server](../funi-ui-jaspr-server/SKILL.md): the pages
  rendered to html files, then hydrated;
  [funi-ui-jaspr-test](../funi-ui-jaspr-test/SKILL.md): tests on the VM
  and in a browser.
* The skills of `funi_ui` (the widgets, the theme and its fonts, the
  router, forms, localization, web pages) and of `funi_ui_flutter` (the
  Flutter twin of the app).
* The README and `doc/design.md` of https://github.com/tekaly/funi.
