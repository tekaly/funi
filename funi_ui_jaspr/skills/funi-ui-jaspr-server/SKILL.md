---
name: funi-ui-jaspr-server
description: >-
  Use when rendering a funi_ui app to html on the Dart VM with
  package:funi_ui_jaspr/server.dart, for a static site or a server
  answering with pages that search engines and link previews read:
  renderFuniPage (location, base, urlStrategy, scripts, head), the title,
  the lang and the head taken from the app (MaterialApp.title, locale,
  DocumentHead), a page per language or per route, hydration by the jaspr
  client build of the same app, a build tool writing the pages over
  build/jaspr (index.html, a 404 page, a sitemap), extra head elements
  (icons, font preloads), and what a server does not know (the window
  size, dark mode, the browser language). Not the client app itself: see
  funi-ui-jaspr-app.
---

# funi_ui_jaspr: pages rendered on a server

`renderFuniPage` of `package:funi_ui_jaspr/server.dart` renders a funi app
on the Dart VM and returns the whole html page as a string: the widgets as
elements, the styles, the head. A search engine or a link preview reads it
without running a script; a visitor sees it before the script loads. The
client script, the usual jaspr build of the same app, then hydrates the
page: jaspr reuses the nodes, and the app is live.

```dart
import 'dart:io';

import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_web.dart';
import 'package:funi_ui_jaspr/server.dart';

/// The root widget of the shared package: the same on the server and in
/// the client script.
class SiteApp extends StatelessWidget {
  const SiteApp({super.key, required this.language});

  final String language;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'My site',
    locale: Locale(language),
    supportedLocales: const [Locale('en'), Locale('fr')],
    home: DocumentHead(
      title: language == 'fr' ? 'Mon site' : 'My site',
      description: 'A site rendered on a server.',
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Semantics(
              headingLevel: 1,
              child: Text(language == 'fr' ? 'Bonjour' : 'Hello'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Writes index.html and fr/index.html in build/jaspr, next to the client
/// build. Run from the folder of the jaspr app.
Future<void> main() async {
  const pages = [('en', 'index.html'), ('fr', 'fr/index.html')];
  for (final (language, path) in pages) {
    final html = await renderFuniPage(
      SiteApp(language: language),
      // The urls of the page (the script, the fonts) start at the root.
      base: '/',
      scripts: const ['main.client.dart.js'],
    );
    File('build/jaspr/$path')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(html);
  }
}
```

## Guidelines

### Setup

* The packages are not on pub.dev: the jaspr app depends on
  `funi_ui_jaspr` by git (`url: https://github.com/tekaly/funi`, `path:
  funi_ui_jaspr`), the shared package on `funi_ui` the same way.
* `server.dart` is a VM library (`dart:io`): import it from a tool
  (`tool/build_site.dart`), a test or a server, never from
  `lib/main.client.dart`.
* The jaspr app stays a client mode app (`jaspr: mode: client`): the tool
  renders the pages, jaspr only builds the script.
* jaspr looks for the folder of its project before it renders: the
  folder of a compiled executable (`dart compile exe`, `dart build cli`:
  a deployed server needs nothing more), else the first folder holding a
  `pubspec.yaml` from the script up, then from the current folder up (a
  tool or a test of the jaspr app). A script, a kernel file or an aot
  snapshot run where there is none: compile it with
  `-Djaspr.dev.web=<a folder>` (it need not exist), or `renderFuniPage`
  throws a `StateError`.

### renderFuniPage

* `Future<String> renderFuniPage(app, {location, base, urlStrategy,
  scripts, head})`: one call per page, each with the app in the state of
  that page (its language, its route, its content).
* The page takes from the app its `<title>` (`MaterialApp.title`, or the
  `title` of a `DocumentHead`), its `<html lang>` (`MaterialApp.locale`,
  else the first of `supportedLocales`) and what a `DocumentHead` holds
  (description, canonical, alternates, Open Graph, JSON-LD).
* `location:` is the route of a `MaterialApp.router` app (`Uri(path:
  '/news/42')`, `/` by default); `urlStrategy:` must be the one the client
  script runs with, so the links to routes are written the same (`#/news`
  or `/news`).
* `base:` writes a `<base href>`: give it for any site with pages in
  folders (`fr/index.html`), whose script and assets are at the root. It
  is also the folder of the app for the path strategy (`/site/`).
* `scripts:` are written deferred; the client script is
  `main.client.dart.js`. A page that needs no script (a 404 page) gets
  none and stays plain html.
* `head:` adds jaspr components to the head: `d.link`, `d.meta` of
  `package:jaspr/dom.dart` (an icon, a theme color, font preloads).
* The fonts of `MaterialApp.fonts` are written as `@font-face` rules in
  the page: their files must be in the site (`funi: assets:` of the jaspr
  app).

### Hydration

* The client script must build the same tree as the server did: the same
  root widget with the same arguments. Give the script what the server
  knew: read the language from the page (`<html lang>`), pass build
  constants with `--dart-define-client=key=value` on `jaspr build`, embed
  small data in the page. A different tree is not an error: the nodes are
  replaced and the page flashes.
* Load content before rendering: the server renders the first build only.
  A widget that loads in `initState` and shows a spinner is rendered as a
  spinner. Give the app its content as a constructor argument, on both
  sides.
* Build order of a static site: `jaspr build` (the script and the assets
  in `build/jaspr`), `pruneFuniJasprBuild`, then write the rendered pages
  over it (`index.html` replaces the empty page of `web/`).

### What the server does not know

* The window: `MediaQuery.sizeOf` is 800 x 600. A layout switched on the
  width moves at hydration: use `ResponsiveGrid`, `ResponsiveRow`
  (`package:funi_ui/responsive.dart`), `Wrap`, `Expanded`, max widths.
* The size of a box: a `LayoutBuilder` gets the window's width (800),
  never the width of its box, and changes at hydration. Not in a
  server-rendered page.
* The brightness: the light theme is rendered; a dark browser switches at
  hydration when the app has a `darkTheme`.
* The language of the visitor: render a page per language at its own url
  and link them (`DocumentHead.alternates`, a `Link` to the other page);
  do not resolve the language in the script of a rendered page.
* A lazy list (`ListView.builder`) renders its first 20 items; the rest
  comes in the browser. Put what must be indexed in a `ListView` of
  children or in the first items.
* No browser api: the shared package must compile on the VM (no
  `dart:html`, no `package:web`), stores are the server's own.

## Examples

### A build tool: the client build, then the pages, a 404 and a sitemap

`dev_build` (its `Shell` runs the commands) and `path` are dev
dependencies of the jaspr app.

```dart
import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui_jaspr/build.dart';
import 'package:funi_ui_jaspr/server.dart';
import 'package:jaspr/dom.dart' as d;
import 'package:jaspr/jaspr.dart' show Component;
import 'package:path/path.dart' as p;

const siteUrl = 'https://example.com/';
final buildPath = p.join('build', 'jaspr');

/// Stands for the root widget of the shared package.
Widget siteApp(String language, {bool notFound = false}) => MaterialApp(
  title: notFound ? 'Not found' : 'My site',
  locale: Locale(language),
  supportedLocales: const [Locale('en'), Locale('fr')],
  home: Scaffold(body: Center(child: Text(notFound ? '404' : language))),
);

/// More of the head of every page.
List<Component> get headExtras => const [
  d.link(rel: 'icon', href: 'favicon.svg', type: 'image/svg+xml'),
  d.meta(name: 'theme-color', content: '#1F7A4D'),
  d.link(
    rel: 'preload',
    href: 'packages/my_theme/fonts/web/Poppins-Regular.latin.woff2',
    attributes: {'as': 'font', 'type': 'font/woff2', 'crossorigin': ''},
  ),
];

Future<Map<String, String>> renderSite() async => {
  for (final (language, path) in [('en', ''), ('fr', 'fr/')])
    '${path}index.html': await renderFuniPage(
      siteApp(language),
      base: '/',
      scripts: const ['main.client.dart.js'],
      head: headExtras,
    ),
  // No script: nothing to do there.
  '404.html': await renderFuniPage(
    siteApp('en', notFound: true),
    base: '/',
    head: headExtras,
  ),
  'sitemap.xml':
      '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
      '<url><loc>$siteUrl</loc></url>\n'
      '<url><loc>${siteUrl}fr/</loc></url>\n'
      '</urlset>\n',
  'robots.txt': 'User-agent: *\nAllow: /\nSitemap: ${siteUrl}sitemap.xml\n',
};

Future<void> main() async {
  // The script and the assets, then the Dart sources out of the build.
  await Shell().run(
    'dart run jaspr_cli:jaspr build '
    '--dart-define-client=${shellArgument('siteUrl=$siteUrl')}',
  );
  await pruneFuniJasprBuild(buildPath: buildPath);
  // The pages, over the build.
  for (final MapEntry(key: path, value: content)
      in (await renderSite()).entries) {
    File(p.joinAll([buildPath, ...p.posix.split(path)]))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }
  stdout.writeln(buildPath);
}
```

### The client script hydrating the page, in its language

```dart
// lib/main.client.dart of the jaspr app
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// What the build gave: the same value the server rendered with.
const siteUrl = String.fromEnvironment('siteUrl');

/// Stands for the root widget of the shared package.
Widget siteApp(String language) => MaterialApp(
  title: 'My site',
  locale: Locale(language),
  supportedLocales: const [Locale('en'), Locale('fr')],
  home: Scaffold(body: Center(child: Text(language))),
);

void main() => funiUiJaspr.runApp(
  // The language of the page rendered: the same tree, its nodes reused.
  siteApp(web.document.documentElement?.getAttribute('lang') ?? 'en'),
);
```

### More examples

[references/examples.md](references/examples.md):
* a page of a router app, checked as a search engine reads it

## Common mistakes

* `Bad state: renderFuniPage: jaspr found no project folder`: a script
  (or a kernel file, an aot snapshot) runs where no `pubspec.yaml` is
  found from it or from the current folder up. Run it from the jaspr
  app, compile it to an executable, or add
  `-Djaspr.dev.web=<a folder>`.
* The page flashes when the script starts: the client builds another tree
  (another language, content loaded later, a layout from the real window
  width, the dark theme). Give both sides the same inputs and use layouts
  css computes.
* `fr/index.html` has no style or does not start: no `base:`, so
  `main.client.dart.js` and `packages/...` are looked up under `fr/`.
* The links of a rendered router page are `#/news` while the app runs with
  the path strategy (or the reverse): `urlStrategy:` not given to
  `renderFuniPage`.
* The rendered page is a spinner: the content is loaded in `initState`.
  Load it in the tool and pass it to the app.
* `import 'package:funi_ui_jaspr/server.dart'` in the client entry point:
  `dart:io` does not compile to JavaScript.
* The pages are overwritten by the next `jaspr build`: render after the
  build, in the same tool.

## More

* [funi-ui-jaspr-app](../funi-ui-jaspr-app/SKILL.md): the client app, its
  build and `pruneFuniJasprBuild`;
  [funi-ui-jaspr-test](../funi-ui-jaspr-test/SKILL.md): tests of the
  components on the VM.
* The skills of `funi_ui`: the head, the headings and the layouts of a
  page (web pages), the urls (router), the languages (localization).
* The README (the site example) of https://github.com/tekaly/funi.
