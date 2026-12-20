# funi

A Flutter-like UI api in pure Dart (`funi_ui`), rendered by Flutter
(`funi_ui_flutter`) or by jaspr as html (`funi_ui_jaspr`). The goal: build
a jaspr web app (light html, 71 KB first load for the counter, its font
included) while developing it with the Flutter tools on the host (desktop
run, hot reload, DevTools, debugger), and optionally ship the same code
natively with Flutter.

The api is Flutter's own names and semantics: a Flutter screen moves to
funi with a change of import. funi has no element tree of its own: each
renderer hosts the funi widgets in its native one (Flutter's, jaspr's).

Experimental: the api follows Flutter's names, the set of widgets grows,
no pub.dev release yet.

## Live demos

The same app code each time, as html (jaspr) and painted by Flutter (wasm):

- the landing site of funi, html, indexed: https://funi.wannahub.net/
  (French: https://funi.wannahub.net/fr/)
- the counter:
  [html](https://funi-counter.wannahub.net/),
  [Flutter](https://funi-counter-flutter.wannahub.net/)
- Sylvora, a fictional nature and culture place:
  [html](https://funi-sylvora.wannahub.net/),
  [Flutter](https://funi-sylvora-flutter.wannahub.net/)
- Brumaverger, a fictional orchard shop:
  [html](https://funi-shop.wannahub.net/),
  [Flutter](https://funi-shop-flutter.wannahub.net/)
- the playground, every widget:
  [html](https://funi-playground.wannahub.net/),
  [Flutter](https://funi-playground-flutter.wannahub.net/)
- the audio demo, track players with their waveform (funi_audio):
  [html](https://funi-audio.wannahub.net/),
  [Flutter](https://funi-audio-flutter.wannahub.net/)
- the dev builds of each demo, newer at times:
  `https://tkhostelio-dev.web.app/exp/funi_ui_<jaspr|flutter>_<demo>/`
  (`counter`, `sylvora`, `shop`, `playground`, `audio`)
- the landing site, dev builds (`noindex`):
  [html](https://tkhostelio-dev.web.app/exp/funi_site/),
  [Flutter](https://tkhostelio-dev.web.app/exp/funi_site_flutter/)

## Packages

| Package | Role |
|---|---|
| `funi_ui` | the api, pure Dart: framework, painting, theme, primitives |
| `funi_ui_flutter` | the Flutter renderer (material_ui): `funiUiFlutter` |
| `funi_ui_jaspr` | the jaspr renderer (html + css): `funiUiJaspr` |
| `funi_markdown` | markdown texts as funi widgets: `MarkdownBody` |
| `funi_audio` | track players, pure Dart: one playback per track, mini players with a waveform, the player bar; the browser backend |
| `funi_audio_flutter` | the native backend of `funi_audio` (just_audio): `funiAudioFlutter.install()` |

An app is a pure Dart package written against `funi_ui`, plus one line
per renderer:

```dart
// example/funi_counter_flutter_app/lib/main.dart
void main() => funiUiFlutter.runApp(const CounterApp());

// example/funi_counter_jaspr_app/lib/main.client.dart
void main() => funiUiJaspr.runApp(const CounterApp());
```

`funiUiFlutter` and `funiUiJaspr` are the single object of each platform
(`FuniUi`: `name`, `runApp`); they also convert a funi widget into a native
one to embed it (`funiUiFlutter.widget(w)`, `funiUiJaspr.component(w)`).

Two libraries, as Flutter's `widgets.dart` and `material.dart`:

- `package:funi_ui/funi_ui.dart`: the widgets layer (framework, painting,
  layout, text, icons data, `MediaQuery`, `Localizations`, routing);
- `package:funi_ui/funi_ui_material.dart`: Material on top, and the
  widgets layer re-exported: `MaterialApp`, `Scaffold`, `AppBar`, `Card`,
  `ListTile`, `Divider`, `FloatingActionButton`, `Material`, `InkWell`,
  the buttons, `TextField`/`InputDecoration`, `TextFormField`, `Checkbox`,
  `Switch`, `Theme`/`ThemeData`/`ColorScheme`/`TextTheme`, the component
  themes, `Icons`, `GlobalMaterialLocalizations`. An app imports this one.

The whole list of widgets, and how each one is rendered on both sides:
`doc/design.md` §3 and §5.

`LayoutBuilder` is exact in Flutter and **only an approximation in
html**: css has no constraints, so the page measures the box after a
build and builds it again. It gives **the width only** (`maxHeight`
is always infinite there), and **it cannot work on a page rendered on
the server**: the server has no box to measure, so the html (the
one search engines read) is built for an assumed window of 800px and
jumps to another layout when the script starts on a phone. Use it
in an app; lay an indexed page out with css (`ResponsiveGrid`,
`ResponsiveRow`, `Wrap`, `Expanded`, max widths). The details are in its doc comment.

### Using it from git

No pub.dev release yet: take the packages from git. The shared app
package depends on `funi_ui` only:

```yaml
dependencies:
  funi_ui:
    git:
      url: https://github.com/tekaly/funi
      path: funi_ui
```

Its Flutter app adds `funi_ui_flutter`, its jaspr app `funi_ui_jaspr`, the
same way with their paths:

```yaml
dependencies:
  funi_ui_flutter:
    git:
      url: https://github.com/tekaly/funi
      path: funi_ui_flutter
```

```yaml
dependencies:
  funi_ui_jaspr:
    git:
      url: https://github.com/tekaly/funi
      path: funi_ui_jaspr
```

## Examples

Each example is a shared app package (pure Dart, written against
`funi_ui`: no Flutter, no jaspr), a Flutter app (`_flutter_app`) and a
jaspr app (`_jaspr_app`). They are all drawn in Poppins, from one
package of fonts (`example/funi_demo_fonts`, see Themes and fonts).

### The counter

`example/funi_counter/lib/src/counter_app.dart` is the `flutter create`
counter template with `import 'package:funi_ui/funi_ui_material.dart';`
(and the names `CounterApp`, `CounterHomePage`). Its two apps are the one
line mains above.

### Sylvora

`example/funi_sylvora` is the home, the news list, a news article (rich
text: bold, italic, links) and the menu (list tiles) of Sylvora, a
**fictional** nature and culture place (a garden, workshops, residencies in
an old mill by a river), with its own look (green bars, cards, chips, the
bottom tab bar), bundled content and images. Each screen has its url
(`/actualites/<id>`, the path url strategy), browser back and forward
included. The other tabs show a placeholder. Its Flutter app (the jaspr
one is the same call on `funiUiJaspr`, with stores keeping the choices of
the menu in the local storage of the browser):

```dart
// example/funi_sylvora_flutter_app/lib/main.dart
void main() =>
    funiUiFlutter.runApp(const SylvoraApp(), urlStrategy: FuniUrlStrategy.path);
```

`FuniUrlStrategy.hash` (`/#/actualites/<id>`, the default) works on any
static host; the path one needs a host serving the page for every path of
the app, and a `<base href>` in the page. The page can enforce either:
`?url-strategy=hash`, `<meta name="url-strategy" content="hash">`
(`doc/design.md` §5.2).

Its logo is an asset of the package (`Image.asset`), its news list a
lazy `ListView.builder`. It speaks French and English (the language of
the browser or the device, or the one chosen in the menu), light or dark
(the device's, or the menu's choice: a `SylvoraPalette` theme extension).
The jaspr build is 323 KB of js (86 KB brotli, 103 KB gzip). What it does
and what is missing: `doc/sylvora_demo.md`.

### The shop

`example/funi_shop` is Brumaverger, a **fictional** orchard shop (jams,
juices, honey from an orchard that does not exist): a catalog in a
responsive grid with its aisles (chips), a product page (its format and
quantity in two `DropdownMenu`s), a cart (quantities, removal, totals), a
checkout form (name, email, pickup or home delivery, the address) and a
thank you page. Each page at its path, the path url strategy:

```
/                        the catalog
/category/<aisle>        spreads, drinks, pantry
/product/<id>            /product/quince-jam
/cart  /checkout  /thanks
```

A demo: the checkout asks for no payment, a note says nothing is sent and
nothing is paid, the order stays in the app. The product pictures are
drawn with boxes (a jar, a bottle, a bag), no image. English and French
(the browser's or the device's, or the top bar's choice); the jaspr app
keeps the language and the cart in the local storage of the browser
(`ShopCartStore`), the Flutter app in memory. The product cards are links
(`Link`: an `<a href>` in html, followed in place). Its Flutter app:

```dart
// example/funi_shop_flutter_app/lib/main.dart
void main() =>
    funiUiFlutter.runApp(const ShopApp(), urlStrategy: FuniUrlStrategy.path);
```

The jaspr build is 395 KB of js (122 KB gzip).

### The playground

`example/funi_playground` shows every funi widget, one page each (text,
icons, images, a drawn shape, Row and Column, boxes, Container, Wrap,
Stack, LayoutBuilder, the responsive grid and row, scrolling and
`Scrollable.ensureVisible`, lazy lists, Scaffold, Material, ListTile,
Divider, the progress indicators, the buttons, text fields,
DropdownMenu, checkboxes and switches, a contact form, a registration
form, gestures and the mouse cursors, keyboard shortcuts and the focus,
files (open, save, drop), the effects (opacity, transforms, out of the
pointer) and the implicit animations, ListenableBuilder, Theme,
MediaQuery, Localizations, Link, the clipboard, Semantics, Markdown),
the color roles of the theme and its type scale. Its
settings page chooses one of five presets (a seed color and a corner
radius each: baseline, forest, ocean, sunset, graphite), light, dark or
the device's, English or French; the choices are kept (the local storage
of the browser on jaspr). Each page has its url (`/widgets/list-tile`,
`/colors`, `/settings`).

```dart
// example/funi_playground_flutter_app/lib/main.dart
void main() => funiUiFlutter.runApp(
  PlaygroundApp(renderer: funiUiFlutter.name),
  urlStrategy: FuniUrlStrategy.path,
);

// example/funi_playground_jaspr_app/lib/main.client.dart
void main() => funiUiJaspr.runApp(
  PlaygroundApp(store: const _LocalStore(), renderer: funiUiJaspr.name),
  urlStrategy: FuniUrlStrategy.path,
);
```

The LayoutBuilder page (`/widgets/layout-builder`): the same card at the
whole width (its picture beside its text from 340px) and in a 260px box
(above), the constraints it gets, live as the window resizes, and the
limits of html said on the page: the width only, never on a page
rendered on the server.

The DropdownMenu page (`/widgets/dropdown-menu`): Material 3's dropdown
menu, as wide as its widest entry, a pick told, a controller with a helper
and an error (Clear, Check), a fixed width, the width of its parent, a
disabled one. Flutter shows its own menu; html Material 3's menu too on
a desktop, where the text can be typed to search or filter, and the
list of the browser on a phone, over the same outlined field.

The registration form (`/widgets/registration`) is what an event app
asks: a contact and an address the browser or the device fills in
(`AutofillGroup`, an autofill hint on each field: given and family name,
email, phone, organization, birthday, street, postal code, city), two
dropdowns (`DropdownButtonFormField`: country, role), filter chips (the
days, then the meals of the chosen days; the diets), choice chips (a
size), a question with one answer as radio tiles with a free "another
way" (`RadioGroup`, `RadioListTile`), a number with its usual answers a
tap away, tiles with a checkbox or a switch, a consent asked only when
health data is given, the errors of each required answer, and a recap of
what is sent. Flutter draws its own menu for a dropdown, html shows the
list of the browser. Its dates and times are picked (`showDatePicker`,
`showTimePicker`): the date of birth typed or from a calendar button, the
arrival day among the days of the event (only those chosen), the arrival
time. Flutter shows its own dialogs, html draws them with funi, the same
layout, in a modal `<dialog>`, dates and times in the browser's formats.

The jaspr build was 546 KB of js (138 KB brotli, 168 KB gzip) with the
pickers (local build, 2026-12-04; 510 KB, 129 KB brotli before them).

### The audio demo

`example/funi_audio_demo` plays four short sounds with `funi_audio`
(design: `doc/audio.md`): a feed (`/`, a row per track with a mini player
and its waveform, a switch "Pause the others") and a page per track
(`/t/<id>`), the player bar at the bottom of both. One playback per track,
the playback goes on across pages, a tap or a drag on a waveform seeks.
Its jaspr app plays through an audio element of the browser (the backend
of `funi_audio`), its Flutter app through `funi_audio_flutter`
(`funiAudioFlutter.install()`, just_audio). The other apps do not depend
on either (the Flutter counter's plugin registrant names no audio plugin).
The jaspr build is 391 KB of js (103 KB brotli) against 260 KB (67 KB) for
the counter (`doc/audio.md` §11).

### Parity: Flutter and jaspr, page by page

`dart run tool/parity.dart` (in `example/funi_playground`) builds both
web apps of the playground, opens every page in a headless Chrome on
each (1000 and 390 wide), and compares the boxes the pages measure
with funi itself: the app run with `?parity` prints the size and the
place of every section of the page (`ParityProbe`, through
`findRenderObject()`), the same code on both renderers, once they stop
changing. Its texts too, each read by the renderer itself (Flutter's
paragraphs, the `.funi-text` elements of the page) and matched by
their characters, as wide as the glyphs of its line (a stretched box
or not, the same; as its box when it wraps or an ellipsis cuts it), as
high as its lines, and compared in the smallest box holding it; a text
one side only has (a tooltip, an icon drawn as a glyph) is listed
apart, not counted. Flutter is the reference: a box of jaspr whose
size, or whose place in the box around it, is more than 1px apart is a
difference; one the boxes inside it (row by row), or the boxes above
it, account for is a knock-on, shown but not counted, when one of them
differs itself (many small changes adding up are the difference). The
pixels are not compared
(each renderer draws its own text): the share of them that differ is
given for the eye, next to the two screenshots and their difference.

```sh
cd example/funi_playground
dart run tool/parity.dart                    # every page, both widths
dart run tool/parity.dart --no-build --only buttons,text --width 390
# the deployed apps, nothing built
dart run tool/parity.dart --flutter-url https://funi-playground-flutter.wannahub.net/ \
  --jaspr-url https://funi-playground.wannahub.net/ --out build/parity_prod
```

The report is `build/parity/index.html` (and `parity.json`); the run
fails (exit code 1) when a page differs (`--no-fail` to only report).
The Flutter build takes minutes: a check before a release, not a
test of `dart test`.

### The landing site

`example/funi_site` is funi's own landing page, in English and French: a
funi app like the others, served as html pages rendered on the server
(`example/funi_site_jaspr_app`, for search engines and a fast first paint)
and painted by Flutter (`example/funi_site_flutter_app`, the same widgets;
each page links to the other). Its counter is the code shown next to it,
running in the page.

What a search engine gets, before any script: the title, the description,
`lang`, one `<h1>` and the `<h2>`/`<h3>` of the sections, real `<a href>`
links, the canonical url, the `hreflang` alternates (en, fr, x-default),
Open Graph and Twitter cards with a share image per language, JSON-LD
(`WebPage` about a `SoftwareApplication`, the questions as an `FAQPage`),
`sitemap.xml` and `robots.txt`, a 404 page. The script then hydrates the
same html: nothing duplicated, nothing moves.

The widgets it needed, web only where Flutter has no such thing (a mock
on Flutter):

```dart
import 'package:funi_ui/link.dart';        // Link: <a href> / url_launcher's Link
import 'package:funi_ui/responsive.dart';  // ResponsiveGrid, ResponsiveRow: css grid, flex-wrap / LayoutBuilder
import 'package:funi_ui/funi_ui_web.dart'; // DocumentHead: <head> / the window title only

Semantics(headingLevel: 1, child: Text(title)) // <h1> / a heading node
```

`package:funi_ui_jaspr/server.dart`: `renderFuniPage(app, base:, scripts:)`
renders a funi app as a whole html page on the VM (a static site tool, a
Dart cloud function compiled to an executable; a script run out of any
package is compiled with `-Djaspr.dev.web=<a folder>`).

It has its own theme (`example/funi_site/lib/src/site_theme.dart`): the
neutral look of festenao_theme, paper and ink with one accent, as tokens
read from the context (`SiteTokens`, a `ThemeExtension`), the
`ThemeData` built from them (`siteThemeData`: color scheme, type scale,
component themes), in Poppins, the code in JetBrains Mono. The fonts
come with the page (`siteFonts`: the ones of the demos,
`example/funi_demo_fonts`): no font host.

Each page is 5.5 KB of html (brotli; 7 KB gzip), its script 76 KB
(brotli, 92 KB gzip; deferred, for the counter and the language link), its
fonts 41 KB (the latin woff2 subsets of Poppins 400, 600, 700, preloaded,
and of JetBrains Mono 400): 125 KB transferred on a first load, measured
2026-12-03.

The share images (`og/<lang>.png`, 1200 x 630) are the funi
`SiteShareApp` painted by Flutter in a test, with the fonts of the site
(`funiUiFlutter.loadFonts(siteFonts)`):

```sh
cd example/funi_site_flutter_app && flutter test tool/share_images_test.dart  # ../funi_site_jaspr_app/web/og/<lang>.png
cd example/funi_site_flutter_app && flutter test tool/site_icons_test.dart    # ../funi_web_icons, the icon files of each html app
```

Its icon, the two dots of the wordmark, is that of the demos too:
`web/favicon.svg` in html; `SiteIconApp` paints the same drawing for
the PNG files (`example/funi_web_icons`, the favicon and manifest icons
of every Flutter app, `ensureFuniFlutterWeb(iconsPath:)`; the home
screen icon of every html app).

How it is built and what is missing: `doc/design.md` §13.

## Themes and fonts

A funi app themes itself as a Flutter app does: `ThemeData` from a seed
color or its own `ColorScheme`, `darkTheme` and `themeMode`, component
themes, and its own tokens as a `ThemeExtension` read from the context
(Sylvora's `SylvoraPalette`, the playground's `PlaygroundTokens`, the
landing site's `SiteTokens`). The design follows festenao_theme (a
Flutter package: `tekaly/festenao`, `packages_flutter/festenao_theme`):
a theme package of palettes, tokens and presets can be built on these
(`doc/design.md` §12); the theme of the landing site is one on a small
scale, with its fonts (`example/funi_site/lib/src/site_theme.dart`,
`site_fonts.dart`).

Fonts are declared once, for both renderers, in `MaterialApp.fonts`:

```dart
MaterialApp(
  theme: myTheme,
  darkTheme: myDarkTheme,
  fonts: const [
    FontAsset(
      'My Font',
      'packages/my_theme/fonts/MyFont-Regular.ttf',
      web: [
        WebFontAsset(
          'packages/my_theme/fonts/web/MyFont-Regular.latin.woff2',
          unicodeRange: 'U+0000-00FF, U+0131',
        ),
      ],
    ),
  ],
  home: const HomeScreen(),
);
```

`FontAsset(family, asset, weight:, style:, web:)`: jaspr writes a
`@font-face` per file, per web file when the font has some (woff2
subsets with their `unicode-range`: the browser downloads the weights and
the subsets a page uses); Flutter loads the TTF files with a `FontLoader`
(all of them, at the first build; `await funiUiFlutter.loadFonts(fonts)`
before `runApp` starts in them). The app declares the folders of its
renderer as assets: the TTF ones in the Flutter app's `flutter: assets:`,
the woff2 ones in the jaspr app's `funi: assets:`.

The demos and the landing site do it with `example/funi_demo_fonts`:
Poppins (regular, italic, 500, 600, 700) and JetBrains Mono, with their
OFL, as TTF files and as woff2 subsets (latin, latin-ext, the rest; cut
from the TTF files by its `tool/web_fonts.dart`, so the same glyphs and
metrics in html), served with each app: no font host.

```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    fontFamily: poppinsFontFamily,
  ),
  fonts: poppinsFonts,
  home: const HomeScreen(),
);
```

```yaml
# The Flutter app (flutter: assets:; a folder is not recursive: the TTF
# files only, not the woff2 subsets of web/)
- packages/funi_demo_fonts/fonts/poppins/
# The jaspr app (funi: assets:)
- packages/funi_demo_fonts/fonts/poppins/web/
```

## Localization

Flutter's gen-l10n way (ARB files, `XxxLocalizations.of(context)`): the
generated code compiles against funi once its Flutter imports are swapped
for funi_ui's (`package:funi_ui/gen_l10n.dart`). Sylvora's messages are in
`example/funi_sylvora/lib/l10n/*.arb`; after a change:

```sh
cd example/funi_sylvora && dart run tool/gen_l10n.dart
```

(the shop and the playground have the same tool). The package keeps no
`l10n.yaml` and no `flutter: generate: true`: `flutter pub get` would
generate the files again with Flutter's imports. How it works:
`doc/design.md` §11.

## In a Flutter app

funi widgets also go in a plain Flutter app, anywhere in its tree: they
see its theme and its locale.

```dart
MaterialApp(
  theme: myTheme,
  home: Scaffold(
    body: FuniWidget(
      const SomeFuniWidget(),
      localizationsDelegates: [SomeFuniLocalizations.delegate],
    ),
  ),
);
```

## Run, test, build

From the root of the repository:

```sh
flutter pub get        # the whole workspace
dart analyze           # must say "No issues found!"
dart format .
```

### Run

Develop on the host, then check the web. The Flutter apps keep no
platform folder in git: create the one of the host first.

```sh
cd example/funi_counter_flutter_app && flutter create --platforms linux .  # once; or macos, windows
cd example/funi_counter_flutter_app && flutter run -d linux
cd example/funi_counter_jaspr_app && dart run jaspr_cli:jaspr serve
cd example/funi_sylvora_flutter_app && flutter run -d linux
cd example/funi_sylvora_jaspr_app && dart run jaspr_cli:jaspr serve
cd example/funi_shop_flutter_app && flutter run -d linux
cd example/funi_shop_jaspr_app && dart run jaspr_cli:jaspr serve
cd example/funi_playground_flutter_app && flutter run -d linux
cd example/funi_playground_jaspr_app && dart run jaspr_cli:jaspr serve
cd example/funi_site_flutter_app && flutter run -d linux
cd example/funi_site_jaspr_app && dart run jaspr_cli:jaspr serve  # client only: build_site renders the pages
cd example/funi_audio_demo_flutter_app && flutter run -d linux     # libmpv installed first (just_audio_mpv)
cd example/funi_audio_demo_jaspr_app && dart run jaspr_cli:jaspr serve
```

Sylvora and the playground load network images: on Android add
`<uses-permission android:name="android.permission.INTERNET"/>` to the
manifest, on macOS `com.apple.security.network.client` to both
entitlements files.

### Test

Per package:

```sh
cd funi_ui && dart test                              # core values
cd funi_ui_flutter && flutter test                   # parity, lifecycle, hot reload
cd funi_ui_jaspr && dart test -p vm,chrome           # lifecycle, css (VM); the lazy list (chrome)
cd example/funi_counter_flutter_app && flutter test  # the counter on Flutter
cd example/funi_counter_jaspr_app && dart test       # the counter on jaspr
cd example/funi_sylvora && dart test                 # models, dates, article html, demo
cd example/funi_sylvora_flutter_app && flutter test  # home, article, news
cd example/funi_sylvora_jaspr_app && dart test       # the same on jaspr
cd example/funi_shop && dart test                    # catalog, cart, prices, routes
cd example/funi_shop_flutter_app && flutter test     # a purchase, a url, back
cd example/funi_shop_jaspr_app && dart test -p vm,chrome  # the clicks (VM), a purchase typed in (chrome)
cd example/funi_playground && dart test              # routes, presets, settings, parity compare
cd example/funi_playground_flutter_app && flutter test  # every page, settings
cd example/funi_playground_jaspr_app && dart test    # the same on jaspr
cd example/funi_site && dart test                    # copy, head, sitemap
cd example/funi_site_jaspr_app && dart test          # the rendered pages, the counter
cd example/funi_site_flutter_app && flutter test     # the page, the grid, the language
cd funi_audio && dart test -p vm,chrome              # session, players, widgets (VM); the browser backend (chrome)
cd funi_audio && dart test -p chrome_no_autoplay test/browser_backend_browser_test.dart  # the refused play, by hand
cd funi_audio_flutter && flutter test                # the just_audio backend on a fake native player
cd example/funi_audio_demo && dart test              # the feed, a track page, the bar (jaspr, memory backend)
cd example/funi_audio_demo_flutter_app && flutter test  # the demo on Flutter
cd example/funi_audio_demo_jaspr_app && dart test    # the demo on jaspr
```

### Build

Each app has a build tool; an unknown argument is refused. The result is
a static folder, to host anywhere.

The jaspr apps (counter, Sylvora, shop, playground): a static site in
`build/jaspr` (the jaspr client build, then pruned with
`pruneFuniJasprBuild`: the Dart sources out, the assets of the pubspec
kept).

```sh
cd example/funi_counter_jaspr_app && dart run tool/build.dart
cd example/funi_sylvora_jaspr_app && dart run tool/build.dart
cd example/funi_shop_jaspr_app && dart run tool/build.dart
cd example/funi_playground_jaspr_app && dart run tool/build.dart
cd example/funi_audio_demo_jaspr_app && dart run tool/build.dart
```

A jaspr build rewrites the app's `lib/main.client.options.dart`
(jaspr_builder 0.24.0-beta.3 writes `ClientOptions(clients: _$clients)`),
which the downgrade analyze of the CI (jaspr 0.24.0-beta.0) rejects:
restore it after a build (`git checkout -- lib/main.client.options.dart`),
never commit the one a build wrote. Raising the app's jaspr lower bound
instead would make the workspace downgrade test funi_ui_jaspr at beta.3
only.

The Flutter apps (counter, Sylvora, shop, playground, the landing site):
`build/web`. The tool creates the untracked `web/` folder
(`ensureFuniFlutterWeb`), then runs `flutter build web --release --wasm`;
`--web-folder-only` only creates `web/`.

```sh
cd example/funi_counter_flutter_app && dart run tool/build.dart
cd example/funi_sylvora_flutter_app && dart run tool/build.dart
cd example/funi_shop_flutter_app && dart run tool/build.dart
cd example/funi_playground_flutter_app && dart run tool/build.dart
cd example/funi_site_flutter_app && dart run tool/build.dart
cd example/funi_site_flutter_app && dart run tool/build.dart --web-folder-only
```

The landing site, html: `build/jaspr` (the client build, the pages
rendered on the VM, `sitemap.xml`, `robots.txt`).

```sh
cd example/funi_site_jaspr_app && dart run tool/build_site.dart         # the dev address, not indexed
cd example/funi_site_jaspr_app && dart run tool/build_site.dart --prod  # its own address (siteConfigProd), indexed
cd example/funi_site_jaspr_app && dart run tool/build_site.dart --url <site url> [--flutter-url <url>] [--index]
```

The Sylvora images: `build/media` (the `.webp` files and an index page),
to host at the `sylvoraMediaUrl` of the apps.

```sh
cd example/funi_sylvora && dart run tool/build_media.dart
```

Sylvora, the shop and the playground use the path url strategy: their
host serves the page for every path of the app, and the `<base href>` of
the page is the folder of the app (`/` in the jaspr apps'
`web/index.html`; a host serving the app under a path writes that path).

## Layout

A pub workspace (root `pubspec.yaml`, `name: _`); jaspr 0.24 beta and
Flutter 3.50 resolve together.

```
funi_ui            pure Dart api: framework, painting, theme, primitives
funi_ui_flutter    Flutter renderer (material_ui), funiUiFlutter
funi_ui_jaspr      jaspr renderer (html + css), funiUiJaspr
funi_markdown      markdown texts as funi widgets
funi_audio         track players, pure Dart (memory and browser backends)
funi_audio_flutter the native backend of funi_audio (just_audio)
example/funi_demo_fonts            Poppins, JetBrains Mono: the fonts of the examples
example/funi_counter               the shared app code (funi_ui only)
example/funi_counter_flutter_app   Flutter app (platform folders not kept)
example/funi_counter_jaspr_app     jaspr app, client mode
example/funi_sylvora               Sylvora home + news, shared (+ media/)
example/funi_sylvora_flutter_app   Flutter app (platform folders not kept)
example/funi_sylvora_jaspr_app     jaspr app, client mode
example/funi_shop                  Brumaverger, a fictional shop, shared
example/funi_shop_flutter_app      Flutter app (platform folders not kept)
example/funi_shop_jaspr_app        jaspr app, client mode
example/funi_playground            every widget, presets, light/dark, en/fr
example/funi_playground_flutter_app   Flutter app (platform folders not kept)
example/funi_playground_jaspr_app     jaspr app, client mode
example/funi_site                  funi's landing page, en/fr, shared
example/funi_site_jaspr_app        html pages rendered on the server
example/funi_site_flutter_app      Flutter app (web); share images
example/funi_audio_demo            funi_audio demo: four sounds, feed, track page, shared
example/funi_audio_demo_flutter_app   Flutter app (platform folders not kept)
example/funi_audio_demo_jaspr_app     jaspr app, client mode
doc/design.md        architecture, decisions, limits, roadmap
doc/landscape.md     similar projects, how funi differs
doc/sylvora_demo.md  the phase 1 demo: a fictional nature place
doc/audio.md         funi_audio: design, sizes
```

The Flutter apps keep no platform folder in git (android, ios, linux,
macos, web, windows); the jaspr apps keep their `web/`. The root
`.gitignore` ignores `.*` and the platform folders (`web/`, `linux/`...),
and each jaspr app re-includes its `web/` (`!/web/`). The build tool of a
Flutter app creates its `web/` (`ensureFuniFlutterWeb` of
`package:funi_ui_flutter/build.dart`: Flutter's template, the page's
title, description and `noindex` set by the tool). To run one on a
platform, create its folder first (`flutter create --platforms linux .`,
see Run).

## Docs

- `doc/design.md`: the goal, the api (§3), the architecture (§4), the
  primitive mapping (§5), the Flutter tools on the host (§6), the
  differences between Flutter and html (§7), the roadmap (§8), the checks
  done, localization (§11), themes (§12), pages for search engines (§13).
- `doc/landscape.md`: similar projects, how funi differs.
- `doc/sylvora_demo.md`: the Sylvora demo, what it does and what is
  missing.
- `doc/audio.md`: funi_audio, the track players (design, sizes).
- `funi_ui/README.md`, `funi_ui_flutter/README.md`,
  `funi_ui_jaspr/README.md`: each package in a page (setup, usage,
  libraries); the same for `funi_markdown`, `funi_audio` and
  `funi_audio_flutter`.
- Agent skills ([package skills](https://dart.dev/ai/package-skills)), in
  the `skills/` folder of each package, for a coding agent working on an
  app that depends on it (`dart run skills@ get` installs them):
  `funi_ui` (the app and its widgets, the theme and fonts, the router
  and links, forms, localization, web pages), `funi_ui_flutter` (the
  Flutter app, its tests), `funi_ui_jaspr` (the jaspr app, pages rendered
  on a server, its tests), `funi_markdown` (markdown texts as widgets),
  `funi_audio` (the session, the track players, the backends),
  `funi_audio_flutter` (the just_audio backend, the platform setup).

## License

License: BSD 2-Clause, see `LICENSE`.
