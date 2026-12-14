# funi_ui widgets and values

Everything `package:funi_ui/funi_ui_material.dart` gives for layout, content
and Material surfaces, with its parameters (every widget also takes `key`).
A name missing here is not in funi. The form controls are in the
`funi-ui-forms` skill, the theme values in `funi-ui-theme`, the router in
`funi-ui-router`.

## Framework and state

| Name | Api |
|---|---|
| `StatelessWidget` | `build(context)` |
| `StatefulWidget`, `State<T>` | `initState`, `didChangeDependencies`, `didUpdateWidget`, `reassemble`, `dispose`, `setState`, `mounted`, `context`, `widget` |
| `InheritedWidget` | `child`, `updateShouldNotify(old)`; read with `context.dependOnInheritedWidgetOfExactType<T>()` |
| `BuildContext` | `widget`, `mounted`, `dependOnInheritedWidgetOfExactType<T>()` |
| `Key`, `ValueKey<T>`, `GlobalKey<T extends State>` | `GlobalKey`: `currentState`, `currentContext`, `currentWidget`, stateful widgets only |
| `Listenable`, `ChangeNotifier` | `addListener`, `removeListener`, `notifyListeners`, `dispose`; a mixin class (`with ChangeNotifier`) |
| `ValueNotifier<T>`, `ValueListenable<T>` | `value`; notifies when `==` says it changed |
| `ListenableBuilder` | `listenable`, `builder(context, child)`, `child` |
| `Builder` | `builder(context)` |
| `SynchronousFuture<T>` | a future whose `then` runs at once |
| `VoidCallback`, `ValueChanged<T>`, `WidgetBuilder`, `IndexedWidgetBuilder`, `NullableIndexedWidgetBuilder` | typedefs |

## Text, icons, images

| Widget | Parameters | Notes |
|---|---|---|
| `Text(data)` | `style`, `textAlign`, `maxLines`, `overflow` | `style` overrides the non null fields of the inherited one |
| `Text.rich(span)` | the same | a `TextSpan(text, children, style, recognizer)`; only `TapGestureRecognizer` (`onTap`), owned and disposed of by a `State` |
| `Icon(icon)` | `size` (24), `color`, `semanticLabel` | an icon of funi's `Icons` only |
| `Image(image:)` | `width`, `height`, `fit`, `semanticLabel` | `NetworkImage(url)`, `AssetImage(name, package:)` |
| `Image.network(src)`, `Image.asset(name, package:)` | the same | not const; `fit` null is `BoxFit.scaleDown` |

`TextStyle`: `color`, `backgroundColor`, `fontSize`, `fontWeight`
(`FontWeight.w100` to `w900`, `normal`, `bold`), `fontStyle`, `fontFamily`,
`letterSpacing`, `height`, `decoration` (`TextDecoration.none`, `underline`,
`overline`, `lineThrough`, `TextDecoration.combine([...])`),
`decorationColor`; `copyWith`, `merge`. In html a `TextDecoration.none` of a
span inside a decorated span is ignored.

`TextAlign`: `left`, `right`, `center`, `justify`, `start`, `end`.
`TextOverflow`: `clip`, `fade`, `ellipsis`, `visible`. `BoxFit`: `fill`,
`contain`, `cover`, `fitWidth`, `fitHeight`, `none`, `scaleDown`.

`Icons`: `add`, `remove`, `refresh`, `menu`, `arrow_back`, `arrow_forward`,
`chevron_left`, `chevron_right`, `arrow_drop_up`, `arrow_drop_down`,
`calendar_today`, `calendar_today_outlined`, `access_time`, `home_outlined`,
`article_outlined`, `build_outlined`, `call_outlined`, `info_outlined`,
`campaign_outlined`, `mail_outlined`, `help_outline`, `group_outlined`,
`school_outlined`, `auto_awesome_outlined`, `notifications_outlined`,
`place_outlined`, `search`, `person_outline`, `visibility_outlined`,
`visibility_off_outlined`, `check`, `close`, `send`, `shopping_cart`,
`add_shopping_cart`, `delete_outline`, `park`, `eco`, `content_copy`,
`lock_outline`, `upload_file`, `crop`, `crop_free`, `download`, `image`, `share`,
`chat_bubble_outline`, `star`, `event`, `question_mark`, `edit`, `verified`,
`how_to_vote`. Another `IconData` is a question mark in Flutter and its
name as text in html.

## Layout

| Widget | Parameters | Notes |
|---|---|---|
| `Center` | `child` | takes all the space it can |
| `Align` | `alignment` (`Alignment.center`), `child` | `Alignment(x, y)` and the nine constants |
| `Row`, `Column` | `mainAxisAlignment`, `crossAxisAlignment`, `mainAxisSize`, `children` | no `spacing`: put `SizedBox` gaps |
| `Expanded` | `flex`, `child` | a direct child of its `Row` or `Column` |
| `Flexible` | `flex`, `fit` (`FlexFit.loose`), `child` | the same |
| `Spacer` | `flex` | |
| `SizedBox` | `width`, `height`, `child` | `SizedBox.shrink()`, `SizedBox.square(dimension:)` |
| `Padding` | `padding`, `child` | |
| `Container` | `padding`, `margin`, `color`, `decoration`, `width`, `height`, `constraints`, `child` | `color` or `decoration`, not both; no `alignment` |
| `ClipRRect` | `borderRadius`, `child` | |
| `IntrinsicHeight` | `child` | around a stretched `Row`: its children as tall as the tallest |
| `Wrap` | `alignment`, `spacing`, `runSpacing`, `crossAxisAlignment`, `children` | horizontal only |
| `Stack` | `alignment` (`Alignment.topLeft`), `fit`, `clipBehavior` (`Clip.hardEdge`), `children` | as big as its largest child that is not positioned |
| `Positioned` | `left`, `top`, `right`, `bottom`, `width`, `height`, `child` | a direct child of its `Stack`; `Positioned.fill` |
| `SingleChildScrollView` | `scrollDirection`, `padding`, `child` | vertical, or horizontal |
| `ListView` | `padding`, `children` | vertical, each child as wide as the list |
| `ListView.builder` | `padding`, `itemBuilder`, `itemCount` | lazy; ends where the builder returns null |
| `ListView.separated` | `padding`, `itemBuilder`, `separatorBuilder`, `itemCount` | lazy, not const |
| `GestureDetector` | `onTap`, `onDoubleTap`, `onLongPress`, `child` | with `onDoubleTap`, a tap is told after 300 ms; opaque in html |
| `Semantics` | `container` (false), `header`, `headingLevel` (1 to 6), `label`, `image`, `liveRegion`, `identifier`, `child` | an `<h1>`...`<h6>`, an `aria-label`, `role="img"`, `aria-live="polite"`, an `id` (`identifier`) in html; `container`: a node of its own in Flutter |
| `ExcludeSemantics` | `excluding` (true), `child` | hidden from screen readers: `aria-hidden="true"` in html |
| `ExcludeFocus` | `excluding` (true), `child` | out of the focus of a keyboard; `inert` in html, where the pointer and the screen readers go too |
| `FocusNode` | `requestFocus()`, `unfocus()`, `hasFocus`, `hasPrimaryFocus`, listeners, `dispose()` | the focus of one control, given from code: the `focusNode` of a button, an `IconButton`, an `InkWell` |
| `CallbackShortcuts` | `bindings` (a map of `SingleActivator` to a callback), `child` | keys while the focus is in the child; a `keydown` listener in html |
| `SingleActivator` | a `LogicalKeyboardKey` (`services.dart`), `control`, `shift`, `alt`, `meta`, `includeRepeats` (true) | the modifiers held are exactly those |

`MainAxisAlignment`: `start`, `end`, `center`, `spaceBetween`,
`spaceAround`, `spaceEvenly`. `CrossAxisAlignment`: `start`, `end`,
`center`, `stretch` (no `baseline`). `MainAxisSize`: `min`, `max`.
`WrapAlignment`: as `MainAxisAlignment`. `WrapCrossAlignment`: `start`,
`end`, `center`. `StackFit`: `loose`, `expand`. `Clip`: `none`, `hardEdge`,
`antiAlias`.

## Geometry and decoration

| Value | Constructors |
|---|---|
| `EdgeInsets` | `.all(v)`, `.only(left:, top:, right:, bottom:)`, `.symmetric(vertical:, horizontal:)`, `.fromLTRB(l, t, r, b)`, `.zero` |
| `Radius` | `.circular(x)`, `.zero` |
| `BorderRadius` | `.all(radius)`, `.circular(x)` (not const), `.only(topLeft:, ...)`, `.zero` |
| `BorderSide` | `BorderSide(color:, width:)`, `.none` |
| `Border` | `Border(top:, right:, bottom:, left:)`, `Border.all(color:, width:)` (not const), `.fromBorderSide(side)` |
| `BoxShadow` | `color`, `offset`, `blurRadius`, `spreadRadius` |
| `LinearGradient` | `begin`, `end`, `colors`, `stops` |
| `BoxDecoration` | `color`, `border`, `borderRadius`, `boxShadow`, `gradient` |
| `BoxConstraints` | `minWidth`, `maxWidth`, `minHeight`, `maxHeight` |
| `ShapeBorder` | `RoundedRectangleBorder(side:, borderRadius:)`, `StadiumBorder(side:)` |
| `Offset(dx, dy)`, `Size(width, height)`, `Alignment(x, y)` | |

No `EdgeInsetsDirectional`, no `BoxShape`: a circle is a `BorderRadius` of
half the size.

## Material surfaces

| Widget | Parameters | Notes |
|---|---|---|
| `MaterialApp` | `title`, `theme`, `darkTheme`, `themeMode`, `home`, `debugShowCheckedModeBanner`, `locale`, `supportedLocales`, `localizationsDelegates`, `localeResolutionCallback`, `fonts` | `fonts` is funi's own |
| `MaterialApp.router` | the same, with `routerDelegate`, `routeInformationParser` in place of `home` | |
| `Scaffold` | `appBar`, `body`, `floatingActionButton`, `bottomNavigationBar`, `backgroundColor` | the body does not scroll |
| `AppBar` | `title`, `actions`, `backgroundColor`, `foregroundColor`, `toolbarHeight` (56), `centerTitle` | no `leading`, no `bottom` |
| `FloatingActionButton` | `onPressed`, `tooltip`, `backgroundColor`, `foregroundColor`, `child` | |
| `Material` | `color`, `elevation`, `borderRadius`, `child` | the ink of an `InkWell` below is painted on it |
| `InkWell` | `onTap`, `borderRadius`, `focusNode`, `child` | a button of its own for screen readers |
| `Card` | `color`, `elevation` (1), `shape` (12 rounded), `margin` (4), `child` | |
| `Divider` | `height` (16), `thickness` (1), `indent`, `endIndent`, `color` | |
| `CircularProgressIndicator` | `value`, `backgroundColor`, `color`, `strokeWidth` (4), `semanticsLabel` | 36 x 36, or the size of a `SizedBox.square` around it |
| `ListTile` | `leading`, `title`, `subtitle`, `trailing`, `isThreeLine`, `dense`, `shape`, `selectedColor`, `iconColor`, `textColor`, `contentPadding`, `enabled`, `onTap`, `selected`, `tileColor`, `selectedTileColor`, `horizontalTitleGap`, `minVerticalPadding`, `minLeadingWidth`, `minTileHeight` | Material 3 sizes: 56, 72, 88 high |

## Buttons

| Widget | Constructors |
|---|---|
| `TextButton`, `ElevatedButton`, `OutlinedButton` | `(onPressed:, onLongPress:, style:, focusNode:, child:)`, `.icon(onPressed:, icon:, label:, iconAlignment:, ...)` |
| `FilledButton` | the same, with `.tonal(...)` and `.tonalIcon(...)` |
| `IconButton` | `(onPressed:, icon:, tooltip:, color:, iconSize:, padding:, style:, focusNode:)`, `.filled`, `.filledTonal`, `.outlined` |

`<Button>.styleFrom(foregroundColor:, backgroundColor:,
disabledForegroundColor:, disabledBackgroundColor:, iconColor:,
disabledIconColor:, iconSize:, iconAlignment:, overlayColor:, elevation:,
textStyle:, padding:, minimumSize:, side:, shape:)`;
`IconButton.styleFrom` has the colors, `iconSize`, `padding`, `minimumSize`,
`side`, `shape`.

`ButtonStyle(textStyle:, backgroundColor:, foregroundColor:, overlayColor:,
elevation:, padding:, minimumSize:, iconColor:, iconSize:, side:, shape:,
iconAlignment:)`: each a `WidgetStateProperty` (`WidgetStatePropertyAll(v)`,
`WidgetStateProperty.resolveWith((states) => ...)`), but `iconAlignment`.
A button resolves its own style, then the theme's
(`ThemeData.filledButtonTheme`...), then Material 3's. Its tap target is 48
high on both renderers.

## Platform

| Name | Api |
|---|---|
| `MediaQuery` | `of`, `maybeOf`, `sizeOf`, `maybeSizeOf`, `platformBrightnessOf`, `maybePlatformBrightnessOf`, `alwaysUse24HourFormatOf`, `disableAnimationsOf`, `maybeDisableAnimationsOf` |
| `MediaQueryData` | `size`, `platformBrightness`, `alwaysUse24HourFormat`, `disableAnimations` (less motion asked by the system) |
| `LogicalKeyboardKey` (`services.dart`) | `space`, `digit0` to `digit9`, `keyA` to `keyZ`, `backspace`, `tab`, `enter`, `escape`, `delete`, `arrowLeft`, `arrowRight`, `arrowUp`, `arrowDown`, `home`, `end`, `pageUp`, `pageDown`; `keyId` (Flutter's) |
| `Clipboard` (`services.dart`) | `setData(ClipboardData(text:))`, `getData(Clipboard.kTextPlain)`, `hasStrings()` |
| `FuniUi` | `name`, `runApp(app)`: implemented by `funiUiFlutter` and `funiUiJaspr` |

## More examples

### A box: a decoration, constraints, a badge in a stack

```dart
import 'package:funi_ui/funi_ui_material.dart';

Widget badge(BuildContext context, {required String label, int count = 0}) {
  final scheme = Theme.of(context).colorScheme;
  return Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        constraints: const BoxConstraints(minWidth: 96),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.2),
              offset: const Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      if (count > 0)
        Positioned(
          top: -6,
          right: -6,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: scheme.error,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(color: scheme.onError, fontSize: 11),
            ),
          ),
        ),
    ],
  );
}
```

### Buttons and their styles

```dart
import 'package:funi_ui/funi_ui_material.dart';

Widget actions({required VoidCallback? onSave, required VoidCallback onCancel}) =>
    Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // A null onPressed disables the button.
        FilledButton.icon(
          onPressed: onSave,
          icon: const Icon(Icons.check),
          label: const Text('Save'),
        ),
        FilledButton.tonal(onPressed: onSave, child: const Text('Save a copy')),
        OutlinedButton(
          onPressed: onCancel,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: onSave,
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.hovered)
                  ? Colors.teal
                  : Colors.green,
            ),
            foregroundColor: const WidgetStatePropertyAll(Colors.white),
          ),
          child: const Text('Publish'),
        ),
        IconButton(
          onPressed: onCancel,
          tooltip: 'Close',
          icon: const Icon(Icons.close),
        ),
      ],
    );
```

### A rich text with a link

The `State` owns the recognizer and disposes of it, as in Flutter.

```dart
import 'package:funi_ui/funi_ui_material.dart';

class Terms extends StatefulWidget {
  const Terms({super.key, required this.onOpenTerms});

  final VoidCallback onOpenTerms;

  @override
  State<Terms> createState() => _TermsState();
}

class _TermsState extends State<Terms> {
  late final _link = TapGestureRecognizer()
    ..onTap = () => widget.onOpenTerms();

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: 'By signing up you accept ',
      children: [
        TextSpan(
          text: 'the terms',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
          recognizer: _link,
        ),
        const TextSpan(text: '.'),
      ],
    ),
  );
}
```

### Data for the widgets below: an inherited widget

```dart
import 'package:funi_ui/funi_ui_material.dart';

class CartScope extends InheritedWidget {
  const CartScope({super.key, required this.count, required super.child});

  final int count;

  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CartScope>()?.count ?? 0;

  @override
  bool updateShouldNotify(CartScope oldWidget) => count != oldWidget.count;
}

class CartCount extends StatelessWidget {
  const CartCount({super.key});

  // Rebuilt when the count of the scope above changes.
  @override
  Widget build(BuildContext context) => Text('${CartScope.of(context)}');
}
```
