# funi: design notes

Status: experimental. Phase 0 (the framework and the counter app), phase
1 (layout and content) and phase 2 (input) of the roadmap (§8) are done
on both renderers, each widget measured against Flutter's own: boxes,
rows and columns, stacks, lists (lazy ones too), cards, images and
assets, rich text, `ListTile`, the Material buttons, `TextField` with
the whole `InputDecoration`, `Checkbox`, `Switch`, `Form` and
`TextFormField`, the controls of a registration form (autofill, radios,
list tiles with a control, chips, dropdown fields, `DropdownMenu`),
`showDatePicker` and `showTimePicker` (§3). Of the next phases:
`MaterialApp.router` with the hash or the path url strategy and `Link`
(§5.2), localization with gen-l10n code (§11), theme extensions,
`darkTheme`, `themeMode`, component themes and fonts (§12), funi widgets
inside a Flutter app (`FuniWidget`, §5.4), pages rendered on the server
then hydrated (§13).

Five examples run on both renderers: the counter, Sylvora (a fictional
nature and culture place, `sylvora_demo.md`), a shop (Brumaverger, a
fictional orchard shop), the playground (every widget, five presets,
light and dark, English and French) and the landing site of funi.

Next: the switcher widgets (step 5 of §12), dialogs, menus, `Navigator`
pages.

## 1. Goal

Write the UI once against Flutter's api, in pure Dart, then:

- **develop and debug it with Flutter on the host** (Linux, macOS, Windows
  desktop, or a phone): hot reload, hot restart, DevTools, the debugger,
  widget tests;
- **ship it to the web as jaspr html**: real DOM, native text, scrolling,
  links and accessibility, a small download (the counter: 71 KB
  transferred on first load, its font included (Poppins), 63 KB without,
  against 2.0 MB for the same app as a Flutter wasm build; brotli,
  measured 2026-12-05);
- optionally **ship it natively with Flutter** (stores, desktop), from the
  same code.

The app code must read like Flutter code: a Flutter developer should not
learn anything, and moving a screen between a Flutter app and a funi app
should be a change of import.

## 2. Packages

| Package | Depends on | Role |
|---|---|---|
| `funi_ui` | meta, material_color_utilities | the api: framework, painting, theme, primitives, `FuniUi` |
| `funi_ui_flutter` | flutter, material_ui, funi_ui | `funiUiFlutter`: funi → Flutter widgets |
| `funi_ui_jaspr` | jaspr, funi_ui | `funiUiJaspr`: funi → jaspr components (html + css) |
| `example/funi_counter` | funi_ui | the app code, shared |
| `example/funi_counter_flutter_app` | funi_ui_flutter | Flutter app (all 6 platforms), 1 line |
| `example/funi_counter_jaspr_app` | funi_ui_jaspr | jaspr app (client mode), 1 line |
| `example/funi_sylvora` | funi_ui, http, intl | the Sylvora home and news screens, shared; its images (`media/`) |
| `example/funi_sylvora_flutter_app` | funi_ui_flutter | Flutter app (all 6 platforms), 1 line |
| `example/funi_sylvora_jaspr_app` | funi_ui_jaspr | jaspr app (client mode), 1 line |
| `example/funi_shop` | funi_ui, intl | Brumaverger, a fictional shop: catalog, product, cart, checkout, shared |
| `example/funi_shop_flutter_app` | funi_ui_flutter | Flutter app (all 6 platforms), 1 line |
| `example/funi_shop_jaspr_app` | funi_ui_jaspr | jaspr app (client mode), 1 line; the language and the cart in the local storage |
| `example/funi_playground` | funi_ui, intl | the playground: a page per widget, the colors, the type scale, the settings, shared |
| `example/funi_playground_flutter_app` | funi_ui_flutter | Flutter app (all 6 platforms), 1 line |
| `example/funi_playground_jaspr_app` | funi_ui_jaspr | jaspr app (client mode), 1 line; the settings in the local storage |
| `example/funi_site` | funi_ui | the landing page of funi (en, fr), its copy and its head, shared |
| `example/funi_site_jaspr_app` | funi_ui_jaspr | the html site: pages rendered on the VM, then hydrated (§13) |
| `example/funi_site_flutter_app` | funi_ui_flutter | the same page painted by Flutter; draws the share images |

`funi_ui` has no platform import (no dart:io, no dart:js_interop, no
Flutter, no jaspr): it runs on the VM, in the browser and in both renderers.

## 3. The api (phases 0 and 1)

Flutter names, Flutter semantics, a subset:

- framework: `Widget`, `StatelessWidget`, `StatefulWidget`, `State`
  (`initState`, `didChangeDependencies`, `didUpdateWidget`, `reassemble`,
  `dispose`, `setState`, `mounted`, `context`, `widget`), `InheritedWidget`,
  `BuildContext.dependOnInheritedWidgetOfExactType`, `Key`, `ValueKey`;
- painting: `Color` (ARGB int), `FontWeight`, `TextStyle` (`copyWith`,
  `merge`), `Brightness`;
- theme: `Theme`, `Theme.of`, `ThemeData`, `ColorScheme` (with
  `ColorScheme.fromSeed`), `TextTheme` (Material 3 type scale), `Colors`;
- primitives: `MaterialApp`, `Scaffold`, `AppBar`, `FloatingActionButton`,
  `Center`, `Column` (+ `MainAxisAlignment`, `CrossAxisAlignment`,
  `MainAxisSize`), `Text`, `Icon` (+ `IconData`, `Icons`);
- platform: `FuniUi` (`name`, `runApp`), one const object per renderer.

The counter of `flutter create` compiles against it unchanged but for the
import (and the class names, chosen for the demo).

Phase 1 added, still with Flutter's names and defaults:

- geometry and decoration: `EdgeInsets`, `Radius`, `BorderRadius`,
  `Offset`, `Alignment`, `BoxConstraints`, `BorderSide`, `Border`,
  `BoxShadow`, `LinearGradient`, `BoxDecoration`, `RoundedRectangleBorder`,
  `BoxFit`, `TextAlign`, `TextOverflow`; two color roles
  (`surfaceContainerLow`, `outlineVariant`);
- layout: `Row` (with `Column`, a sealed `Flex`), `Expanded`, `Flexible`
  (`FlexFit`), `SizedBox`, `Padding`, `Container`, `ClipRRect`,
  `IntrinsicHeight`, `Wrap`, `LayoutBuilder` (2026-12-06: the width only
  in html, never on a server, §5 and §7); `Spacer` is a composed
  widget, no renderer knows it;
- effects and motion (2026-12-10, §14): `Opacity`, `Transform.translate`,
  `Transform.scale`, `IgnorePointer`, `DefaultTextStyle.merge`; the
  implicit animations `AnimatedOpacity`, `AnimatedPositioned`,
  `AnimatedScale` and `AnimatedSlide`, with `Curve`, `Cubic` and `Curves`
  (`linear`, `ease`, `easeIn`, `easeOut`, `easeInOut`);
- where a widget is (2026-12-10, §14.1): `context.findRenderObject()`
  giving a `RenderBox` (`size`, `localToGlobal(point, ancestor:)`), and
  `WidgetsBinding.instance.addPostFrameCallback`;
- scrolling: `ListView` (children, no builder yet), `SingleChildScrollView`;
- content: `Image.network`, `Card`, `Divider`, `Text` `textAlign`,
  `maxLines`, `overflow`; 21 icons;
- Material: `Material`, `InkWell` (taps), `Scaffold.bottomNavigationBar`,
  `AppBar` `actions`, `toolbarHeight`, `centerTitle`;
- rich text (2026-12-03): `Text.rich`, a sealed `InlineSpan` with
  `TextSpan` (text, children, style, recognizer), `TapGestureRecognizer`
  (`onTap`, `dispose`: created and disposed by a `State`, as in Flutter);
  `TextStyle` `backgroundColor`, `fontStyle` (`FontStyle`), `decoration`
  (`TextDecoration`, `combine`), `decorationColor`;
- `ListTile` (2026-12-03): leading, title, subtitle, trailing, three line,
  dense, shape, colors, content padding, enabled, selected, `onTap`, the
  Material 3 sizes and colors;
- routing (2026-12-03): `MaterialApp.router`, `RouterDelegate`,
  `RouteInformationParser`, `RouteInformation` (Flutter's contract, so the
  same delegate runs on Flutter's `Router`), with `Listenable`,
  `ChangeNotifier`, `SynchronousFuture`;
- assets and lazy lists (2026-12-03): `Image` with a sealed
  `ImageProvider` (`NetworkImage`, `AssetImage`), `Image.asset`;
  `ListView.builder`, `ListView.separated`, `IndexedWidgetBuilder`,
  `NullableIndexedWidgetBuilder`; `package:funi_ui_jaspr/build.dart`
  (`pruneFuniJasprBuild`, `funiJasprAssets`);
- localization (2026-12-03, §11): `Locale`, `Localizations` (`of`,
  `localeOf`, `maybeLocaleOf`), `LocalizationsDelegate`,
  `LocaleResolutionCallback`, `basicLocaleListResolution`, `FlutterError`,
  the `Global{Material,Cupertino,Widgets}Localizations` delegates;
  `MaterialApp` `locale`, `supportedLocales`, `localizationsDelegates`,
  `localeResolutionCallback`; `package:funi_ui/gen_l10n.dart`
  (`funiGenL10nSource`);
- in a Flutter app (2026-12-03, §5.4): `FuniWidget`, `funiThemeData`,
  `flutterLocale`, `funiLocale` (funi_ui_flutter).

Phase 2, input (2026-12-03):

- layout: `Stack` (`alignment`, `fit`, `clipBehavior`), `Positioned`
  (`.fill`), `Align`, `StackFit`, `Clip`;
- gestures: `GestureDetector` (`onTap`, `onDoubleTap`, `onLongPress`;
  `onPanStart`, `onPanUpdate`, `onPanEnd`, `onPanCancel`, with
  `DragStartDetails`, `DragUpdateDetails`, `DragEndDetails`: added
  2026-12-10 for the crop handles of pdfpnging), `MouseRegion` (`cursor`,
  `SystemMouseCursors`);
- files (2026-12-10): `file_selector.dart` (`openFile`, `saveFile`,
  `XFile`, `XTypeGroup`, as package:file_selector; through
  `FuniPlatformServices`, `FuniMemoryPlatformServices` gives
  `filesToOpen` and keeps `savedFiles`) and `desktop_drop.dart`
  (`DropTarget`, `DropDoneDetails`, as package:desktop_drop);
- states: `WidgetState`, `WidgetStateProperty` (`resolveWith`, `all`),
  `WidgetStatePropertyAll`;
- buttons (`buttons.dart`, `button_style.dart`): a sealed
  `ButtonStyleButton` with `TextButton`, `ElevatedButton`, `FilledButton`
  (`.tonal`), `OutlinedButton`, each with `.icon` and `styleFrom`;
  `IconButton` (`.filled`, `.filledTonal`, `.outlined`, tooltip);
  `ButtonStyle` (text style, colors, overlay, elevation, padding, minimum
  size, icon color and size, side, shape, `IconAlignment`); the
  `{Text,Elevated,Filled,Outlined,Icon}ButtonThemeData` of `ThemeData`;
- text (`text_input.dart`, `input_decoration.dart`): `TextField`
  (controller, decoration, keyboard type, input action, capitalization,
  style, alignment, autofocus, obscure text, lines, `maxLength`,
  `onChanged`, `onEditingComplete`, `onSubmitted`, enabled, read only,
  `autofillHints`), `TextEditingController`, `TextEditingValue`,
  `TextSelection`, `TextInputType`, `TextInputAction`,
  `TextCapitalization`, `AutofillHints`; `InputDecoration` (label, hint,
  helper, error, counter, prefix and suffix icons and their colors,
  filled, fill and hover colors, dense, content padding, floating label
  behavior, the six borders), `UnderlineInputBorder`,
  `OutlineInputBorder`, `InputBorder.none`, `InputDecorationThemeData`
  (`ThemeData.inputDecorationTheme`);
- toggles: `Checkbox` (tristate, colors, side, shape), `Switch` (thumb,
  track and outline colors), `CheckboxThemeData`, `SwitchThemeData`;
- forms (`form.dart`, `text_form_field.dart`, pure funi): `Form`
  (`FormState`: `validate`, `save`, `reset`; `Form.of`), `FormField`,
  `FormFieldState`, `TextFormField`, `AutovalidateMode`; `GlobalKey`
  (`currentState`, `currentContext`, `currentWidget`), `ValueChanged`;
- 7 icons (search, person_outline, visibility_outlined and
  visibility_off_outlined, check, close, send).

Form controls (2026-12-04, `selection.dart`, `dropdown_form_field.dart`):
what the registration form of an event app needs beyond text fields.

- autofill: `AutofillGroup`, every `AutofillHints` constant of Flutter
  (67), `autofillHintHtmlToken` (the html `autocomplete` token of a hint);
- one of a set: `RadioGroup<T>` (`groupValue`, `onChanged`), `Radio<T>`
  (`value`, `toggleable`, colors, `enabled`), `ChoiceChip`;
- several of a set: `FilterChip` (label, `selected`, `onSelected`, colors,
  check mark, side, shape);
- list tiles with a control: `CheckboxListTile`, `SwitchListTile`,
  `RadioListTile<T>` (title, subtitle, secondary, `controlAffinity` of
  `ListTileControlAffinity`, dense, three line, selected, colors, shape);
- dropdown: `DropdownButtonFormField<T>` (`items` of
  `DropdownMenuItem<T>`, `initialValue`, hint, disabled hint, `onChanged`,
  decoration, style, icon, `isExpanded`, validator, `onSaved`): a
  `FormField` (pure funi) over the `RawDropdownField` primitive;
- dropdown menu (2026-12-04): `DropdownMenu<T>` (Material 3, Flutter's
  api: `dropdownMenuEntries` of `DropdownMenuEntry<T>` (value, label,
  `labelWidget`, icons, enabled), `initialSelection`, `onSelected`,
  `controller`, label, hint, helper, error, leading and trailing icons,
  `showTrailingIcon`, `width`, `expandedInsets`, `textStyle`,
  `inputDecorationTheme`, `menuHeight`, `requestFocusOnTap`,
  `selectOnly`, `enableSearch`, `enableFilter` (2026-12-05), `enabled`): a
  stateless widget over the `RawDropdownMenu` primitive (non generic: a
  generic callback read through a supertype fails its type check). Not
  yet: `searchCallback`, `filterCallback`, `menuStyle`, `focusNode`,
  `inputFormatters`, `decorationBuilder`;
- 1 icon (arrow_drop_down).

Pickers (2026-12-04, `pickers.dart`, `picker_dialogs.dart`, `date.dart`,
`time.dart`, `material_localizations.dart`), Flutter's api:

- `showDatePicker` (`initialDate`, `firstDate`, `lastDate`,
  `currentDate`, `initialEntryMode`, `selectableDayPredicate`, help,
  cancel and confirm texts, `barrierDismissible`,
  `initialDatePickerMode`, the texts of the input mode) and
  `showTimePicker` (`initialTime`, `initialEntryMode`, the texts,
  `barrierDismissible`): a `Future`, null when cancelled;
- `TimeOfDay` (`period`, `hourOfPeriod`, `replacing`, `format`, order),
  `DayPeriod`, `TimeOfDayFormat`, `HourFormat`, `DateUtils`,
  `DatePickerMode`, `DatePickerEntryMode`, `TimePickerEntryMode`,
  `SelectableDayPredicate`;
- `MaterialLocalizations.of(context)` (the strings and formats of the
  pickers: dates, times, numbers, the letters of the days, the first day
  of the week) and `DefaultMaterialLocalizations` (US English);
  `MediaQueryData.alwaysUse24HourFormat`;
- for the renderers (`funi_ui_renderer.dart`): `PlatformBuildContext`
  (the context of a renderer that shows them: its
  `materialLocalizations`, `showDatePicker(DatePickerRequest)`,
  `showTimePicker(TimePickerRequest)`), `DatePickerDialogBody` and
  `TimePickerDialogBody` (the dialogs drawn with funi widgets, for html);
- 3 icons (chevron_left, arrow_drop_up, access_time) and calendar_today.

## 4. Architecture

### 4.1 One configuration tree, hosted by the native one

funi has **no element tree**: a funi widget is plain immutable configuration.
Both targets already have Flutter's element model (jaspr copied it: Element,
State, InheritedElement, `setState`, `didUpdateComponent`...). So a renderer
does not reimplement reconciliation; it **hosts** each funi widget in a
native one and lets the native framework do the diffing, the state lifetime,
the rebuild scheduling and the dependency tracking:

| funi | Flutter host | jaspr host |
|---|---|---|
| `StatelessWidget` | `StatelessWidget` calling `build` | `StatelessComponent` |
| `StatefulWidget` | `StatefulWidget` whose `State` owns the funi `State` | `StatefulComponent` idem |
| `InheritedWidget` | `InheritedWidget` holding it | `InheritedComponent` + lazy child |
| primitive | native widgets (Material) | html elements + css |

Consequences:

- a funi `State` lives exactly as long as its native element: kept across
  rebuilds of the parent and **across a hot reload** (tested with
  `reassembleApplication`), dropped on hot restart, as in Flutter;
- `setState` marks the native host dirty (`FuniStateHost.markNeedsBuild`):
  rebuilds are as local and as batched as native ones;
- the native tools see a real native tree (§6).

This is the main difference with an earlier experiment of ours, where each
renderer kept the states itself (its server renderer in a process-global
store keyed by type, its console one in its own loop).

### 4.2 Same type, same state: `canUpdate`

Every funi stateful widget maps to the same native host type, so the native
framework would keep the element when a `_Foo` is replaced by a `_Bar`. The
host checks `Widget.canUpdate` (runtime type and key) in `didUpdateWidget`:
same → `didUpdateWidget` on the funi state; different → dispose the old funi
state, create and mount a new one. Funi keys become native
`ValueKey<funi.Key>`s, so keyed children move with their state. Tested on
both renderers (`state kept on rebuild, replaced on type change`).

### 4.3 Inherited widgets

`dependOnInheritedWidgetOfExactType<T>()` walks the native ancestors to the
nearest inherited host whose funi widget has the runtime type `T`, then calls
the native `dependOnInheritedElement`: precise rebuilds, as in Flutter
(`Theme.of rebuilds on theme change`, both renderers). The walk is O(depth);
fine so far, a per-host type map is the optimization if it shows up.

### 4.4 Primitives are sealed

`PrimitiveWidget` is a sealed class: each renderer converts the primitives
with a `switch` that has **no default case**, so adding a primitive does not
compile until every renderer maps it. The earlier experiment used `is`
chains, where a missed widget silently rendered as nothing (seven places to
touch by hand for each new widget).

### 4.5 When a primitive needs the context

The Flutter renderer converts the primitives at once: the native Material
widgets read the native `Theme`, which the renderer keeps in sync (funi
`MaterialApp.theme` and funi `Theme` become native `ThemeData` too).

The jaspr renderer reads the funi theme itself while converting (app bar and
fab colors, scaffold text style), with the context of the nearest host. A
primitive built right below an inherited widget in the same `build` would
then miss it, so the child of an inherited host is converted lazily, below
it (`_FuniLazyHost`).

### 4.6 One object per platform

`FuniUi` is the only thing a native app touches: `funiUiFlutter.runApp(app)`,
`funiUiJaspr.runApp(app)`. Each also exposes the conversion
(`funiUiFlutter.widget(w)`, `funiUiJaspr.component(w)`) to embed funi in an
existing Flutter app or jaspr site (and in tests: `pumpWidget`,
`pumpComponent`).

The lifecycle methods are `@protected` like Flutter's; renderers call them
through extensions exported by `package:funi_ui/funi_ui_renderer.dart` only,
so the app api stays clean.

### 4.7 Theme parity

`ColorScheme.fromSeed` is computed in pure Dart with material_color_utilities,
the package and algorithm Flutter uses (`SchemeTonalSpot`, contrast 0; 0.13.0
resolved, the version Flutter pins): a test checks the roles equal Flutter's
for 3 seeds × light/dark, another every role (34) of each of the 9
`DynamicSchemeVariant`s × light/dark (`surfaceTint` is the primary, as
Flutter's `fromSeed`). `TextTheme` holds the Material 3 (2021) scale
values Flutter uses. So `Theme.of(context).colorScheme.inversePrimary` is the
same color in the browser and in Flutter. The Flutter renderer builds the
native scheme from the same seed and variant, then puts the funi roles on
top.

### 4.8 Icons

`IconData` keeps Flutter's code point (`Icons.add` = `0xe047`) plus the
Material name (`add`). Flutter maps it to the **const** native icon (a non
const `IconData` breaks the icon tree shaking of release builds); jaspr
inlines the svg path (no icon font to download), and falls back to a
Material Symbols ligature for an unknown icon.

## 5. Primitive mapping

| funi | Flutter | jaspr html / css |
|---|---|---|
| `MaterialApp` | `MaterialApp` with `theme`, `darkTheme`, `themeMode` (+ funi `MediaQuery`, `Theme` of `themeFor`, `Localizations` around `home`) | `<title>` (Document.head), base `<style>`, `div.funi-app` (fixed, full window, surface colors, `color-scheme` light or dark) |
| `MaterialApp.router` | `MaterialApp.router`, the funi delegate and parser behind two adapters (§5.2), the screen the one page of a `Navigator` (its overlay: the tooltips of a FAB; its routes: the menu of a dropdown) | the same app, the screen of the delegate, the url in the hash or the path of the page (§5.2) |
| `MediaQuery` (`platformBrightness`) | from `MediaQuery.platformBrightnessOf` of the native app | `prefers-color-scheme` (`matchMedia`, rebuilt on its change event); light on the VM |
| `MediaQuery` (`disableAnimations`, §14.4) | from `MediaQuery.disableAnimationsOf` of the native app | `prefers-reduced-motion: reduce` (`matchMedia`, rebuilt on its change event); false on the VM |
| `Scaffold` | `Scaffold` | `div.funi-scaffold` flex column: app bar, `<main>` (the rest, not scrolling, its child fills it), the fab 16px from the bottom end of `<main>`, the bottom bar |
| `AppBar` | `AppBar` (any funi widget is wrapped in `PreferredSize`) | `<header>` (56px or `toolbarHeight`), `<h1>` titleLarge on one line, 16px title spacing, actions centered; `leading` (no implied back button: funi has no navigator) in a 56px box, the title 16px after it (72px) |
| `FloatingActionButton` | `FloatingActionButton` | `<button>` 56px, radius 16, primaryContainer, elevation 6 shadow, state layer on hover/press, `title` + `aria-label` from the tooltip |
| `Material` | `Material` | box: background (surface), radius, M3 elevation shadow, bodyMedium onSurface text |
| `InkWell` | `Semantics(container, button)` + `InkWell` when enabled | box `role=button tabindex=0`, click + Enter/Space, an ink layer *below* the child (`z-index: -1`, Flutter's hover 4%, focus 12%, highlight `#BCBCBC` 40%) |
| `Card` | `Card` | box: margin 4, radius 12, surfaceContainerLow, elevation 1 shadow |
| `Center` | `Center` | flex, centered, fills its parent (`flex: 1`, `align-self: stretch`) |
| `Row`, `Column` | `Row`, `Column` | flex row / column, `justify-content` / `align-items`; a `max` row is `width: 100%`, and fills the width allowed through a padding or a container around it too (`funi-fill-w`, as Flutter's: an info row in a column not stretching was as narrow as its texts; 2026-12-15); a stretched column takes the whole width it is allowed, as Flutter's, and so does a `Container` (no width) or a `Padding` around one: `funi-fill-w`, they grow in a center or an align (max-width content in a `Center`; 2026-12-04, the shop). Around a widget built later (a stateless or stateful one, whose build has not run when its parent is converted) such a box is `funi-pass-w`, and the page decides: it fills when what was built does (css `:has()`, up to four such boxes deep; 2026-12-05, a form in a max-width container was as narrow as its text) |
| `Expanded`, `Flexible` | `Expanded`, `Flexible` | `flex: n 1 0` (tight) / `flex: 0 n auto` (loose), min size 0 |
| `SizedBox` | `SizedBox` | box of the size, `flex: none`; an infinite size (`double.infinity`) is the room allowed, as Flutter's: no css size, `funi-fill-w` / `funi-fill-h` (the same for a `Container`, its infinite min constraints, an `Image`) |
| `Padding` | `Padding` | box with `padding` |
| `Container` | `Container` | box: size, constraints (min/max), padding, margin, color or decoration; its min and max widths give way to a width its parent sets, as Flutter's tight constraints win (`--funi-tight-w`, §5.1; 2026-12-15); without a child nor constraints it fills the room its parent gives, as Flutter's (`funi-fill-w`, `funi-fill-h`: the width of a column, the height of a row, a center), none where unbounded |
| `ClipRRect` | `ClipRRect` | box `overflow: hidden`, radius, `max-width: 100%` (as wide as its parent gives: stretched in a column, its child's width in a `Center` or a `Row`) |
| `Align` | `Align` | a flex column, then a row, whose `::before` / `::after` spacers grow in the ratio of the alignment; a child filling the width takes the whole row (`funi-align-row-fill`, or found by the page when it is built later) |
| `Stack` | `Stack` | a css grid of one cell: the children not positioned overlap in it (the stack as big as the biggest, `fit: expand` stretches them), aligned by the grid or an align box; `overflow: clip` for `Clip.hardEdge` (the default) |
| `Positioned` | `Positioned` | `position: absolute`, its edges and sizes in px |
| `Opacity` | `Opacity` | a box with `opacity` (an invisible child keeps its place and the pointer, on both) |
| `Transform.translate`, `Transform.scale` | the same constructors | a box with `transform: translate(x, y)` or `scale(x, y)` and its `transform-origin` (the alignment, in %): the layout does not change, as Flutter's |
| `IgnorePointer` | `IgnorePointer` | `pointer-events: none` (`funi-ignore`) on the box, and on the box a stack puts around it to place it (`:has`): an element is in the way of the pointer where it paints nothing, a Flutter `Positioned` is not |
| `AnimatedOpacity` | `AnimatedOpacity` (its controller) | the `Opacity` box with `transition: opacity <ms> <curve>` |
| `AnimatedPositioned` | `AnimatedPositioned` | the `Positioned` box with a `transition` on its six properties; from or to `auto` (a null distance) it jumps, as Flutter's |
| `AnimatedScale` | `AnimatedScale` | a box with `transform: scale(s)`, its `transform-origin` and a `transition` on `transform` |
| `AnimatedSlide` | `AnimatedSlide` | a box with `transform: translate(x%, y%)` (a css percentage is of the element's own box, as the offset is of the child's size) and a `transition` on `transform` |
| `DefaultTextStyle.merge` | `DefaultTextStyle.merge` | a box with the css of the style, inherited by the texts below field by field (which is a merge; no background: css does not inherit it and would paint the box) |
| `Curve`, `Cubic`, `Curves` | Flutter's `Curves.linear` for the linear cubic, a `Cubic` of the same control points otherwise | `linear`, or `cubic-bezier(a, b, c, d)` (`Curves.ease`, `easeIn`, `easeOut`, `easeInOut` have the control points of the css keywords) |
| `context.findRenderObject()`, `RenderBox`, `WidgetsBinding.instance.addPostFrameCallback` | the render box of the widget (attached, with a size); `SchedulerBinding.addPostFrameCallback` | the first element the widget built, measured when asked (`getBoundingClientRect`), the scale above it taken out; jaspr's post frame callbacks; no box on a server (§14.1) |
| `GestureDetector` | `GestureDetector` (opaque, `DragStartBehavior.down`; the pan recognizer only when a pan callback is set) | its child's element with a click (a tap, after 300ms when a double tap is listened to), pointer down/move/up (a long press: 500ms within 18px), no text selection, no long press menu; a pan: the pointer captured at its down, started past 2px (a mouse) or 36px (a finger) at the down position, its moves as deltas, ended by the up, cancelled by `pointercancel` or a lost capture, no click after it; `funi-pan` (`touch-action: none`) |
| `MouseRegion` (`cursor`) | `MouseRegion` | a box with the css `cursor` (`grab`, `nwse-resize`...) |
| `DropTarget` (`desktop_drop.dart`) | desktop_drop's `DropTarget` (its files only, no folders) | a box (`funi-drop-target`) counting `dragenter` / `dragleave` of files (`dataTransfer.types` has `Files`), its `drop` the `File`s as `XFile`s; the page's own `dragover` / `drop` stopped while one is mounted (a file dropped beside it is not opened by the browser) |
| `openFile`, `saveFile` (`file_selector.dart`, no primitive: `FuniPlatformServices`) | file_selector's `openFile`; `getSaveLocation` then `XFile.saveTo` (on the web cross_file's download) | a hidden `<input type=file>` (`accept` from the type groups) clicked in the gesture; the bytes downloaded by an `<a download>` of a `Blob` url (revoked a minute later), no location asked |
| `TextButton`, `ElevatedButton`, `FilledButton`, `OutlinedButton` | the same, of the converted `ButtonStyle` | `<button>`: the style resolved by Flutter's order (own, theme, Material 3) for rest and disabled, then hovered, focused, pressed as css variables (`--funi-bg-hover`...), a `::before` state layer; labelLarge, 18px icons 8px from the label; a 48px tap target (a margin) |
| `IconButton` (`.filled`, `.filledTonal`, `.outlined`) | `IconButton` | the same `<button>`, 40x40, round, `title` + `aria-label` from the tooltip |
| `TextField` | `TextField` of a native controller kept in step with the funi one, the converted `InputDecoration` | `div.funi-field`: a box (fill, underline or outline `fieldset` with its notch `legend`), the `<label for>` floated by a class (a text, `always`) or `:focus-within` (`auto`), the `<input>` or `<textarea>` (type, `inputmode`, `enterkeyhint`, `autocomplete` and `name` from the first hint), the icons, the helper or error (`role=alert`) and counter line; every size from `InputDecoratorLayout` (Flutter's rules, §9), the colors per state as css variables |
| `Checkbox` | `Checkbox` | a `role=checkbox` `<button>` 48x48, `aria-checked` (`mixed` for null), an 18x18 box, an svg check or dash |
| `Switch` | `Switch` | a `role=switch` `<button>` 60x48: a 52x32 track, a thumb of 16 (off), 24 (on), 28 (pressed) sliding in 300ms |
| `AutofillGroup` | `AutofillGroup` | `<form novalidate>` around its child, never submitted (`onsubmit="return false"` before the page is live, a `submit` listener after); a plain box in another group (html forms do not nest) |
| `RadioGroup` | a `RadioGroup<Object?>` around the funi group (the native radios below find it, whatever their type) | a `role=radiogroup` box: the arrow keys focus and pick the next or the previous enabled radio, around the group |
| `Radio` | `Radio<Object?>` | a `role=radio` `<button>` 48x48, `aria-checked`: an 18px circle (a 2px ring), a 9px dot; Tab stops on the selected radio only |
| `CheckboxListTile`, `SwitchListTile`, `RadioListTile` | the same | the `ListTile` html with the role of its control (`checkbox`, `switch`, `radio`) and `aria-checked`: a click, Enter or Space on the tile toggles it; the control in it a `<span aria-hidden>` of its look, 40 high (Flutter's shrunk tap target), before or after the title by `controlAffinity` |
| `FilterChip`, `ChoiceChip` | the same | a `<button aria-pressed>` 48 high, 48 wide at least; in its middle the visible box (38 high: 8 padding, 1px border, radius 8), a 20px svg check before the label (labelLarge, 8 padding each side); an ink layer on hover, focus and press; the content of a disabled chip at 38% |
| `DropdownButtonFormField` (`RawDropdownField`) | `DropdownButtonFormField<Object?>` (its value the funi field's, through `initialValue`; its error the funi one) | the field of a `TextField` (the same decorator: label, border, helper, error) around the selected item or the hint (titleMedium), a 24px arrow at the padding of the field, and over the box a transparent native `<select>` (an `<option>` per item, its text): the list, the focus and the keys are the browser's |
| `DropdownMenu` (`RawDropdownMenu`) | `DropdownMenu<Object?>`, its text in a native controller kept in step with the funi one; the label of an entry a `Text` measured again when a font loads (as wide as its widest label in the fonts loaded: on the web they arrive after the first frame, the menu kept the width of the fallback font, 8.8px less in the parity harness, 2026-12-15) | an outlined field (the same decorator; the theme's `InputDecorationTheme` not used, as Flutter's) showing the label of the picked entry (bodyLarge), the arrow in a 56px box (Flutter's `IconButton` in a 4px padding), on a desktop (a fine pointer, a browser with popovers) an `<input>` (a combobox) opening Material 3's menu, typed to search or filter; as a button, on a phone or without popovers, a transparent native `<select>` over the box; sized as Flutter's: the widest entry of its menu (labelLarge, 16 before, 12 after, 64 at least) or label (bodyLarge, 4 on each side), plus 56 (the arrow) and 16 (40 with a leading icon), 112 at least, said to the browser by hidden rows of the entries (`contain: inline-size` keeps the text and the helper out of it); `width` fixed, `expandedInsets` the parent's width |
| `IntrinsicHeight` | `IntrinsicHeight` | nothing: a css row stretches its children to the tallest by itself |
| `Wrap` | `Wrap` | flex `wrap`, `column-gap` / `row-gap` |
| `LayoutBuilder` | `LayoutBuilder`, exact (its constraints as funi's) | **an approximation (§7)**: a box as wide as allowed (`funi-fill-w`, its child placed as the parent places its own, `align-items: inherit`), its width measured in the page after the first build (a post frame callback: built again before the paint), then at each change (a `ResizeObserver`, at most once a frame: a width following what is built flickers, never freezes the page), the builder run again; **the width only** (`maxHeight` infinite, the minimums 0); a child of a row: an infinite width, as Flutter's; **on the VM (a server) the window's width (800)**, never measured; a width going back and forth between two layouts within 100 ms is kept at the wider |
| `ListView`, `SingleChildScrollView` | the same | flex column `overflow-y: auto`, children at their own height |
| `ListView.builder`, `.separated` | `ListView.builder`, each item built in a funi context of its native element | the same column, its items built by batches of 20, the next one when the end comes within 250px (on a scroll, a resize, a build leaving room), kept once built; the first batch on the VM |
| `Divider` | `Divider` | a 16px box with a 1px outlineVariant line in its middle, `role=separator` |
| `Text` | `Text` | `<span>` (block) `white-space: pre-wrap`, inline style of the non null fields, `text-align`, one line ellipsis (at most its parent's width, `max-width: 100%`: one line has no smaller min width) or `-webkit-line-clamp` |
| `Text.rich` | `Text.rich`, one native `TapGestureRecognizer` per funi one (kept across rebuilds, the stale ones disposed after the frame) | the same block span; a styled `TextSpan` an inline `<span style>`, a span with a recognizer `<span class=funi-link role=link tabindex=0>` (click, Enter; the innermost wins) |
| `ListTile` | `ListTile` in `Semantics(container: onTap != null)` | `div.funi-list-tile` flex row: the leading box (labelSmall, min width 24 + gap 16), the text column (title bodyLarge onSurface, subtitle bodyMedium onSurfaceVariant), the trailing box (min width 32); min height 56/72/88 (dense 48/64/76), padding 16/24 + 8, `--funi-icon-color` for the icons (onSurfaceVariant, primary when selected), disabled colors 38%, `role=button` when tappable |
| `Icon` | `Icon` (const native icon) | `<span>` + inline `<svg>` |
| `showDatePicker`, `showTimePicker` (no primitive: the `PlatformBuildContext` of the renderer) | Flutter's `showDatePicker`, `showTimePicker` from the native element (every parameter mapped) | the app's modal host: a `<dialog>` per picker over the page (`showModal()`: the rest inert, the focus kept in it, Escape cancels, a click on the backdrop too when `barrierDismissible`), the dialog surface (surfaceContainerHigh, radius 28, elevation 6, backdrop black 54%) around `DatePickerDialogBody` / `TimePickerDialogBody`, the dialog focused (a field of autofocus keeps the focus), closed before it is removed (the focus goes back); `<dialog open>` on the VM |
| `MaterialLocalizations.of` | an adapter over Flutter's (`GlobalMaterialLocalizations`) | dates, times and numbers from the browser's `Intl` (`DateTimeFormat` in UTC, `NumberFormat`, `Locale` week info: any locale), the time format from its short time style, Material's strings of 7 languages (en, fr, es, de, it, pt, nl, copied from Flutter's); US English on the VM |
| `Image` (`.network`, `.asset`) | `Image` of a `NetworkImage` / `AssetImage` (a failed image keeps its size, empty) | `<img>` `object-fit` (scale-down by default, as Flutter), `alt` from `semanticLabel`; the `src` of an asset is its key (§5.3) |

Web pages (§13):

| funi | Flutter | jaspr html / css |
|---|---|---|
| `Link` (`link.dart`) | url_launcher's `Link`, its builder given `followLink` | `<a href>` (`target=_blank rel=noopener` for a new tab), its builder given no `followLink` (the anchor follows); a box without a uri |
| `Semantics` (`container`, `header`, `headingLevel`, `label`, `image`, `liveRegion`) | `Semantics` | `<h1>`..`<h6>` (`header` alone: `<h2>`), `aria-label`, `role="img"`, `aria-live="polite"` with `aria-atomic`; nothing for `container`, an element is apart already |
| `ExcludeSemantics` (§14.4) | `ExcludeSemantics` | a box with `aria-hidden="true"` |
| `ExcludeFocus` (§14.5) | `ExcludeFocus` | a box with `inert`: the pointer and the screen readers go with the focus |
| `FocusNode`, the `focusNode` of the buttons, `IconButton` and `InkWell` (§14.6) | a `FocusNode` of Flutter for each | the element of the control: `focus()`, `document.activeElement`, its `focus` and `blur` events; nothing added to the page |
| `CallbackShortcuts` (`SingleActivator`; `LogicalKeyboardKey` of `services.dart`; §14.4) | `CallbackShortcuts` | a box with a `keydown` listener (and a `keyup` one, for the space bar of a button) |
| `DocumentHead` (`funi_ui_web.dart`) | its child, the window title (`Title`) | `Document.head`: title, description, canonical, `hreflang` alternates, robots, `meta`, Open Graph `property`, JSON-LD |
| `ResponsiveGrid` (`responsive.dart`) | `LayoutBuilder`: the same columns, each row the `Expanded` items of a stretched `Row` in an `IntrinsicHeight` | `display: grid`, `repeat(auto-fill, minmax(min(100%, M), 1fr))`, the gaps |
| `ResponsiveRow` (`responsive.dart`; `ResponsiveRowChild(minWidth:, flex:)`) | `LayoutBuilder`: the runs of `responsiveRowRuns`, each a `Row` of `SizedBox(width:)` children at their top, the runs in a `Column` | `display: flex; flex-wrap: wrap`, each child `flex: F 1 Mpx` (`min-width: 0`), `column-gap`, `row-gap` |
| `VectorShape` (`vector_shape.dart`) | a `CustomPaint` of the parsed path, scaled to the box and centered, filled then stroked | a box holding an inline `<svg viewBox>` with one `<path>` (`fill`, `stroke`, `stroke-width`), nothing clipped (§14.3) |

`ListenableBuilder`, `ValueNotifier`, `ThemeExtension` and `ThemeMode`
are pure funi (no primitive): the same code on both renderers, as `Form`,
`FormField`, `TextFormField` and `GlobalKey`.

Decorations: Flutter's blur radius becomes a css blur of `2 × (0.57735 ×
radius + 0.5)` (the same sigma), a linear gradient an angle from its begin
and end (exact in a square box), a uniform border one `border`.

### 5.1 The css layout model

Flutter passes constraints down, css sizes from the content up; the jaspr
renderer gets close with a few rules (`funiBaseCss`):

- every element is `border-box`: a Flutter size includes the padding and
  the border;
- every single child box (padding, container, sized box, card, material,
  ink well, clip) is a flex column that **gives its child its whole size**:
  the width by `stretch`, the height by `flex: 1`. That is what Flutter does
  when it passes a tight constraint down: a tile stretched by its row
  (`IntrinsicHeight` + `stretch`) fills it down to its ink well, a list in
  a padding fills the scaffold body and scrolls. No margin collapses
  anywhere (flex);
- the scaffold body and an expanded child do the same;
- a list or a scroll view gives its children their own height (a Flutter
  unbounded height): a center or a column in it is as tall as its content;
- a center fills its parent along both axes;
- whether the parent sets the width of a box (Flutter's tight width
  constraints) is the css variable `--funi-tight-w`, inherited: 1 in a
  column stretching its children (`funi-column-stretch`), a list, an
  expanded child of a row, a cell of a grid or a responsive row, the
  child of a box of a fixed width (`funi-sized-w`); 0 in a center, an
  align, a column not stretching, a row, a wrap, a stack, a button, the
  scaffold body (Flutter's are loose); a single child box passes it on. A
  `Container`'s min and max widths give way to it: in a stretched column
  a box at most 220 wide fills the column, as in Flutter (2026-12-15).
  So does a fixed width (`SizedBox`, `Container`): it stays in pixels,
  its min and max widths 100% when the parent sets the width (a
  percentage in the width itself would count as `auto` in a parent sized
  by its content); a 64px box in a 64px outlined place is 62 wide, in
  its border (the effects page, 2026-12-15).

Known gaps: a Flutter `Container(color)` alone in a scaffold body (loose
constraints) shrinks to its child, the funi box fills the body; a Flutter
`Row` whose children are too wide overflows (an error), css shrinks them
and wraps the text; an `Image` of a width keeps it in a stretched box,
Flutter's tight width wins (the variable could carry it, as for a
`SizedBox`: no page needs it yet).

For the counter both renderings are the same within a pixel or two; for
the Sylvora screens (cards, grids, wraps, images, gradients, shadows,
ink wells) too, but for the weight of the bold text (headless Chrome
screenshots of the two web builds side by side).

### 5.2 Routing: the url

An app that follows the url is a `MaterialApp.router` with a
`RouterDelegate` (holds the current screen, notifies its listeners when it
changes, builds the app for it, handles the system back button) and a
`RouteInformationParser` (a url to a configuration and back). Both are
Flutter's classes with Flutter's contract, written once in the pure Dart
app (Sylvora: `SylvoraRouterDelegate`, `SylvoraRouteParser`).

- **Flutter**: one native delegate per funi delegate (an `Expando`), which
  forwards the notifications, and a native parser; Flutter's `Router` does
  the rest: the url strategy on the web (below), `defaultRouteName` and the
  system back button elsewhere.
- **jaspr**: a router host reads the url on start (`/` without a route),
  parses it on each `popstate` and `hashchange` (a back, a forward, a hash
  typed in; both may fire, the second is ignored), pushes the url of each
  new configuration of the delegate (`history.pushState`, a new entry) and
  replaces the url after a parse (an unknown url redirected to the home
  loses its route). The same urls as Flutter's, so the same links work in
  both builds. On the VM (jaspr_test, server rendering) there is no
  browser: `funiUiJaspr.component(app, location:
  Uri.parse('/actualites/42'))`.

**The url strategy** (2026-12-04), Flutter web's, given to `runApp`:
`funiUiFlutter.runApp(app, urlStrategy: FuniUrlStrategy.path)`, the same
on `funiUiJaspr` (and `component`, `renderFuniPage`).

- `FuniUrlStrategy.hash` (the default, Flutter's): `/#/actualites/42`, any
  static host, no rewrite.
- `FuniUrlStrategy.path`: `/actualites/42`; the server serves the page for
  every path of the app, and the page has a `<base href>` (its folder:
  `/` in the jaspr apps' `web/index.html`; a host serving the app under a
  path writes that path) so its script and assets load from any path.
  jaspr: the route is the path of the page minus the folder of the
  `<base href>`, with its query.
- The page enforces one whatever the app asks for (`webUseUrlStrategy` of
  `tekartik_app_flutter_common_web_utils`, what the Flutter renderer
  calls): `?url-strategy=hash` (or `path`) in its url, then `<meta
  name="url-strategy" content="hash">`. So a host can write the `<base
  href>` of the site and a `<meta name="url-strategy">`: `path` where it
  serves the page for every path, `hash` at an address where only the
  entry is served (the preview of a build), and the same build works at
  both.
- **Links**: a funi `Link` to a route of the app (a path, no host) in a
  router app. jaspr: its `href` in the strategy (`#/b` on the page, or
  `/<site>/b`), a click (no modifier key) pushes the route without loading
  the page. Flutter: url_launcher's `Link` pushes the route to the
  `Router` (no scheme: an internal route) and writes the href of the
  strategy on the web. Without a browser, the links start with the
  folder given (`component(basePath:)`, the `base` of `renderFuniPage`).
- The examples: Sylvora, the shop and the playground ask for the path
  strategy (their host serves the page for every path); the landing site
  is static pages (a page per folder), the counter apps have no routes.

Not yet: `Navigator` pages (a stack, push and pop, the back button of a
screen), state in the history entries, a nested `Router`.

### 5.3 Assets

A funi app is a package (the code the two runner apps share): its assets
are package assets, files of its `lib/` folder, named as Flutter names
them. `Image.asset('assets/logo.webp', package: 'funi_sylvora')` is
`lib/assets/logo.webp` of funi_sylvora, its key
`packages/funi_sylvora/assets/logo.webp`.

- **Flutter**: the app declares the folder in its pubspec (`flutter:
  assets: - packages/funi_sylvora/assets/`, `lib/` implied; a pure Dart
  package works), Flutter web serves it at
  `assets/packages/funi_sylvora/assets/logo.webp`.
- **jaspr**: `jaspr build` (build_runner) already writes the `lib/` folder
  of every package in `packages/<package>/`: the url of an asset is its
  key, relative to the page. `pruneFuniJasprBuild`
  (`package:funi_ui_jaspr/build.dart`) then removes what must not be
  served, the Dart sources of every package (a private app's code
  included), and keeps the assets the app's pubspec lists in Flutter's
  form (`funi: assets: - packages/funi_sylvora/assets/`). `jaspr serve`
  serves `packages/` as is.

Not yet: resolution variants (`2.0x/`), an asset bundle to read an
asset's bytes (json, text). Font files are assets too (`FontAsset`, §12).

### 5.4 funi widgets in a Flutter app

A Flutter app uses funi widgets anywhere in its tree:
`FuniWidget(const SomeFuniWidget())` (`funiUiFlutter.widget(w)` is the
same). The funi widgets below it see:

- the theme of the app, converted (`funiThemeData(Theme.of(context))`: the
  roles of its `ColorScheme`, its type scale with the font sizes
  `Theme.of` adds for the locale), unless a funi `theme` is given;
- its locale (`Localizations.localeOf`), with the funi
  `localizationsDelegates` of their own messages.

On this renderer a funi widget is a Flutter widget (each primitive a
native widget, each funi state a native state): they mix with the native
ones, show in the inspector and keep their state on a hot reload. So a
Flutter app can take funi screens one at a time, and a funi package can
be used by a plain Flutter app. The other way, a native Flutter widget
inside a funi tree, is the escape hatch of §7, not done.

## 6. The Flutter tools on the host

What running `funi_counter_flutter_app` with `flutter run -d linux` (or any
device) gives, by design (the Linux debug build is done; hot reload is
checked with `reassembleApplication` in a widget test, a live session with
an edit is still to do):

- **hot reload**: edit `funi_counter`, reload; the funi states are kept (they
  live in the native states), `State.reassemble` is called on them, the
  builds re-run with the new code;
- **hot restart**, **the debugger** (breakpoints in the funi app code), the
  **DevTools** performance, memory, network and logging views: plain Dart;
- **the widget inspector**: the tree shows the hosts named after their funi
  widget (`CounterHomePage`, `_ThemeReader`, via `toStringShort`) and a
  `funi` property; the primitives show as the real Material widgets.

Limits seen so far:

- "select widget" in the inspector goes to the renderer source, not to the
  app line: Flutter's `--track-widget-creation` instruments the constructors
  of Flutter widgets only, funi widgets have no creation location;
- the inspector's summary tree shows the widgets created in the app's
  package; the hosts are created in funi_ui_flutter (add its folder to the
  inspector's pub root directories, or use the full tree);
- what Flutter shows is not what jaspr renders: a layout bug of the css
  emulation only shows in the browser. A visual parity harness (§8) is the
  answer.

## 7. Differences that will matter

- **Layout model.** Flutter passes constraints down; css lays out with
  flexbox, percentages and intrinsic sizes (§5.1). Center, Column, Row,
  Expanded, Flexible, Padding, SizedBox, Container, IntrinsicHeight (in a
  stretched row), ListView, Stack (a grid of one cell), Align map well;
  custom render objects do not. **LayoutBuilder only roughly**
  (2026-12-06): css has no constraints, so the page measures the box
  and the builder runs again. The width only (`maxHeight` is always
  infinite in html, where Flutter gives a `Scaffold` body's height);
  one build more in the browser (the window's width, then the width
  measured, before the paint); and **never for a page rendered on the
  server**: there is no box to measure, the html is built for the
  window's width the server assumes (800) and jumps to the real
  layout when the script starts (search engines index the 800 one).
  Its box fills the width allowed: the width is Flutter's in a column,
  a center, an align, an expanded, a box without a width, a scroll
  view, a body (`layout_builder_browser_test` and Flutter's test, the
  same numbers), not in a parent as wide as its content (a `Column` in
  a `Center`, a `Stack`, a `Wrap`). Rule: a primitive enters funi only with a
  css mapping that holds, tested on both sides. A known gap: a `Column`
  (main axis size max) in a `Center` or an `Align` takes the whole height
  in Flutter (its children at its top by default), only its children's in
  html (found with the fill tests of the shop, 2026-12-04; not mapped yet,
  the width is: `fill_test` / `fill_browser_test` use `min` columns).
  What fills the width is known for a stretched column, an infinite width
  and the boxes around them (a container without a width, a padding),
  through widgets built later too (2026-12-05), and a `max` row
  (2026-12-15); not yet through a card, a sized box with a height only or
  a nested center: in a `Center` these are as wide as their content in
  html, as wide as allowed in Flutter.
- **Semantics.** A bare Flutter `InkWell` merges its text and its tap into
  the nearest semantics node (a whole card became the button of its "read"
  link); funi makes an enabled ink well a button node of its own on Flutter,
  as its `role=button` element on the web.
- **Lazy lists.** A Flutter `ListView.builder` builds what it shows and
  250px more, and disposes of what scrolls far away (a widget test scrolls
  to an item before finding it). The funi html one builds by batches as
  the end comes near and keeps what it built: no item height needed, an
  open list works, the browser's find in page sees what is built; a list
  of thousands of items keeps them all in the DOM (next: `content-visibility:
  auto` to skip painting them, a windowed list when the item extent is
  known). A `ListView` of children holds them all, on both sides.
- **ClipRRect.** Until 2026-12-03 the html one was as wide as its child
  (`width: fit-content`, for an image): a clipped column of a list, or a
  stack of positioned children only (no width of its own), was narrow or
  empty in html. Now it passes its constraints as Flutter's does
  (stretched in a column, its child's width in a `Center` or a `Row`,
  `max-width: 100%`); the Sylvora pages did not change.
- **Inputs.** The html field is the browser's: its caret, selection,
  spell check, autofill, IME and context menu, its password manager (good
  on the web; Flutter web draws its own over a hidden input). Known
  differences: a `GestureDetector` is opaque (taps on its transparent
  parts count, Flutter's default `deferToChild` does not); the buttons
  and toggles have a 48px tap target always (Flutter's `padded`, the
  mobile default; `shrinkWrap` is not mapped); the states css gives are
  rest, hovered, focused, pressed and disabled (a `WidgetStateProperty`
  resolving other sets is not followed); no `alignLabelWithHint` yet (the
  resting label of a field of several lines is centered in it, Flutter's
  default); the icons of a field keep their color under the mouse; a
  focused field keeps its focus colors under it (as Flutter; fixed
  2026-12-03, the hover rule won); the counter counts
  runes (Flutter: characters, grapheme clusters). The hover rules of the
  buttons and toggles apply only to a device that hovers (`@media (hover:
  hover)`: none on a touch screen, nor in headless Chrome).
- **Form controls (2026-12-04).** The list of an html dropdown is the
  browser's (the picker of a phone, a popup and the arrow keys on a
  desktop), Flutter's is its own menu: in html an item is its text (that
  of its `Text`, else its value), not its widget; `onChanged` is called
  when another item is picked (Flutter calls it for the same one too); a
  long item is cut with an ellipsis in the field (Flutter overflows
  unless `isExpanded`). A hint given as `decoration.hintText` (not as
  `hint:`) is 2px lower in Flutter, whose decorator lays its own hint out
  too: not reproduced. Flutter's menu is a route: a funi router app has a
  `Navigator` of one page on Flutter for it (it had an `Overlay` only,
  the menu threw). Autofill: an html field gives the token of its first
  hint only (as Flutter web does: several tokens are not a list of
  choices in html); Flutter web passes the hints it has no token for as
  they are (`addressCity`, which a browser ignores), funi maps them
  (`address-level2`) on both renderers; a dropdown has no hint (Flutter's
  api has none). The control of a list tile has no hover or pressed look
  of its own in html (the tile has its ink), a radio group moves with the
  arrow keys on both. Chips: no avatar, no delete button, no chip theme
  yet. Still missing for forms: `Slider`, `SegmentedButton`, input
  formatters. The helper or the error of a field is one line, an
  ellipsis at its end, on both (Flutter's `helperMaxLines` and
  `errorMaxLines`, null, are not in funi yet; html wrapped them before
  2026-12-04).
- **DropdownMenu (2026-12-04, typed 2026-12-05).** html, on a desktop (a
  fine pointer, a browser with popovers): the field is an `<input>` (a
  combobox) and a press opens Material 3's menu, its entries with their
  icons and `labelWidget`, `menuHeight` high at most; the text can be
  typed, as Flutter's (`enableSearch` highlights the first entry
  containing it, `enableFilter` keeps only those). As a button
  (`requestFocusOnTap` false or `selectOnly`) a transparent `<select>`
  over the field keeps the focus, the value and the keys. On a phone or
  a tablet (a coarse pointer) or in a browser without popovers the menu
  is the list of the browser (its picker): the labels only (no icons, no
  `labelWidget`), the text cannot be typed. Width: Flutter measures the
  entries of its first build only (an update of the entries in place
  keeps that width), html the current ones: key the menu by what changes
  its labels (the language), so Flutter measures them again.
- **Pickers (2026-12-04).** The html date picker is Flutter's portrait
  calendar only: no typed entry mode (no pencil button; the input modes
  show the calendar), no landscape layout (Flutter's when the window is
  wider than tall), the years paged by 18 with the arrows of the months
  (Flutter scrolls them; the first page is where its scroll starts: the
  year in the third row, no empty row at the end). The html time picker
  is Flutter's input mode only (two fields, AM and PM; no dial, no clock
  button), whatever the entry mode asked. Dates and times in html come
  from the browser (`Intl`): the same as Flutter's for en and fr (checked
  in tests), close elsewhere; a language outside the 7 of the table has
  Material's English strings with its own dates. No `showDateRangePicker`,
  no picker theme (`DatePickerThemeData`) yet. No transition: Flutter's
  dialog fades and scales in, the html one appears.
- **Text.** Browser fonts and line breaking against Flutter's. Close, not
  identical. An app without a font of its own is drawn in Roboto: the
  html names it first (the page has to load it, or the system font
  draws), Flutter web fetches it. The examples bundle theirs (Poppins,
  `MaterialApp.fonts`, `example/funi_demo_fonts`), each weight a file
  in both renderers. A Flutter web build without one fetches Roboto Regular
  only (one file, unless the app bundles a `Roboto` family): its medium
  texts (w500: a title, a label, a button, a chip, the value of a
  dropdown) are drawn regular, where html and a device have the medium
  weight (seen in the side by side shots of the registration form,
  2026-12-04). With the fonts bundled, Flutter web still looks lighter,
  at every weight: the same files (Poppins Medium is 1.8px wider than
  Regular on an 11px caption, and the caption is as wide on both), the
  same darkest color, about 20% less ink for a w400 line as for a w500
  one. The glyph edges: Chrome's text darkens them on Linux, Flutter's
  canvas (skwasm) paints plain grayscale coverage. Not a font weight to
  fix (parity harness shots, 2026-12-15). A face the app lacks is made up
  differently: Flutter (Skia's matching) lets a face of the exact weight
  beat one of the slant and slants it (w600 italic with Poppins SemiBold
  and Italic 400: the SemiBold slanted), the browser keeps the slant
  first and thickens the Italic one (2.4px narrower on a 172px line).
  The html cannot choose as Flutter: a text does not know the weight it
  inherits through css. Ship the face (`poppinsSemiBoldItalicFont`, the
  effects page, 2026-12-15). `monospace` is no font for Flutter web
  (no font of the system there): it draws in Roboto, the html in the
  browser's monospaced font (63px wider on a line of code). Ship a code
  font (the markdown page's code is in JetBrains Mono, 2026-12-15).
- **Gestures, scrolling, focus, animations.** Native DOM behavior on the web
  (good: native scroll, selection, find in page, accessibility), Flutter's on
  the host. Animations need their own design (css transitions vs Flutter
  controllers).
- **Rich text.** A css `text-decoration` set by a span cannot be removed
  by a span inside it (`TextDecoration.none` there is ignored on the web,
  honored by Flutter). Flutter's semantics node of a link spans the lines
  it wraps on, the html one is its own text.
- **Density.** Flutter uses a compact visual density on desktop platforms
  and in desktop browsers (a list tile 8px shorter); funi's Flutter theme
  pins `VisualDensity.standard`, the css sizes.
- **History.** Flutter web keeps an extra history entry of its own; the
  jaspr router's history is one entry per screen.
- **Painting.** No `CustomPaint` in the DOM, unless svg or canvas.
- **Escape hatch.** Some widgets have no common form (a YouTube player, a pdf
  viewer, a map): funi needs a way to give per-platform implementations
  without the pure Dart app importing a platform. Open question; candidates:
  a `PlatformView(name, params)` primitive resolved by builders registered in
  each `FuniUi` (`FuniUiFlutter(views: {...})`), which costs the one line
  main a parameter.
- **Size.** The jaspr counter is 242 KB of js before compression (63 KB
  transferred with the html in brotli, 71 KB with its font, the latin
  woff2 subset of Poppins regular; 75 and 84 KB in gzip; 195 KB and 54 KB
  on 2026-12-03, 98 KB with Roboto from a font host then),
  material_color_utilities included; a real app grows with each primitive
  it uses (one `Text`: 33 KB brotli, jaspr alone 30 KB), far below a
  Flutter web build (2.0 MB for the counter, its four Poppins files
  included; measured 2026-12-05).

## 8. Roadmap (proposed)

1. **Layout and content**: Row, Expanded/Flexible, SizedBox, Padding,
   Container (color, padding, radius, border), SingleChildScrollView,
   ListView(.builder), Card, Divider, Image (network, asset), Wrap,
   ListTile. *Started 2026-12-02 with the Sylvora home and news screens:
   all but `ListView.builder`, `Image.asset` and `ListTile` done, plus
   Material, InkWell (taps, so the screens navigate), ClipRRect,
   IntrinsicHeight, gradients and shadows. 2026-12-03: rich text (an
   article's bold, italic and links), ListTile (the Sylvora menu), then
   `Image.asset` (assets shared by both apps, §5.3) and `ListView.builder`.
   Stack, Positioned and Align done 2026-12-03 (with phase 2).*
2. **Input**: TextButton, FilledButton, OutlinedButton, IconButton,
   GestureDetector/InkWell `onTap`, TextField + TextEditingController,
   Checkbox, Switch. *Done 2026-12-03, with ElevatedButton, the icon
   variants, `ButtonStyle` and the button themes, the whole
   `InputDecoration`, `Form`/`TextFormField` and `GlobalKey` (§3); the
   playground's Input group. 2026-12-04: the controls of a registration
   form (autofill, `Radio`, the list tiles with a control, `FilterChip`
   and `ChoiceChip`, `DropdownButtonFormField`; §3); the date and time
   pickers (§3, with a modal host in html); `DropdownMenu` (§3). Next:
   Slider, SegmentedButton, `focusNode` on the fields and focus
   traversal, input formatters.*
3. **Navigation**: Navigator push/pop and named routes, mapped to the url on
   the web (hash or path, jaspr_router) and to Flutter's Navigator; dialogs,
   SnackBar; `Link` / url_launcher. *Started 2026-12-03:
   `MaterialApp.router` (§5.2), each Sylvora screen at its url, browser back
   and forward. Next: `Navigator` pages, dialogs. `Link` done 2026-12-03
   (§13); the path url strategy 2026-12-04 (§5.2).*
4. **Platform**: the escape hatch (§7), MediaQuery (size, dark mode),
   darkTheme / themeMode, a theme extension for a non Material look (the
   steps toward a festenao_theme like solution: §12). *Localization done
   2026-12-03 (§11).*
5. **Web quality**: prerender funi pages with jaspr static mode (SEO, first
   paint; `funiUiJaspr.component` already runs on the VM, the tests do), then
   hydrate (*done 2026-12-03 for the landing page, §13*); a parity harness:
   the same scenario on both renderers, screenshots side by side, a diff.
   *Built 2026-12-15 over the playground: `tool/parity.dart` compares
   the boxes each page measures with funi (`findRenderObject()`, the
   same code on both), Flutter the reference, the pixels for the eye
   only (README, "Parity"). Its texts too (2026-12-15): a text is a
   primitive each renderer draws itself, no app code measures it, so
   each runner app reads its own (Flutter's `RenderParagraph`s, the
   `.funi-text` elements) and gives them to the parity mode; matched by
   their characters, compared in the smallest probe holding them.*
6. **Dev experience**: inspector source locations for funi widgets (a
   creation location captured in debug), a `funi` DevTools extension showing
   the funi tree.

From the earlier experiment: its widget and theming proposals map directly
onto phases 1, 2 and 4; its server renderer without js could become a
third funi renderer later (forms, no js).

## 9. Checks done for phase 1 (so far)

- `dart analyze` clean, the whole workspace.
- funi_ui_flutter: an enabled ink well is a button node of its own (and a
  disabled one is not), on top of the phase 0 tests.
- funi_ui_jaspr: the decoration css (insets, radius, Flutter blur → css
  blur, gradient angle and stops, border, text layout), a layout tree with
  a click on an ink well.
- funi_sylvora: json parsing (relative urls resolved, unsafe ones
  dropped), sorting and filtering, French dates, article html → blocks,
  the bundled demo content.
- Both Sylvora apps: home → article → news → a tag filter → a placeholder
  tab → home (flutter_test on a 390×844 phone with the square test font,
  no overflow; jaspr_test).
- Builds: Flutter web (js, wasm) and Linux desktop (debug), jaspr client
  (270 KB of js, 87 KB gzip).
- Both deployed sites captured in headless Chrome at 390px (home, news,
  article): the same layout within a few pixels; no console error.

Rich text, ListTile, routing (2026-12-03):

- funi_ui: the new `TextStyle` fields, `TextDecoration`, `TextSpan`
  (`toPlainText`), `ChangeNotifier`, `SynchronousFuture`.
- funi_ui_flutter: a rich text (span styles, a link node, `tapOnText`, the
  same native recognizer kept, a new one for a new funi recognizer); list
  tiles 56/72/88 high on Linux (standard density), button and disabled
  semantics, taps.
- funi_ui_jaspr: the rich text css and spans, a link click; list tile
  sizes, paddings and colors (disabled 38%).
- funi_sylvora: article runs (bold, italic, links, white space collapsed
  across runs), the url of every route both ways, the parser (an unknown
  url is the home), the router delegate (the back button: article → news →
  home → out).
- Both Sylvora apps: a link of an article opens another one; the menu
  (tiles, a disabled tile, the "À propos" link). Urls: Flutter opened at
  `/actualites/n1` (`defaultRouteName`), reports `/menu` then
  `/actualites`, the back button goes home, a url pushed by the platform
  opens its article; jaspr opened at a location, an unknown one is the
  home.
- Builds: Flutter web (wasm), jaspr client (295 KB of js, 94 KB gzip; 283
  / 90 KB before the router).
- Local builds in headless Chrome at 390px: the menu and the article
  opened by its link are the same on both within a pixel; the url steps
  (opened at the hash url of an article, the menu tab, a menu tile, back,
  back, forward, an unknown hash typed in → the home without a hash, a
  reload at the hash url of another screen) pass on both, no console
  error; the same steps on both deployed sites.

Image.asset, ListView.builder (2026-12-03):

- funi_ui: asset keys, provider equality, `ListView.separated` (the item
  and separator order, the count).
- funi_ui_flutter: `Image.asset` is a native `AssetImage` of the same key;
  a builder of 1000 items builds 17 (600px shown + 250px), its items read
  the funi theme, item 500 is reached by scrolling and item 0 then
  disposed; an open list ends at the null item.
- funi_ui_jaspr: the `src` of an asset; the first batch (20 of 1000) on the
  VM, an open list ending at null; `pruneFuniJasprBuild` on a sample build.
  In Chrome (`dart test -p chrome`, which dev_build's `run_ci` runs now
  that `build_web_compilers` is a dev dependency): a 300px list of 50px items
  grows 20 → 40 → 60 as it scrolls, a list of 5px items fills its view by
  itself (120 items: 600px, more than 300 + 250).
- Both Sylvora apps: the logo is the asset (a Flutter `Image` of an
  `AssetImage`, a jaspr `img` of `packages/funi_sylvora/assets/logo.webp`),
  the news list a builder. The jaspr apps' tests are VM only
  (`@TestOn('vm')`): `run_ci` also runs them in Chrome, where jaspr_test's
  component tester does not work (every test failed there).
- Builds: the jaspr build keeps `packages/funi_sylvora/assets/logo.webp`
  and no Dart source (300 KB of js, 96 KB gzip); Flutter web serves it at
  `assets/packages/funi_sylvora/assets/logo.webp`. Headless Chrome, local
  builds: the logo loaded (200) in both (a local Flutter build showed no
  logo before: a cross-origin image), the news list as before.

Phase 2, input (2026-12-03):

- funi_ui_flutter: a stack at each alignment, positioned children and
  `Positioned.fill` in the places the css gives; taps, double taps and
  long presses on the whole box; the Material 3 defaults of the funi
  buttons equal Flutter's (colors, sizes, elevations, per state), styles
  and themes converted, tap targets 48px. `inputs_test.dart`: the layout
  of a funi field (`InputDecoratorLayout`) equals Flutter's own
  `TextField` (container, input, label rests and floated, icons) for ten
  decorations (underline, filled, outline, with icons, no label, dense,
  padded, none), the helper line; the resolved styles (label, floating
  label, hint, input, border, fill, cursor) equal Flutter's in Material
  3, dark and a festenao like theme; the controller and the native field
  in step, `onSubmitted`; `Form` validate, save and reset through a
  `GlobalKey`; checkbox and switch themes converted, 48x48 and 60x48,
  their Material 3 colors per state.
- funi_ui_jaspr (VM): the `<button>` of a resolved style and its state
  variables; a server rendered field, checkbox and switch. In Chrome
  (`stack_browser_test.dart`, `inputs_browser_test.dart`): the places of
  a stack at each alignment; gestures; the field geometry of the ten
  decorations equals `InputDecoratorLayout` (so Flutter's) to 0.1px; the
  helper and counter line; the controller and the input in step; a press
  on a suffix button keeps the focus in the input; a form error; the
  checkbox and switch sizes, taps, `aria-checked`.
- Playground (local builds in headless Chrome, 520px, side by side): the
  buttons, text fields, checkbox and switch, form, gesture and stack pages
  are the same; the same clicks and typing sent to both (CDP mouse and
  `insertText`, positions read in the html page): the form's errors, the
  form sent, a typed name echoed by its controller, a password shown by
  its eye, toggles changed, two taps counted. They found three html bugs,
  fixed: the clip `width: fit-content` (a stack of positioned children
  only collapsed, the colors list was narrow), a press on a field's icon
  button took the focus from the input, a focused field under the mouse
  had its hover border. Sylvora's clipped images unchanged (before and
  after shots).

Form controls (2026-12-04):

- funi_ui (`selection_test.dart`): the html tokens of the hints, the side
  of the control of a tile, the item and the hint of a dropdown, the
  layout of a field with a trailing control.
- funi_ui_flutter (`selection_test.dart`): the native widgets (autofill
  group, radio group, tiles, chips, dropdown field) and, measured on
  them, what the html renderer reproduces: a radio 48x48; the tiles 56
  high, their control 40 high (in a 300 tile: the checkbox at 236, the
  switch at 216, the radio at 16 and its title at 72); a chip 38 high in
  its 48 tap target, its label at 17 (at 37 after a check mark), 48 wide
  at least; funi's chip style and radio colors equal Flutter's; the
  layout of the dropdown field (`InputDecoratorLayout` with a 24 trailing
  control) equals that of Flutter's `DropdownButtonFormField` for eight
  decorations, with and without a value (container, value row, arrow,
  label); an item picked in Flutter's menu, validate, save and reset
  through a `Form`.
- funi_ui_jaspr: without a browser, the form, the roles, the selected
  `<option>`. In Chrome (`selection_browser_test.dart`): the same numbers
  to 0.1px; the `autocomplete` tokens and names; the arrow keys of a
  radio group; Space on a tile; the colors of the chips; an item picked
  in the `<select>` (a disabled one refused), validate and reset.
- Playground, the registration form (`#/widgets/registration`). On
  Flutter a widget test fills it: its errors, both dropdown menus, the
  meals of the chosen days, the free answer of a radio, the number
  presets, the health consent asked only with health data, the recap,
  reset. Both local web builds driven with the same clicks and typing in
  headless Chrome (520px, side by side; the html `<select>` set by
  script, Flutter's menu clicked): empty, with its errors, sent, in
  light and dark: the same layout. Found and fixed on the way: Flutter's
  dropdown menu needs a `Navigator` (the menu threw in a router app); a
  chip narrower than 48 keeps a 48 wide tap target in Flutter (the html
  ones were closer to each other).

Pickers (2026-12-04):

- funi_ui_flutter (`pickers_test.dart`): funi's `showDatePicker` and
  `showTimePicker` open Flutter's dialogs and give the pick (null on
  Cancel); funi's `MaterialLocalizations` equals Flutter's in en_US and
  fr, `DefaultMaterialLocalizations` and `DateUtils` equal Flutter's; the
  funi-drawn `DatePickerDialogBody` (360x568) and `TimePickerDialogBody`
  (328x264, 296x264 in 24 hours) laid out as Flutter's own
  `DatePickerDialog` and `TimePickerDialog` (input mode), to the half
  pixel: every text, the buttons, the fields, in en_US and fr; the years
  of a birthday (1900 to today, no day yet) where Flutter's scroll starts.
- funi_ui_jaspr: on the VM (`pickers_test.dart`), an open `<dialog>`, the
  pick, the strings of the language. In Chrome
  (`pickers_browser_test.dart`): the modal dialog in the middle of the
  page, its surface, backdrop and focus; the same geometry (headline at
  24,64, the days in rows of 48 from 220 under the first day of the week
  of the locale, the disc of 40 of the day selected, the ring of today,
  the pills of the years in cells of 104x52 from 16,180, the three lines,
  the time fields of 96 or 112 by 72, AM and PM in their outlined box);
  days that cannot be picked; the months bounded; Escape, a click
  outside (or not, `barrierDismissible: false`), Cancel: null; the focus
  back on the button; digits only in the time, an error for an invalid
  one, Enter for OK; two pickers at once; the formats of the browser for
  en_US, fr, es, de, it, pt, nl, fr_CA (`15 h 05`) and sv.
- Playground: the registration form picks a date of birth (typed, or
  from the calendar button: its years first), an arrival day (the days of
  the event, only those chosen) and time. On Flutter a widget test picks
  them in English, another in French (the arrival day following the
  chosen days); on the VM the html app opens each dialog. Both local web
  builds in headless Chrome, the same clicks: the three dialogs side by
  side, light and dark, the same but the buttons html does not draw.
  Found and fixed on the way: an html `Container` without a child stayed
  0 wide in a centered column (Flutter's fills it: the lines of the years
  were missing); the html dialog focused its first control (a focus
  overlay on the month button, which Flutter does not draw); the buttons
  of the form overflowed in French with the test font (a `Wrap` now).

## 10. Checks done for phase 0

- `dart analyze` clean (strict casts, inference, raw types).
- funi_ui: Color, TextStyle merge, ThemeData value equality, canUpdate.
- funi_ui_flutter: theme parity with Flutter (3 seeds × 2 brightness),
  state kept/replaced, `Theme.of` rebuilds and the native theme follows,
  hot reload keeps the state (`reassembleApplication`: reassemble, then
  update, no new state), inspector names.
- funi_ui_jaspr: the same lifecycle and theme tests on the VM (jaspr_test),
  css helpers.
- Both counter apps: tap → 1 (flutter_test, jaspr_test).
- Builds: Flutter web (wasm) and Linux desktop (debug); jaspr client build.
- Deployed sites checked in headless Chrome (swiftshader): title, two clicks
  on the fab → 2, no console error, screenshots compared.

## 11. Localization

Done 2026-12-03: Sylvora in French and English. The Tekartik apps use
gen-l10n (ARB files, `flutter gen-l10n`, `XxxLocalizations.of(context)`),
and funi keeps exactly that.

- **funi_ui**: `Locale` (`fromSubtags`, `toLanguageTag`), `Localizations`
  (`of`, `localeOf`, `maybeLocaleOf`; it builds once its delegates are
  loaded, at once for synchronous ones as gen-l10n's are),
  `LocalizationsDelegate`, `LocaleResolutionCallback`,
  `basicLocaleListResolution` (Flutter's rules), `FlutterError`; the
  `MaterialApp` fields; the three `Global…Localizations.delegate` that
  gen-l10n lists, as stand-ins.
- **The generated code**: the files of each language use `package:intl`
  only (pure Dart). The base file imports `flutter/foundation`,
  `flutter/widgets` and `flutter_localizations` for names funi has:
  `funiGenL10nSource` (`package:funi_ui/gen_l10n.dart`) swaps the three
  imports for `package:funi_ui/funi_ui_material.dart`, and the rest
  compiles as is.
  Sylvora's `tool/gen_l10n.dart` runs gen-l10n, then the swap.
- **gen-l10n in a pure Dart package**: gen-l10n runs only in a project
  whose pubspec has `flutter: generate: true`, but `flutter pub get`
  generates the files again, with Flutter's imports, in any package with
  that flag and an `l10n.yaml` (it undid the swap once). So the package
  has neither: the tool writes a throwaway project in
  `.dart_tool/funi_gen_l10n` (the flag, an `l10n.yaml` with absolute
  `arb-dir` and `output-dir`) and runs gen-l10n there. Its options on the
  command line instead lost `--preferred-supported-locales` (alphabetical
  order, English first).
- **Flutter renderer**: everything goes to `MaterialApp` (the device
  locale and its changes, the resolution, the callback); the funi screens
  get a funi `Localizations` with the locale Flutter resolved. The
  Material strings: material_ui's delegates when the app lists funi's
  Global ones or supports another language than English (Flutter reports
  a locale without Material strings).
- **jaspr renderer**: `navigator.languages` resolved against
  `supportedLocales` (none on the VM: the first supported one), `<html
  lang>` set, the funi `Localizations` above the screens. No Material
  strings of its own: no funi widget needs one yet.
- **The language chosen**: an app setting, not the url (the routes are
  the same in every language). Sylvora: a choice in the menu
  (Automatique, Français, English), `SylvoraApp.language` at start,
  `SylvoraLanguageStore`: the jaspr app keeps it in the local storage
  (`sylvora.language`), the Flutter app in memory (a prefs store later).
- **Content**: the news and dates stay in French (server content); the
  dates are written in the language of the app (`longDate`,
  `shortWeekday`, `shortMonth`, `timeOfDay`: small tables, no `DateFormat`
  and no date symbols).
- **Size**: the jaspr build from 300 to 317 KB of js (96 to 102 KB gzip):
  `intl` and the messages of two languages.
- **Checked**: unit tests (locales, resolution, the swap), both renderers
  (the device or browser locale, a later load, the Material strings in
  French, `<html lang>` in Chrome), Sylvora in both languages on both, and
  headless Chrome on the builds (English first in an en-US browser, French
  chosen from the menu, kept after a reload on jaspr).
- **Not yet**: the browser's `languagechange` event (a new browser
  language needs a reload), right to left languages (funi has no
  `Directionality`), prerendered pages per language for an app (phase 5:
  a path per language, `/` and `/fr/`, as the landing site does, §13).

## 12. Themes like festenao_theme (steps 1 to 4 done)

The goal: a funi app can have a theme solution like festenao_theme and
its style: palettes and presets, tokens read from the context, light and
dark, a theme switcher kept as a setting, the same look on both
renderers. festenao_theme (a Flutter package: `tekaly/festenao`,
`packages_flutter/festenao_theme`) uses, from Flutter:

- a `ThemeExtension` (`FestenaoTokens`, read as `context.festenao`) next
  to the `ColorScheme` its `FestenaoPalette` builds;
- `MaterialApp` `theme`, `darkTheme`, `themeMode` and the platform
  brightness (`MediaQuery.platformBrightnessOf`);
- a controller (`ChangeNotifier`) with `ListenableBuilder` and an
  `InheritedNotifier` scope, a store (read and write one string);
- about 25 component themes of `ThemeData` (card, app bar, the buttons,
  chips, segmented button, navigation bar and rail, input decoration, list
  tile, divider, dialog, snack bar, switch, checkbox, tooltip, popup menu,
  bottom sheet, drawer, tab bar, FAB);
- its fonts (Poppins, JetBrains Mono) by family;
- the switcher widgets (`PopupMenuButton` and `CheckedPopupMenuItem`,
  `SegmentedButton`, `ChoiceChip`), its kit (`Fk` rows, cards, pills, made
  of plain widgets) and `LayoutBuilder` (bottom bar, rail or side panel by
  width; in funi since 2026-12-06, the width only in html, §7).

Steps, each tested on both renderers:

1. Done. `ThemeExtension<T>` (`copyWith`, `lerp`), `ThemeData.extensions`,
   `Theme.of(context).extension<T>()`: funi side only, the native widgets
   read the `ColorScheme`. A funi app has its own tokens from then on:
   Sylvora's `SylvoraColors` constants become a `SylvoraPalette`
   extension.
2. Done. `MaterialApp` `darkTheme` and `themeMode`, `ThemeMode`,
   `MediaQuery.platformBrightnessOf` (Flutter: native; jaspr:
   `prefers-color-scheme` and its change event), `ListenableBuilder`
   (`InheritedNotifier` left for later: a `ListenableBuilder` above the
   app does the job).
3. Done (but the ink well's). Component themes, a few at a time, each a
   funi value both renderers map (Flutter: the native theme; jaspr: the
   css of the primitive): those of the primitives funi has first (card,
   list tile, divider, app bar, FAB, ink well), the buttons with phase 2.
4. Done. Fonts: a family by name already passes; the web fonts declared
   once (jaspr: `@font-face` from the package assets, Flutter: a
   `FontLoader` of the assets, not the pubspec fonts).
5. The switcher widgets, with phases 2 and 3 (buttons, popup menu,
   segmented button, chips).
6. A theme package: festenao_theme's design (palette, tokens, presets,
   theme builder, controller, store) on funi, with its contrast tests.
   Not in this repository: steps 1 to 4 are what such a package is built
   on (the end of this section).

funi does not copy Flutter's `ThemeData` whole: each part comes with the
widget that reads it.

What steps 1 and 2 gave:

- `ThemeData.extensions`, keyed by type, `Theme.of(context).extension<T>()`;
  `ThemeData.light()`, `.dark()`; `Color.lerp` for the `lerp` of the
  extensions;
- `MaterialApp(theme, darkTheme, themeMode)`, `themeFor(brightness)` (the
  dark theme when the mode is dark, or system on a dark platform);
- `MediaQuery` (only `platformBrightness` so far), `ValueNotifier`,
  `ValueListenable`, `ListenableBuilder`;
- Sylvora: `SylvoraPalette` (light and dark), its text styles and shadows
  read from the context, Automatique / Clair / Sombre in the menu (kept in
  the browser on jaspr);
- the playground (`example/funi_playground`): five presets (a seed color
  and a corner radius each, `PlaygroundTokens`), light / dark / system,
  English / French, a settings controller (`ValueNotifier`) kept in a
  store, `MaterialApp.router` with a url per page; a page per widget, the
  color roles, the type scale.

What steps 3 and 4 gave (2026-12-03):

- **The split**: `funi_ui.dart` is the widgets layer, `funi_ui_material.dart`
  the Material one (`MaterialApp`, `Scaffold`, `AppBar`, `Card`,
  `ListTile`, `Divider`, `FloatingActionButton`, `Material`, `InkWell`, the
  theme, the component themes, `Icons`, `GlobalMaterialLocalizations`)
  re-exporting the first, as Flutter's `widgets.dart` and `material.dart`.
  The primitives stay one sealed family in `primitives.dart`: the two
  libraries show or hide them.
- **Painting**: `Color.withValues`, `computeLuminance` (WCAG),
  `Color.alphaBlend` (Flutter's rounding), `FontAsset`, `IconThemeData`.
- **ColorScheme**: the 11 roles funi lacked (tertiary and error
  containers, surface dim and bright, the surface containers, scrim,
  surface tint; a scheme without them falls back on the closest role),
  `DynamicSchemeVariant` for `fromSeed`.
- **TextTheme** `copyWith`, `apply(fontFamily, bodyColor, displayColor)`;
  **ThemeData** `fontFamily`, `scaffoldBackgroundColor`, `canvasColor`,
  `iconTheme`, `appBarTheme`, `cardTheme`, `listTileTheme`, `dividerTheme`,
  `floatingActionButtonTheme` (`AppBarThemeData`... as Flutter's names).
- **Flutter**: each one in the native `ThemeData` (and read back by
  `funiThemeData`); the family of the text theme as `ThemeData.fontFamily`;
  an icon theme without color takes the one of the brightness (a native
  `IconThemeData()` would paint the icons black87 in dark); the fonts of
  `MaterialApp.fonts` loaded by a `FontLoader` per family, at the first
  build, without waiting (`funiUiFlutter.loadFonts` to wait).
- **jaspr**: the widget's value, then the theme's, then Material 3's, in
  the css of each primitive; the icon theme as css variables
  (`--funi-icon-color`, `--funi-icon-size`) on the app, reset by the app
  bar and the floating button (as their `IconTheme`); a `@font-face` per
  font file (`font-display: swap`, the browser downloads the weights a page
  uses), per web file of a font when it has some (`FontAsset.web`: woff2
  subsets with their `unicode-range`, written last to first, since a
  browser tries the last rule first for a character in several ranges
  and Google's latin and latin-ext ranges overlap); each `font-family`
  followed by fallbacks.

A theme package can be built on these, for both renderers at once: its
palettes as `ColorScheme`s, its tokens as a `ThemeExtension` read from
the context, its presets (a light and a dark `ThemeData` each, for
`theme` and `darkTheme`), a theme builder setting the component themes
funi has, and its fonts as the `FontAsset`s of `MaterialApp.fonts`: the
TTF files for Flutter and, for html, woff2 subsets cut from them
(`FontAsset.web`: latin, latin-ext, the rest of the font, each with its
`unicode-range`), so a page downloads the weights and the subsets it
uses (measured: about 8.5 KB a Poppins weight for English or French,
where the TTF is 155 KB). The app declares the font folders as assets
(§5.3): the TTF ones in the Flutter app's `flutter: assets:`, the woff2
ones in the jaspr app's `funi: assets:`. festenao_theme's palette and
preset files were tried this way: they compile against funi. What such a
package still waits for: the switcher widgets (step 5), which need
funi's menus and segmented buttons.

## 13. Pages for search engines: the landing page (2026-12-03)

`example/funi_site` (en/fr) is a funi app rendered as html pages on the
VM, then hydrated by the same app compiled to js; `funi_site_flutter_app`
paints it with Flutter.

- **Server render**: `renderFuniPage` (`funi_ui_jaspr/server.dart`) wraps
  `funiUiJaspr.component(app)` in a jaspr `Document` (`base`, the head
  extras, the deferred scripts) and `renderComponent`s it. jaspr looks
  for the folder of its project first (the `web` folder of its
  templates, which a funi page does not read): that of a compiled
  executable, else a `pubspec.yaml` from the script or the current
  folder up; a script, a kernel file or an aot snapshot run where there
  is none is compiled with `-Djaspr.dev.web=<a folder>`, or
  `renderFuniPage` throws a `StateError` saying so (checked 2026-12-05,
  jaspr 0.24.0-beta.2). The site's tool
  writes `index.html`, `fr/index.html`, `404.html` (no script),
  `sitemap.xml` (with the `xhtml:link` alternates) and `robots.txt` over
  the client build. The pages carry an absolute `<base href>`: the links
  (`fr/`, `./`) and the assets resolve under the site's path (a static
  host: `dir/` is `dir/index.html`).
- **Hydration**: jaspr 0.24 retakes the server nodes by tag and rewrites
  their attributes and styles: a first client build that differs is
  patched, not duplicated. The head nodes of the app are keyed (id, title,
  base, `meta[name]`); the others, in the attach window, are replaced.
  Checked in headless Chrome: the same counts of headings, links,
  canonical, alternates and JSON-LD before and after the script, no
  console error, the counter counting.
- **Its cost on a phone** (2026-12-06, https://funi.wannahub.net/,
  jaspr 0.24.0-beta.2, Lighthouse 12.8 mobile as PageSpeed runs it):
  performance 97 to 98, the largest paint at 2.4 s, 120 ms of
  blocking time; with the client script blocked, 100 (1.5 s, 0 ms).
  The largest paint is a text of the server page that the client
  keeps: what costs is the hydration itself, the whole app built and
  every node walked on a CPU slowed four times. The body is hydrated,
  not rebuilt: of the 339 elements and 83 texts the parser made, the
  client keeps every element and 81 texts (the nodes marked at
  `readystatechange` `interactive`, before the deferred script runs,
  counted once the app runs). It removes the 507 blank texts of the
  body (the indentation of the server html) and creates 20 of the 31
  head elements again (the title, the description, Open Graph,
  canonical, alternates). A count of the DOM mutations alone (893
  nodes removed, 1371 added) mixes the insertions of the parser and
  those blank texts: it reads as a rebuild, it is not one.
  Ways to lower it, none done (98 is fine for now): a client for the
  interactive parts only (jaspr islands, `@client`: the counter of
  this page); the client started once the page has loaded (idle
  time); the server html without indentation; the head nodes keyed
  by `meta[property]` and `link[rel][hreflang]` too.
- **No layout shift**: the server does not know the width (`MediaQuery`
  says 800 x 600 on the VM), so a layout of `MediaQuery.sizeOf` moves at
  hydration on a phone. `ResponsiveGrid` is laid out by css alone
  (auto-fill columns, rows as tall as their tallest); Flutter computes the
  same count (`responsiveGridColumns`: `floor((W + gap) / (M + gap))`, at
  least one). The same five items checked on both sides (Chrome agrees
  within a css layout unit, 1/64 px). `ResponsiveRow` puts children of
  different widths side by side (a narrow column beside a wide one) by
  css flex-wrap: each child at least its `minWidth`, the width left in a
  run shared by `flex`, a child that no longer fits on the next run;
  Flutter computes the same runs and widths (`responsiveRowRuns`), checked
  against Chrome at three widths (one run, two, one child a run).
- **Text height**: a `TextStyle.height` is css `line-height`, its extra
  space split above and below the line; Flutter puts it by the font's
  ascent and descent unless `TextLeadingDistribution.even`, which
  funi_ui_flutter now sets for every app (`DefaultTextHeightBehavior`):
  the headings line up the same on both. Flutter (SkParagraph) rounds the
  height of each line to the nearest pixel (11px at 1.45: 16, not 15.95;
  10 lines of 20.02: 200): a text and its spans take the height as the
  `--funi-line-height` variable, the `.funi-text` rule computes
  `round(height × font size, 1px)` from their own font size (css
  `round()`; the factor unrounded where a browser lacks it). Found by the
  parity harness (2026-12-15): 18 rows of icon labels 1.1px apart. A
  text field's line (its input, the DropdownMenu's) is rounded in Dart,
  its px line height: 14px at 1.43 is 20 high, three lines 60, as
  Flutter's `EditableText`. The row of a `DropdownButtonFormField` is
  not: Flutter's `_denseButtonHeight` does not round it either.
- **Letter spacing**: css and Flutter add it after each glyph, the last
  one included (the same width), but Flutter paints each line half the
  letter spacing of its first glyph to the right (a span with a spacing of
  its own adds nothing): the glyphs of a text are in a `funi-glyphs` span
  moved by half of `--funi-ls`, the variable of its letter spacing.
  Checked with Flutter's glyph boxes ('Ab' at 10px, 4 of spacing: 28 wide,
  the A from 2 to 16; parity harness, 2026-12-15: the text page 1.5px).
- **ListTile title and subtitle**: Flutter's `_RenderListTile` puts a
  title and a subtitle by their baselines (title on 32, subtitle on 52;
  dense 28 and 48; three lines 28 and 48, dense 22 and 42), half of an
  overlap moving each apart, both at the top (below the padding) when
  that does not fit; the html computes the same top and gap in Dart
  (even leading: the baseline half the line plus half the font's ascent
  less its descent, taken as 0.35 of the size, Poppins'; Roboto's is
  0.34, 0.1px off at 14px; 0.6px off in the default font of a Linux
  Chrome without Roboto) and puts them as two spacers that give way in
  a taller tile. Checked by the
  same four tiles on both sides (list_tile_test, list_tile_browser_test;
  the parity harness had the dense ones 1.7px higher, 2026-12-15).
- **Web only widgets**: `Link`, `DocumentHead` and the headings have a
  Flutter mock that does what makes sense there (url_launcher's link, the
  window title, a semantics heading); `DocumentHead` lives in
  `funi_ui_web.dart` so an app shows that it targets the web.
- **Fonts in Flutter tests**: `Future.wait` miscounts a
  `SynchronousFuture` (its `then` calls back before `wait` counts it), and
  flutter_test's asset bundle answers with one: two font files loaded
  together came back as an empty list, `FontLoader` got no file and the
  text kept the square test font, silently (a test checking only the
  family name saw nothing). Each asset load is now an `async` function's
  future (`_loadAsset`). The site's tests load its fonts
  (`tester.runAsync(() => funiUiFlutter.loadFonts(siteFonts))`) and check
  a width the test font cannot give. The tests of an app with fonts load
  them before pumping it, once in a `setUpAll` (the demos:
  `await funiUiFlutter.loadFonts(shopFonts)` after
  `TestWidgetsFlutterBinding.ensureInitialized()`): a file the app loads
  by itself arrives during a test, the texts ask for a frame to lay out
  again and the test ends with it pending ("An animation is still
  running even after the widget tree was disposed").
- **Theme and fonts**: the site has its own theme
  (`example/funi_site/lib/src/site_theme.dart`), the neutral look of
  festenao_theme built on the mechanisms of §12: `SiteTokens` (a
  `ThemeExtension`: paper, card, lines, ink, one accent), `siteThemeData`
  (the color scheme, the type scale and the component themes from the
  tokens), Poppins and JetBrains Mono (`siteFonts`: the `FontAsset`s of
  `example/funi_demo_fonts`, shared with the demos, with their woff2
  subsets, its `tool/web_fonts.dart`). The pages preload the
  latin subsets of the three weights of the first screen; nothing comes
  from a font host.
- **Share images**: `SiteShareApp`, painted by Flutter with the same
  fonts (`tool/share_images_test.dart`, 1200 x 630 per language),
  into the html site's `web/og/`.
- **Icon** (of the demos too): the two dots of the wordmark on the paper,
  `web/favicon.svg` in html; `SiteIconApp` paints the same drawing for
  the PNG files (`tool/site_icons_test.dart`): the favicon and the
  manifest icons of every Flutter app (`example/funi_web_icons`, copied
  over the template's by `ensureFuniFlutterWeb(iconsPath:)`), the
  `apple-touch-icon.png` of every html app (2026-12-06).

Gaps:

- The landing page is light only.
- The demos have no `robots.txt`, to stay simple; the landing page
  has its own. A host whose fallback serves the app page for every
  missing path (the usual `** → /index.html` rewrite, Firebase
  Hosting's included) answers `/robots.txt` with that page, which
  PageSpeed reports as "robots.txt is not valid" (2026-12-06).
- Fonts: the landing page loads none. A site with its own fonts serves
  woff2 subsets of them (`FontAsset.web`, §12; from the TTF files Flutter
  loads: the same glyphs and kerning). Measured 2026-12-03 on this page
  with a text font in three weights and a monospace one: 41 KB of fonts
  downloaded (four latin subsets, three preloaded), against about 620 KB
  of TTF before. Cutting them needs fonttools' `pyftsubset` (Python): no
  Dart woff2 encoder (Brotli) or subsetter exists.
- The app is a fixed full-window box with an inner scroll (`.funi-scroll`):
  crawlers read it, but the browser's own scroll (its restoration, the
  address bar hiding on phones) is not used.
- `robots.txt` counts only at a domain root: under the path of the dev
  site (`exp/funi_site/`) it is written but ignored. Dev builds are
  `noindex`. The prod build (`siteConfigProd`, `tool/build_site.dart
  --prod`) is indexed at https://funi.wannahub.net/: its files are stored
  under `/funi/` (`siteProdBasePath`) and its host serves them at the
  root of that address, rewriting the pages' `<base href="/funi/">` to
  `/` (the exact text: the site build writes it without jaspr's closing
  slash, `siteBaseTagFixed`). Checked live: both pages, `robots.txt`
  (allow, the sitemap), `sitemap.xml`, the share images, a 404
  (`noindex`); hydrated in headless Chrome (the counter counts), no
  error. The Flutter page stays at the dev address. The demos are on
  prod since 2026-12-06, linked by the site:
  `https://funi-<demo>.wannahub.net/` (html) and
  `https://funi-<demo>-flutter.wannahub.net/` (counter, sylvora,
  shop, playground; Sylvora's images stay on the dev host).
- On Flutter, an item of a `ResponsiveGrid` that moves to another row (a
  window resized across a breakpoint) loses its state, as any widget moved
  to another parent; an item cannot hold a `LayoutBuilder` (the
  `IntrinsicHeight`).
- Flutter's `RenderParagraph` lays its text out again when a font loads
  (`systemFontsDidChange`) but keeps measuring its intrinsic size in the
  font it had before, as long as its text stays the same. On the web the
  fonts load after the first frame: the rows of a `ResponsiveGrid` (an
  `IntrinsicHeight`) were measured in the fallback font, the tallest card
  a line short, its last line on its bottom padding (2026-12-03). Each
  funi `Text` is now made again when the fonts change (`_FontsFresh`, a
  `KeyedSubtree` keyed by a count of `PaintingBinding.systemFonts`
  changes): a new paragraph measures in the fonts loaded. The site test
  "the cards fit their content, fonts loaded after the first frame" loads
  them after the first frame, as the web does.

## 14. A consumer: tutorials replayed from a document (proposed, 2026-12-10)

Started (§14.1: the effects, the first two implicit animations, where a
widget is). What a
tutorial engine written on funi needs from funi_ui and its renderers, so
that the need is written where it will be built.

**The need.** A tutorial is a short animation of a UI: a pointer moves and
clicks, a text is typed, a menu opens, a dialog fades in, a toast slides up,
a caption says what the step is. Its scene is written with funi widgets, as
a function of a small state; a script changes the state step by step. The
scene is then **recorded**: built at each state of the script, down to its
primitives, and written as JSON with the script. A player, a funi widget,
replays that document on both renderers: in a Flutter app, and as an html
page an `<iframe>` embeds in any site. A document holds no code.

**What exists.** `Stack`, `Positioned`, `Align`, `Container` and
`BoxDecoration`, `ClipRRect`, `Row`, `Column`, `Text` and `Text.rich`,
`Icon` (45 icons), `Image` (network, asset, memory), `LayoutBuilder` (the
width, enough to scale a fixed canvas), `Semantics` (a label), keys,
`GlobalKey`, `State.reassemble` (a recording made again at each hot
reload), the color scheme and the type scale in pure Dart. A widget is
plain configuration and the primitives are sealed (§4.1, §4.4): a tree can
be walked and written without a renderer.

**What is missing**, in the order it is needed:

| Need | Proposed (Flutter's names) | Flutter | html |
|---|---|---|---|
| Effects | `Opacity`, `Transform.translate`, `Transform.scale` (`alignment`), `IgnorePointer` | the same widgets | `opacity`, `transform`, `pointer-events: none` |
| A text style for a subtree | `DefaultTextStyle` | the same widget | inherited css on a box |
| Motion between two builds | `AnimatedOpacity`, `AnimatedScale`, `AnimatedSlide`, `AnimatedPositioned` (later `AnimatedContainer`, `AnimatedSwitcher`), `Curve`, `Curves` (`linear`, `ease`, `easeIn`, `easeOut`, `easeInOut`), `Cubic` | the same widgets | a css `transition` on the property, with the duration and the `cubic-bezier` of the curve (Flutter's four ease curves are the four css keywords, the same cubics) |
| Where a widget is | the box of a keyed widget in the coordinates of an ancestor, once laid out, and a callback after the frame | `RenderBox.localToGlobal`, a post frame callback | `getBoundingClientRect`, after the build |
| More icons | 13 Material icons for the first scene (a file manager and its share dialog) | const `IconData` | their svg paths |
| A drawn shape | a vector shape: svg path data, a fill, a stroke (a mouse pointer, an icon outside the set): `VectorShape`, built (§14.3) | a `CustomPaint` of the parsed path | an inline `<svg>` |

**Built outside funi at first.** Two more pieces are pure Dart and need no
renderer. The engine writes them itself, from outside, the way a renderer
is written (`package:funi_ui/funi_ui_renderer.dart`, the public
primitives); they can come into funi_ui later, when they have settled:

- a tree without a renderer: a host that builds a widget down to its
  primitives (`build` of the stateless widgets, inherited widgets found,
  localization delegates loaded);
- widgets as data: the JSON of each primitive and of its values (`Color`,
  `EdgeInsets`, `BoxDecoration`, `TextStyle`, `Alignment`...), an encoder
  that is a `switch` without default over the primitives, decoders
  registered per set of primitives.

Notes:

- **These are funi's first animations.** §7 leaves them open ("css
  transitions vs Flutter controllers"). The implicit ones are the css
  transition half: the app gives two builds, a duration and a curve, and
  each renderer runs the motion its own way, without a ticker in funi. An
  explicit `AnimationController` is not needed here.
- **A transition needs both ends.** A widget that appears has nothing to
  start from, in Flutter (an `AnimatedOpacity` does not animate its first
  build) as in css. A scene keeps what it fades in the tree, at opacity 0:
  the same rule on both sides. To test: a change made while a transition is
  running, on both renderers.
- **The host without a renderer** is a third way to run a tree, next to the
  two native hosts of §4.1. It only expands: nothing is kept between two
  builds and nothing is rebuilt. A stateful widget gets a state for that
  one build (mounted, built, unmounted with the host); a `setState` is
  noted, not followed. It also gives unit tests of funi widgets without
  Flutter nor a browser.
- **Decoders per set**, not one `switch`: a decoder that can build a
  `TextField` keeps the code of the text field in every player, used or
  not. The encoder runs on the developer's machine only and can know every
  primitive.
- **The JSON of a primitive becomes a contract** when a document is
  published: a field renamed in funi keeps its old name in the JSON, or the
  decoder reads both.
- **Callbacks** are written as present or absent: a button with a handler
  looks enabled; the decoder gives it a handler that does nothing.
- **An inline frame** (to embed the player page in a Flutter web app) is
  not asked: a Flutter app takes the player as a widget (§5.4). It would be
  one more case for the escape hatch of §7.

The engine itself (the script, the recorder, the document, the player, the
page for the iframe) is a package on top of funi_ui, not part of it.

### 14.1 Built: effects, the first implicit animations, where a widget is (2026-12-10)

`Opacity`, `Transform.translate`, `Transform.scale`, `IgnorePointer`,
`AnimatedOpacity`, `AnimatedPositioned`, `Curve`, `Cubic`, `Curves`,
`findRenderObject` with `RenderBox`, `WidgetsBinding.addPostFrameCallback`,
then `AnimatedScale`, `AnimatedSlide` and `DefaultTextStyle.merge` (§5).
Not yet: the icons. The drawn shape came next (§14.3).

`DefaultTextStyle` has its merging form only: html inherits a text style
field by field, which is what `DefaultTextStyle.merge` does in Flutter; the
plain constructor replaces the whole style there (the fields not given go
back to the engine's defaults), which css has no simple way to say.
`AnimatedScale` and `AnimatedSlide` run the scenarios of the table below as
`AnimatedOpacity` does (a first build in place, the value of the curve
halfway, a change from where it is).

**The question was whether a css transition and a Flutter implicit
animation agree.** They do, on what a recorded scene does. The same
scenarios run in both test suites (`funi_ui_flutter/test/effects_test.dart`
with the test clock, `funi_ui_jaspr/test/effects_browser_test.dart` in
Chrome, each transition paused and its time set through the Web Animations
api, so no result depends on the speed of the machine):

| Scenario | Flutter | css |
|---|---|---|
| A first build | in place at once, nothing runs | the same: no transition on the first style of an element |
| Halfway through a linear change | 0.5 of the way, opacity and left | the same |
| At 25, 50 and 75% of `ease`, `easeIn`, `easeOut`, `easeInOut` | the value of the cubic | the same within 0.005 (opacity) and 1px of 200 |
| A change to a third value during a change | starts from the value shown, the whole duration again | the same |
| Two changes before a frame | one move to the last value | the same: one build, one transition |
| A distance from or to null | jumps | jumps (`auto` does not interpolate) |
| **Back to the value it was leaving** | starts from the value shown, the **whole** duration | starts from the value shown, the **time already spent** (css shortens a reversed transition) |

The last line is the one difference found: a menu closed while it is still
opening closes faster in html. funi's own `Cubic.transform` is Flutter's
algorithm (equal to 1e-9 on the five curves), for code that needs the value
of a curve.

**The pointer and the boxes that paint nothing.** A Flutter `Positioned`,
`Padding` or `Opacity` is never hit; an html element is, over its whole
box. An `IgnorePointer` therefore also frees the box its stack puts around
it (a `Positioned`, an aligned child); a box between the two stays in the
way: the `IgnorePointer` goes right under the `Positioned`.

**One more frame in Flutter.** A Flutter controller has its last value at
the end of the duration and stops on the frame after: a test asking
`hasRunningAnimations` pumps once more.

**Where a widget is, with Flutter's names.** `context.findRenderObject()`
gives a `RenderBox` (`size`, `localToGlobal(point, ancestor:)`), and
`WidgetsBinding.instance.addPostFrameCallback` runs code once what was
built is laid out: the code that measures is valid Flutter. One scene is
asked the same questions in both suites
(`funi_ui_flutter/test/rendering_test.dart`,
`funi_ui_jaspr/test/rendering_browser_test.dart` in Chrome): a box in a
stack, a box painted twice its size, the whole scene at its size and
scaled by a half.

| Asked | Flutter | html |
|---|---|---|
| `size` | the size the layout gave | the rectangle on the screen divided by the scale above it |
| `localToGlobal(point)` | on the screen, the transforms applied | the corner of the rectangle plus the point, scaled |
| `localToGlobal(point, ancestor:)` | in the box of the ancestor, in its own pixels | the difference of the two rectangles divided by the scale of the ancestor |
| The callback | at the end of the frame being built, or of the next one; it asks for no frame | the same, on jaspr's post frame callbacks |
| No box (null) | out of the tree, not laid out | the same, and always on a server |

- **The box in html is the first element the widget built.** A fragment
  has none (a button is in one): its first element is taken. A widget of
  several elements side by side answers for the first; a bare text has no
  box.
- **The scale above an element** is its size on the screen over its layout
  size (`offsetWidth`, `offsetHeight`): right for the two transforms funi
  has, a translation and a scale. `offsetWidth` is a whole number: a box
  whose size is not whole is measured within a pixel when it is scaled. A
  rotation, if funi gets one, needs the matrix of the transforms instead.
- **Read when asked.** A box holds its element, not values: asked again
  after a frame it answers for the page as it is. Code keeps the context
  (or a `GlobalKey`), not the box.
- **For the renderers**: `PlatformBuildContext.renderObject` and
  `funiWidgetsBinding` (`funi_ui_renderer.dart`), set by `runApp` and by
  the build of a funi widget embedded in a native app. Without a renderer
  (a test of widgets on the VM) there is no box and no callback comes.

### 14.2 What the player still needs (2026-12-10)

Found while a player was written on what §14.1 gave. All built since:

| Need | Flutter's names | html | Built |
|---|---|---|---|
| A drawn shape | funi's own `VectorShape` | an inline `<svg>` | §14.3 |
| Less motion, asked by the system | `MediaQuery.disableAnimationsOf(context)` | the `prefers-reduced-motion` media query | §14.4 |
| Keys on a group of controls (arrows) | `CallbackShortcuts` | a `keydown` listener on the box | §14.4 |
| A subtree hidden from a screen reader | `ExcludeSemantics` | `aria-hidden="true"` | §14.4 |
| A text said when it changes | `Semantics(liveRegion: true)` | `aria-live="polite"` | §14.4 |

Found with §14.4 and built since (§14.5): a picture made of widgets kept
its buttons in the order of Tab. `IgnorePointer` and `ExcludeSemantics`
take the pointer and the screen reader away, not the keyboard. Flutter's
name for it is `ExcludeFocus`; html has `inert`, which takes the three
away at once.

One thing a recorder needs from the host without a renderer, learnt on the
way: it must be able to build **one composed widget at a time**, not only
down to the next primitive. A recorder that writes some widgets itself (a
marker around a target) has to see each widget a composed one builds, and
a marker returned at the top of a `build` is otherwise skipped.

### 14.3 Built: a drawn shape (2026-12-10)

`VectorShape` (`vector_shape.dart`), funi's own and not a Flutter name: the
data of one svg path (the `d` of a `<path>`) in a space of its own
(`viewBox`, from 0, 0), a fill (`color`), an outline (`strokeColor`, and
`strokeWidth` in the units of the space), a `semanticLabel`. Its box: a
`width` or a `height` alone and the other follows the proportions of the
space; both and the shape is scaled to fit and centered; none and it is the
size of the space.

```dart
import 'package:funi_ui/vector_shape.dart';

const VectorShape(
  'M2 2V18.2L5.8 14.6L8.9 21.6L11.4 20.5L8.4 13.7H13.7Z', // a mouse arrow
  viewBox: Size(16, 24),
  color: Color(0xFF1D1B20),
  strokeColor: Color(0xFFFFFFFF),
  strokeWidth: 1.5,
)
```

| | Flutter | html |
|---|---|---|
| Drawn by | a `CustomPaint`: the path read by package:path_parsing (kept by its data), moved and scaled, filled then stroked | a `span` of the size holding an inline `<svg viewBox>` with one `<path>` (`fill`, `stroke`, `stroke-width`) |
| Its box, for `findRenderObject` | the `CustomPaint` | the `span`: an svg element has no `offsetWidth` to measure |
| What goes past its box (half of an outline on an edge) | painted, not clipped | `overflow: visible` on the svg |
| A label | `Semantics(image: true)` | `role="img"` and `aria-label`; `aria-hidden` without one |
| Data that is not valid | drawn up to its first error, no exception | the same, as svg says |
| A space of no width or no height | nothing drawn | no svg in the box |

The defaults of the two sides are the same and none can be changed: the non
zero fill rule, miter joins (limit 4), butt caps.

Tested on both sides with the same shapes and the same points of their
boxes (a width alone, both sizes, an outline, relative commands and an arc,
invalid data, a change, a label, its measured box). Flutter: what is
painted, and the pixels of a capture (the fill, the outline above it, an
outline of 2 in a space scaled by 2.5 being 5 wide). html: what the page
finds at a point (`elementFromPoint`) and the computed style of the path.

Limits:

- One path, one fill, one outline: no gradient, no dash, no second path
  (a `Stack` of shapes does it).
- It is not an icon: it is not in `Icons` and takes no `IconTheme`; its
  colors are given.
- An outline is centered on the path: on an edge of the space, half of it
  is outside the box.

### 14.4 Built: less motion, keys, screen readers (2026-12-10)

Three needs of §14.2, each with Flutter's names.

**Less motion.** `MediaQueryData.disableAnimations`, read with
`MediaQuery.disableAnimationsOf(context)` (false without a `MediaQuery`)
and `maybeDisableAnimationsOf`. A widget that reads it is rebuilt when the
setting changes.

| | Flutter | html |
|---|---|---|
| Where it comes from | the accessibility features of the platform, through the native `MediaQuery` | `matchMedia('(prefers-reduced-motion: reduce)')`, its change event; false on the VM |
| The implicit animations, not asked | run in a twentieth of their duration (Flutter's `AnimationController` does it) | their box has the class `funi-implicit`, and the css of the page gives it `transition-duration: 0s` under the media query: the new value at once |

So an `AnimatedOpacity` needs nothing. What moves by other means (a
timer, states shown one after the other) reads the value and adapts.

**Keys.** `CallbackShortcuts(bindings:, child:)`: a map of
`SingleActivator` (a `LogicalKeyboardKey`, `control`, `shift`, `alt`,
`meta`, `includeRepeats`) to a callback, called when the key goes down
while the focus is in the child.

```dart
import 'package:funi_ui/services.dart'; // LogicalKeyboardKey

CallbackShortcuts(
  bindings: {
    const SingleActivator(LogicalKeyboardKey.arrowLeft): back,
    const SingleActivator(LogicalKeyboardKey.arrowRight): next,
  },
  child: Row(children: [backButton, nextButton]),
)
```

`LogicalKeyboardKey` is in `services.dart`, as Flutter's, with Flutter's
ids: 50 keys (the space bar, the digits, the letters, Backspace, Tab,
Enter, Escape, Delete, the arrows, Home, End, Page Up, Page Down). A test
of the Flutter renderer checks each against Flutter's own.
`ShortcutActivator` is sealed: `SingleActivator` is the only kind.

| | Flutter | html |
|---|---|---|
| Listens | a `CallbackShortcuts`, on the way of the key from the focus up | a `keydown` listener on a box: the event of the focused element bubbles to it |
| A key bound | handled: the focused button is not pressed, the key goes no further | `preventDefault` and `stopPropagation`; a `keyup` listener prevents too, a browser may press a button when the space bar goes up |
| The key | the logical key: a letter whatever Shift or Caps Lock | the `key` of the event, a letter in lower case |
| The modifiers | exactly those of the activator | the same, from `ctrlKey`, `shiftKey`, `altKey`, `metaKey` |
| A text being composed (an input method) | Flutter's | left alone (`isComposing`) |
| A box in a box | the nearest binding of the key | the same: it stops the event |

Limits:

- The focus is not given by the box: nothing is focused for you. Tab
  reaches a button. A click gives a button the focus in most browsers,
  never with Flutter: after a click there, the keys wait for a Tab,
  unless the press gives the focus itself (a `FocusNode`, §14.6).
- Bind keys the controls below can do without. The space bar and Enter are
  how a keyboard presses a button: bound on a box of buttons, they press
  none.
- In html, a control of funi that listens to the same key itself (the
  arrows of a group of radios) acts too; with Flutter the binding takes
  the key.

**Screen readers.** Four things, to say "this is one picture" and "this
text changed":

```dart
Semantics(
  container: true,                // a node of its own
  label: 'How to share a folder',
  image: true,                    // one thing, named by its label
  child: ExcludeSemantics(child: scene), // what is drawn is not read
)

Semantics(
  container: true,
  liveRegion: true,               // said when it changes
  child: Text(caption),
)
```

| | Flutter | html |
|---|---|---|
| `Semantics(container: true)` | a node of its own; without it Flutter merges what it says into the node around when it can | nothing: an element is apart already |
| `Semantics(image: true)` | the image flag | `role="img"` |
| `Semantics(liveRegion: true)` | the live region flag: announced on Android and on the web, not on iOS | `aria-live="polite"` and `aria-atomic="true"`: said whole, after what is being said |
| `ExcludeSemantics` | the same widget | `aria-hidden="true"` on a box |

A label alone is read by Flutter and often not by a browser, which wants a
role with it: `image` gives one. A live region is in the tree before its
text changes; one added with its text is not said.

`container` was found on the way: in a box of shortcuts (a node, for
Flutter), an image and a live region side by side came out as one node,
an image that is a live region, with both texts. A test keeps that case.
The name of a button is the other way round: a `Semantics(label:, image:
true)` inside an `InkWell`, without `container`, so that Flutter merges it
into the button and a browser names the button by what it holds.

Tested on both sides with the same scenarios. Flutter: the semantics
tree, key events sent to the focused button, the accessibility features of
the test platform. html: the markup on the VM; in Chrome the events sent
to the focused button and whether the page took them, and the media query
answered by the test in place of the browser. A script in a page cannot
press a key the browser trusts nor change the setting of the system, so
both were also tried once by hand in headless Chrome driven from outside
(real key presses: a bound space bar does not press the focused button,
Enter does; the setting emulated: the value turns true and the transition
of an `AnimatedOpacity` takes 0 s).

### 14.5 Built: out of the focus (2026-12-10)

`ExcludeFocus(excluding: true, child:)`, Flutter's name: Tab passes over
what is in it, a control in it cannot be given the focus, and the one that
had it loses it.

| | Flutter | html |
|---|---|---|
| The focus | `ExcludeFocus` | `inert` on a box |
| The pointer in it | still there: a tap presses | gone: no click, no hover, no text selected |
| A screen reader | still reads it | does not |

It is the one primitive whose html does more than its Flutter, against
the rule of §7 that a mapping holds: html has no way to take the focus
of a subtree away alone (`tabindex="-1"` is per element: each control of
funi would have to look for a flag above it). `inert` was chosen, its
difference written here and in the doc comment, for the use that asked
for it: a picture made of widgets gives up the three anyway.
`IgnorePointer`, `ExcludeSemantics` and `ExcludeFocus` together are the
same on both. Alone, it is for what is neither clicked nor read.

Tested on both sides with the same scenarios: Tab over it (with Flutter;
a script in a page cannot press Tab, so in Chrome it is "cannot be given
the focus"), the focus asked for and not given, lost when it turns on,
given again when it turns off. The difference has a test on each side:
with Flutter a tap in it presses and its semantics node is there; in
Chrome what a pointer finds at the middle of a button in it is not in the
box. Tried once with a real Tab key in headless Chrome driven from
outside: three buttons drawn in such a box are passed over.

### 14.6 Built: giving the focus (2026-12-10)

`FocusNode`, Flutter's name, and a `focusNode` on the buttons
(`TextButton`, `ElevatedButton`, `FilledButton`, `OutlinedButton`), on
`IconButton` and on `InkWell`: `requestFocus()`, `unfocus()`, `hasFocus`,
`hasPrimaryFocus`, listeners, `dispose()`.

```dart
final _next = FocusNode(); // in a State, disposed with it

IconButton(
  focusNode: _next,
  onPressed: () {
    _next.requestFocus(); // the keys bound around work after a click
    next();
  },
  icon: const Icon(Icons.chevron_right),
)
```

| | Flutter | html |
|---|---|---|
| The node | a `FocusNode` of Flutter for each funi node, given to the widget, disposed with it | the element of the control, found below a component that adds nothing to the page |
| `requestFocus()` | the same; given at the next frame | `element.focus()`, given at once; asked before the element is in the page, after the frame |
| `hasFocus`, `hasPrimaryFocus` | the same | `document.activeElement` is in, or is, the element |
| A listener | told by Flutter's node | told on the `focus` and `blur` of the element |
| What cannot be pressed, or is in an `ExcludeFocus` | not given the focus | the same: `focus()` does nothing there |
| Asked before a control has the node | given when one does | the same |

What it is for: keys bound around controls (§14.4) work only when one of
them has the focus, and a click does not give it with Flutter, nor in
every browser. A press that calls `requestFocus()` on the node of its
control gives it on both. And a control turned off loses the focus: code
hands it to another one first.

Differences:

- **When it is given.** With Flutter at the next frame: `hasFocus` is
  still false right after `requestFocus()`. In html at once. Do not read
  it in the same turn.
- **A listener.** A browser sends no `blur` when a control loses the
  focus by being turned off or removed; Flutter tells. `hasFocus` is
  right on both.
- **What shows.** Each side decides whether a control focused by code
  looks focused: Flutter by its highlight mode (the last input, mouse and
  keys or touch), a browser by `:focus-visible`, which funi's css uses
  (after a key, as a rule). Not covered by a test.

Not built:

- The `Focus` widget (a box that takes the focus, `onFocusChange`). A box
  with a `tabindex` takes the focus at any click in it in a browser,
  never with Flutter: a mapping to decide when a use asks for it.
- `autofocus` on the buttons (a `requestFocus()` in `initState` does it),
  `focusNode` on the fields (`TextField` has `autofocus`), `FocusScope`,
  the order of Tab.

Tested on both sides with the same scenarios: the focus given to a text
button, an icon button and an ink well, the keys of the box around
following; what a listener sees; taken away; not given to a button that
cannot be pressed nor in an `ExcludeFocus`; asked before its button is
there; a node moved from a button to another. On the VM, the page is the
same with and without a node. Tried with real keys in headless Chrome
driven from outside: a button turned off while it had the focus, the
focus handed to the next one by code first, the keys bound around still
work (before, the focus went to the body and they stopped).

### 14.7 Built: scrolling to a widget, an id (2026-12-14)

For a recipe view, where a step links the parts of the recipe it uses
(*fold in the beaten whites*: the part of the whites, further down), a
tap scrolls there.

- `Scrollable.ensureVisible(context, alignment:, duration:, curve:)`,
  Flutter's call (a static only: the scroll views are the widgets), on
  the context of a `GlobalKey`. Flutter: its `Scrollable.ensureVisible`,
  a jump when the system asks for less motion. html: the element's
  `scrollIntoView` (`block` start, center or end from the alignment),
  smooth with a duration: the browser's motion and duration, not the
  curve; a jump with `prefers-reduced-motion`. Nothing on a server.
- `Semantics(identifier:)`: Flutter's `identifier` of the node (a test
  finds it, `find.bySemanticsIdentifier`), the `id` of the element in
  html, so a page without a script links to it (`#<id>`). A page with a
  `<base href>` resolves `#<id>` against the base: link to the page's
  own path relative to the base (`r/<slug>#<id>` under `/`), which the
  router leaves to the browser (a path without its `/`).
- `Semantics` now passes the width of its child in html, as
  `ExcludeSemantics` (it lays nothing out in Flutter).

Tested on both sides with the same scene (a list of 200, the target 300
down): its top at the top, centered (75 from the top).
