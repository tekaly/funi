---
name: funi-ui-theme
description: >-
  Use when theming a funi app with package:funi_ui
  (funi_ui_material.dart): ThemeData, ColorScheme.fromSeed,
  DynamicSchemeVariant, TextTheme, Theme.of, the component themes
  (AppBarThemeData, CardThemeData, ListTileThemeData, the button themes,
  InputDecorationThemeData), ThemeExtension tokens, light and dark with
  MaterialApp theme, darkTheme, themeMode and
  MediaQuery.platformBrightnessOf, and the fonts of the app declared once
  for both renderers with FontAsset, WebFontAsset and MaterialApp.fonts
  (TTF files for Flutter, woff2 subsets for html, the assets of each runner
  app). Not the widgets themselves nor the form fields: see funi-ui-app
  and funi-ui-forms.
---

# funi_ui theme

A funi app themes itself as a Flutter Material 3 app: a `ThemeData` built
from a `ColorScheme`, read with `Theme.of(context)`, the same colors on
both renderers (`ColorScheme.fromSeed` is Flutter's algorithm). The fonts
are funi's own part: a list of `FontAsset` in `MaterialApp.fonts`.

```dart
import 'package:funi_ui/funi_ui_material.dart';

const seed = Color(0xFF1F7A4D);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'My app',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed)),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ),
    ),
    // The default: the brightness of the device or the browser.
    themeMode: ThemeMode.system,
    home: const Home(),
  );
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Hello',
          style: theme.textTheme.headlineMedium.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
```

## Guidelines

### Setup

* The packages are not on pub.dev. The shared app package depends on
  `funi_ui` by git (`url: https://github.com/tekaly/funi`, `path: funi_ui`)
  and imports `package:funi_ui/funi_ui_material.dart`.

### ThemeData

* `ThemeData(colorScheme:, brightness:, textTheme:, fontFamily:,
  scaffoldBackgroundColor:, canvasColor:, iconTheme:, <component themes>,
  extensions:)`, `ThemeData.light()`, `ThemeData.dark()`, `copyWith`. It is
  Material 3 only: no `useMaterial3`, no `colorSchemeSeed`, no
  `primaryColor`, no `ThemeData.from`. Without a `colorScheme`: the
  Material 3 baseline (seed `0xFF6750A4`) of `brightness`.
* `ThemeData`, `ColorScheme`, `TextTheme` and the component themes compare
  by value: a `build` may create the theme each time, equal themes rebuild
  nothing. Give a `ThemeExtension` an `==` too, or the theme never equals.
* A subtree with another theme: `Theme(data: ..., child: ...)`. Without any
  `Theme` above, `Theme.of` gives `ThemeData.fallback()`.
* The styles of a `TextTheme` are not nullable:
  `Theme.of(context).textTheme.titleLarge.copyWith(...)`, no `!`. Its
  default is the Material 3 type scale without color nor family;
  `textTheme.apply(fontFamily:, bodyColor:, displayColor:)` and `copyWith`
  change it, `ThemeData(fontFamily:)` applies a family to every style.

### Colors

* Prefer `ColorScheme.fromSeed(seedColor:, brightness:,
  dynamicSchemeVariant:)`: every role, the same as Flutter's.
  The default variant, `tonalSpot`, mutes a bright seed;
  `DynamicSchemeVariant.fidelity` stays close to it (the seed itself is
  then the `primaryContainer`, the primary a darker tone of it). A brand
  color that must be exact goes in a `ThemeExtension` token.
* A scheme written by hand is `const ColorScheme(...)` with its brightness
  and 23 required roles; `tertiaryContainer`, `errorContainer`,
  `surfaceDim`, `surfaceBright`, `surfaceContainer`, `scrim`, `surfaceTint`
  and a few more are optional and fall back on the closest role. There is
  no `ColorScheme.copyWith`, no `ColorScheme.light()`.
* Read the roles in the widgets (`scheme.primary`, `onPrimary`,
  `surfaceContainerLow`, `outlineVariant`...) instead of constants, so the
  dark theme follows.
* funi `Color`: `withValues(alpha: 0.12)`, `withAlpha(31)`, int `alpha`,
  `red`, `green`, `blue`, `Color.alphaBlend(foreground, background)`,
  `Color.lerp`, `computeLuminance()`. No `withOpacity`, no `.a`.

### Component themes

* `ThemeData` has `appBarTheme` (`AppBarThemeData`), `cardTheme`
  (`CardThemeData`), `listTileTheme` (`ListTileThemeData`), `dividerTheme`
  (`DividerThemeData`), `floatingActionButtonTheme`, `filledButtonTheme`,
  `elevatedButtonTheme`, `outlinedButtonTheme`, `textButtonTheme`,
  `iconButtonTheme` (each a `...ThemeData(style: ButtonStyle)`),
  `inputDecorationTheme` (`InputDecorationThemeData`), `checkboxTheme`,
  `switchTheme` and `iconTheme` (`IconThemeData`). No other one (no chip,
  dialog, navigation bar theme): style those widgets where they are built.
* The names are Flutter's `...ThemeData` ones; each field is nullable and
  falls back on the Material 3 value of the widget. A widget resolves its
  own parameter, then the theme's, then Material 3's, on both renderers.

### The app's own tokens

* Put what the `ColorScheme` does not hold (a palette, radii, spacings) in
  a `ThemeExtension<T>`: `ThemeData(extensions: [...])`, read with
  `Theme.of(context).extension<T>()` (null when the theme has none: give a
  fallback). The light and the dark values are two instances, one in
  `theme`, one in `darkTheme`.
* Implement `copyWith`, `lerp`, `==` and `hashCode`.

### Light and dark

* `MaterialApp(theme:, darkTheme:, themeMode:)`: `ThemeMode.system` follows
  the device (Flutter) or `prefers-color-scheme` (html), live. Without a
  `darkTheme`, `theme` is used in every mode.
* `MediaQuery.platformBrightnessOf(context)` is the platform's brightness,
  `Theme.of(context).brightness` the one shown.
* A choice of the user: a `ValueNotifier<ThemeMode>` and a
  `ListenableBuilder` above the `MaterialApp`, the value kept by a store
  the runner app implements.

### Fonts

* Declare the font files once, in `MaterialApp(fonts: [...])` (or
  `MaterialApp.router`), and name the family in the theme
  (`ThemeData(fontFamily: 'Poppins')`) or in a `TextStyle`. Do not declare
  them in a `flutter: fonts:` section.
* One `FontAsset(family, asset, weight:, style:, web:)` per file: a weight
  or an italic without its file is synthesized or drawn in another weight.
  `asset` is an asset key: `packages/<package>/<path in its lib folder>`.
* `web:` lists the files html uses in place of `asset`
  (`WebFontAsset(asset, unicodeRange:)`, woff2 subsets): the browser
  downloads the weights and the subsets a page uses. For a character in
  several ranges the first of the list wins: latin before latin-ext.
  Flutter ignores them (TTF or OTF only).
* Both runner apps declare the folders as assets: the TTF one under
  `flutter: assets:` of the Flutter app, the woff2 one under
  `funi: assets:` of the jaspr app.
* Flutter loads the files at the first build without waiting: the first
  frames are in the platform font. `await funiUiFlutter.loadFonts(fonts)`
  before `runApp` to start in them, and in a widget test to lay out in
  them. html writes an `@font-face` per file (`font-display: swap`).
* An app without a font is drawn in Roboto, which an html page does not
  have unless it loads it, and of which Flutter web fetches the regular
  weight only: bundle a font for the same look on both.

### What differs between the renderers

* A `TextStyle.height` is the css `line-height`, its extra space split
  above and below the line; funi_ui_flutter makes Flutter do the same.
* funi's Flutter theme pins the standard visual density (the css sizes): a
  list tile is not shorter on a desktop.
* html draws five states (rest, hovered, focused, pressed, disabled): a
  `WidgetStateProperty` of a theme telling other sets apart is not
  followed there.

## Examples

### Light, dark or the platform's, chosen by the user

```dart
import 'package:funi_ui/funi_ui_material.dart';

class ThemedApp extends StatefulWidget {
  const ThemedApp({super.key});

  @override
  State<ThemedApp> createState() => _ThemedAppState();
}

class _ThemedAppState extends State<ThemedApp> {
  final _mode = ValueNotifier(ThemeMode.system);

  @override
  void dispose() {
    _mode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _mode,
    builder: (context, child) => MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _mode.value,
      home: Scaffold(
        body: Builder(
          // Below the app: the theme shown, the brightness of the platform.
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'shown: ${Theme.of(context).brightness.name}, platform: '
                '${MediaQuery.platformBrightnessOf(context).name}',
              ),
              for (final mode in ThemeMode.values)
                TextButton(
                  onPressed: () => _mode.value = mode,
                  child: Text(mode.name),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
```

### The fonts of the app, for both renderers

In the shared package `my_theme`, the files under `lib/fonts/` (TTF) and
`lib/fonts/web/` (woff2 subsets):

```dart
import 'package:funi_ui/funi_ui_material.dart';

const fontFamily = 'Poppins';

const _fonts = 'packages/my_theme/fonts';

const appFonts = <FontAsset>[
  FontAsset(
    fontFamily,
    '$_fonts/Poppins-Regular.ttf',
    web: [
      // latin first: it wins for a character in both ranges.
      WebFontAsset(
        '$_fonts/web/Poppins-Regular.latin.woff2',
        unicodeRange: 'U+0000-00FF, U+0131, U+0152-0153',
      ),
      WebFontAsset(
        '$_fonts/web/Poppins-Regular.latin-ext.woff2',
        unicodeRange: 'U+0100-02AF, U+1E00-1E9F',
      ),
    ],
  ),
  FontAsset(
    fontFamily,
    '$_fonts/Poppins-Bold.ttf',
    weight: FontWeight.w700,
    // Without web files, html downloads the TTF.
  ),
  FontAsset(
    fontFamily,
    '$_fonts/Poppins-Italic.ttf',
    style: FontStyle.italic,
  ),
];

Widget app() => MaterialApp(
  theme: ThemeData(fontFamily: fontFamily),
  fonts: appFonts,
  home: const Scaffold(body: Center(child: Text('In Poppins'))),
);
```

The assets of each runner app:

```yaml
# my_app_flutter_app/pubspec.yaml: the TTF files
flutter:
  assets:
    - packages/my_theme/fonts/
```

```yaml
# my_app_jaspr_app/pubspec.yaml: the woff2 files
funi:
  assets:
    - packages/my_theme/fonts/web/
```

### More examples

[references/examples.md](references/examples.md):
* a theme with its tokens and component themes

## Common mistakes

* `textTheme.titleLarge!` or `?.`: a warning, the styles are not nullable
  in funi.
* `The named parameter 'colorSchemeSeed' isn't defined` (or
  `useMaterial3`): give `colorScheme: ColorScheme.fromSeed(seedColor: ...)`.
* The text is in the platform font on Flutter, in the right one in html:
  the TTF folder is missing from `flutter: assets:` of the Flutter app, or
  the key is not `packages/<package>/...` (the path inside `lib/`, without
  `lib`). A file that does not load is reported once, not retried.
* The fonts are missing from the jaspr build: the woff2 folder is not in
  `funi: assets:`, so the build pruning removed it.
* A Flutter widget test measures squares: the fonts were not loaded
  (`await funiUiFlutter.loadFonts(appFonts)` in a `setUpAll`, after
  `TestWidgetsFlutterBinding.ensureInitialized()`).
* Bold text is faux bold or regular: no `FontAsset` of that weight.
* A theme change rebuilds everything at each build: a `ThemeExtension`
  without `==`.

## More

* [funi-ui-app](../funi-ui-app/SKILL.md): the widgets reading the theme;
  [funi-ui-forms](../funi-ui-forms/SKILL.md): `InputDecoration` and the
  field themes.
* The README and `doc/design.md` (themes) of https://github.com/tekaly/funi:
  how a theme package (palettes, tokens, presets) is built on these.
