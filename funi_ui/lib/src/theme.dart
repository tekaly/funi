import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:meta/meta.dart';

import 'component_themes.dart';
import 'framework.dart';
import 'icons.dart';
import 'input_decoration.dart';
import 'painting.dart';

/// A few colors of the Material palette, as Flutter `Colors`.
abstract final class Colors {
  /// Fully transparent.
  static const transparent = Color(0x00000000);

  /// Opaque black.
  static const black = Color(0xFF000000);

  /// Opaque white.
  static const white = Color(0xFFFFFFFF);

  /// Material red 500.
  static const red = Color(0xFFF44336);

  /// Material deep purple 500 (the seed of the Flutter counter template).
  static const deepPurple = Color(0xFF673AB7);

  /// Material indigo 500.
  static const indigo = Color(0xFF3F51B5);

  /// Material blue 500.
  static const blue = Color(0xFF2196F3);

  /// Material teal 500.
  static const teal = Color(0xFF009688);

  /// Material green 500.
  static const green = Color(0xFF4CAF50);

  /// Material orange 500.
  static const orange = Color(0xFFFF9800);
}

/// The algorithms deriving a color scheme from a seed color, as Flutter's
/// `DynamicSchemeVariant` (those of material_color_utilities).
enum DynamicSchemeVariant {
  /// The default: calm colors, a hint of the seed.
  tonalSpot,

  /// The colors of the seed kept: the seed itself is the primary
  /// container (moved a little when it would not stand out from the
  /// surface), the primary a tone of its hue that contrasts with it
  /// (darker in a light scheme, lighter in a dark one); the tertiary is
  /// its complement.
  fidelity,

  /// Grays only.
  monochrome,

  /// Near grays.
  neutral,

  /// Vivid colors.
  vibrant,

  /// Playful: the hues turned away from the seed.
  expressive,

  /// As [fidelity] (the seed as the primary container), the tertiary a
  /// hue next to the seed.
  content,

  /// A rainbow of hues.
  rainbow,

  /// Contrasting hues.
  fruitSalad,
}

/// The colors of a Material 3 theme, the roles of a Flutter `ColorScheme`
/// (without the fixed and the deprecated ones).
@immutable
class ColorScheme {
  /// Creates a color scheme from all its roles.
  const ColorScheme({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.error,
    required this.onError,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.surfaceContainerLow,
    required this.surfaceContainerHighest,
    required this.outline,
    required this.outlineVariant,
    required this.shadow,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inversePrimary,
    this.seedColor,
    this.dynamicSchemeVariant,
    this._tertiaryContainer,
    this._onTertiaryContainer,
    this._errorContainer,
    this._onErrorContainer,
    this._surfaceDim,
    this._surfaceBright,
    this._surfaceContainerLowest,
    this._surfaceContainer,
    this._surfaceContainerHigh,
    this._scrim,
    this._surfaceTint,
  });

  /// The scheme Material 3 derives from [seedColor] (tonal spot), with the
  /// algorithm of Flutter's `ColorScheme.fromSeed`: same colors on every
  /// renderer.
  factory ColorScheme.fromSeed({
    required Color seedColor,
    Brightness brightness = Brightness.light,
    DynamicSchemeVariant dynamicSchemeVariant = DynamicSchemeVariant.tonalSpot,
  }) {
    final source = Hct.fromInt(seedColor.toARGB32());
    final isDark = brightness == Brightness.dark;
    const contrast = 0.0;
    final scheme = switch (dynamicSchemeVariant) {
      DynamicSchemeVariant.tonalSpot => SchemeTonalSpot(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.fidelity => SchemeFidelity(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.monochrome => SchemeMonochrome(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.neutral => SchemeNeutral(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.vibrant => SchemeVibrant(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.expressive => SchemeExpressive(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.content => SchemeContent(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.rainbow => SchemeRainbow(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      DynamicSchemeVariant.fruitSalad => SchemeFruitSalad(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
    };
    Color c(DynamicColor color) => Color(color.getArgb(scheme));
    return ColorScheme(
      brightness: brightness,
      seedColor: seedColor,
      dynamicSchemeVariant: dynamicSchemeVariant,
      primary: c(MaterialDynamicColors.primary),
      onPrimary: c(MaterialDynamicColors.onPrimary),
      primaryContainer: c(MaterialDynamicColors.primaryContainer),
      onPrimaryContainer: c(MaterialDynamicColors.onPrimaryContainer),
      secondary: c(MaterialDynamicColors.secondary),
      onSecondary: c(MaterialDynamicColors.onSecondary),
      secondaryContainer: c(MaterialDynamicColors.secondaryContainer),
      onSecondaryContainer: c(MaterialDynamicColors.onSecondaryContainer),
      tertiary: c(MaterialDynamicColors.tertiary),
      onTertiary: c(MaterialDynamicColors.onTertiary),
      error: c(MaterialDynamicColors.error),
      onError: c(MaterialDynamicColors.onError),
      surface: c(MaterialDynamicColors.surface),
      onSurface: c(MaterialDynamicColors.onSurface),
      onSurfaceVariant: c(MaterialDynamicColors.onSurfaceVariant),
      surfaceContainerLow: c(MaterialDynamicColors.surfaceContainerLow),
      surfaceContainerHighest: c(MaterialDynamicColors.surfaceContainerHighest),
      outline: c(MaterialDynamicColors.outline),
      outlineVariant: c(MaterialDynamicColors.outlineVariant),
      shadow: c(MaterialDynamicColors.shadow),
      inverseSurface: c(MaterialDynamicColors.inverseSurface),
      onInverseSurface: c(MaterialDynamicColors.inverseOnSurface),
      inversePrimary: c(MaterialDynamicColors.inversePrimary),
      tertiaryContainer: c(MaterialDynamicColors.tertiaryContainer),
      onTertiaryContainer: c(MaterialDynamicColors.onTertiaryContainer),
      errorContainer: c(MaterialDynamicColors.errorContainer),
      onErrorContainer: c(MaterialDynamicColors.onErrorContainer),
      surfaceDim: c(MaterialDynamicColors.surfaceDim),
      surfaceBright: c(MaterialDynamicColors.surfaceBright),
      surfaceContainerLowest: c(MaterialDynamicColors.surfaceContainerLowest),
      surfaceContainer: c(MaterialDynamicColors.surfaceContainer),
      surfaceContainerHigh: c(MaterialDynamicColors.surfaceContainerHigh),
      scrim: c(MaterialDynamicColors.scrim),
      // As Flutter: the primary (not the surfaceTint of the scheme).
      surfaceTint: c(MaterialDynamicColors.primary),
    );
  }

  /// Light or dark.
  final Brightness brightness;

  /// The seed the scheme was derived from, if any: a renderer may derive
  /// the roles funi does not have from it.
  final Color? seedColor;

  /// The algorithm of [seedColor], when derived from it.
  final DynamicSchemeVariant? dynamicSchemeVariant;

  static const _black = Color(0xFF000000);
  final Color? _tertiaryContainer;

  /// Tonal containers of the accents. (default: [tertiary]).
  Color get tertiaryContainer => _tertiaryContainer ?? tertiary;
  final Color? _onTertiaryContainer;

  /// Text and icons on [tertiaryContainer]. (default: [onTertiary]).
  Color get onTertiaryContainer => _onTertiaryContainer ?? onTertiary;
  final Color? _errorContainer;

  /// The containers of errors. (default: [error]).
  Color get errorContainer => _errorContainer ?? error;
  final Color? _onErrorContainer;

  /// Text and icons on [errorContainer]. (default: [onError]).
  Color get onErrorContainer => _onErrorContainer ?? onError;
  final Color? _surfaceDim;

  /// The dimmest surface. (default: [surface]).
  Color get surfaceDim => _surfaceDim ?? surface;
  final Color? _surfaceBright;

  /// The brightest surface. (default: [surface]).
  Color get surfaceBright => _surfaceBright ?? surface;
  final Color? _surfaceContainerLowest;

  /// The least emphasized surface container. (default: [surface]).
  Color get surfaceContainerLowest => _surfaceContainerLowest ?? surface;
  final Color? _surfaceContainer;

  /// The default surface container. (default: [surface]).
  Color get surfaceContainer => _surfaceContainer ?? surface;
  final Color? _surfaceContainerHigh;

  /// A more emphasized surface container. (default: [surface]).
  Color get surfaceContainerHigh => _surfaceContainerHigh ?? surface;
  final Color? _scrim;

  /// The scrim behind a modal. (default: [Colors.black]).
  Color get scrim => _scrim ?? _black;
  final Color? _surfaceTint;

  /// The tint of the elevated surfaces (Material 3). (default: [primary]).
  Color get surfaceTint => _surfaceTint ?? primary;

  /// Prominent components (filled buttons, active states).
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  /// Less prominent components (floating action button).
  final Color primaryContainer;

  /// Text and icons on [primaryContainer].
  final Color onPrimaryContainer;

  /// Less prominent components than [primary].
  final Color secondary;

  /// Text and icons on [secondary].
  final Color onSecondary;

  /// Tonal components.
  final Color secondaryContainer;

  /// Text and icons on [secondaryContainer].
  final Color onSecondaryContainer;

  /// Contrasting accents.
  final Color tertiary;

  /// Text and icons on [tertiary].
  final Color onTertiary;

  /// Errors.
  final Color error;

  /// Text and icons on [error].
  final Color onError;

  /// Background of the screens and the app bars.
  final Color surface;

  /// Text and icons on [surface].
  final Color onSurface;

  /// Less prominent text and icons on [surface].
  final Color onSurfaceVariant;

  /// A less emphasized surface container (cards).
  final Color surfaceContainerLow;

  /// The most emphasized surface container.
  final Color surfaceContainerHighest;

  /// Borders.
  final Color outline;

  /// Decorative borders (dividers).
  final Color outlineVariant;

  /// Shadows.
  final Color shadow;

  /// Background of the elements contrasting with the surface (snack bars).
  final Color inverseSurface;

  /// Text and icons on [inverseSurface].
  final Color onInverseSurface;

  /// Primary on an inverse surface (also the app bar of the Flutter counter
  /// template).
  final Color inversePrimary;

  List<Object?> get _values => [
    brightness,
    seedColor,
    primary,
    onPrimary,
    primaryContainer,
    onPrimaryContainer,
    secondary,
    onSecondary,
    secondaryContainer,
    onSecondaryContainer,
    tertiary,
    onTertiary,
    error,
    onError,
    surface,
    onSurface,
    onSurfaceVariant,
    surfaceContainerLow,
    surfaceContainerHighest,
    outline,
    outlineVariant,
    shadow,
    inverseSurface,
    onInverseSurface,
    inversePrimary,
    dynamicSchemeVariant,
    tertiaryContainer,
    onTertiaryContainer,
    errorContainer,
    onErrorContainer,
    surfaceDim,
    surfaceBright,
    surfaceContainerLowest,
    surfaceContainer,
    surfaceContainerHigh,
    scrim,
    surfaceTint,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! ColorScheme) {
      return false;
    }
    final a = _values;
    final b = other._values;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_values);
}

/// The Material 3 type scale, as a Flutter `TextTheme`.
@immutable
class TextTheme {
  /// Creates a text theme; the default values are the Material 3 (2021)
  /// type scale Flutter uses, without color nor font family (inherited).
  const TextTheme({
    this.displayLarge = const TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
      height: 1.12,
    ),
    this.displayMedium = const TextStyle(
      fontSize: 45,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.16,
    ),
    this.displaySmall = const TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.22,
    ),
    this.headlineLarge = const TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.25,
    ),
    this.headlineMedium = const TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.29,
    ),
    this.headlineSmall = const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.33,
    ),
    this.titleLarge = const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.27,
    ),
    this.titleMedium = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      height: 1.5,
    ),
    this.titleSmall = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    this.labelLarge = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    this.labelMedium = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.33,
    ),
    this.labelSmall = const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.45,
    ),
    this.bodyLarge = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      height: 1.5,
    ),
    this.bodyMedium = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      height: 1.43,
    ),
    this.bodySmall = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.33,
    ),
  });

  /// Display, large.
  final TextStyle displayLarge;

  /// Display, medium.
  final TextStyle displayMedium;

  /// Display, small.
  final TextStyle displaySmall;

  /// Headline, large.
  final TextStyle headlineLarge;

  /// Headline, medium (the counter value of the Flutter template).
  final TextStyle headlineMedium;

  /// Headline, small.
  final TextStyle headlineSmall;

  /// Title, large (app bar titles).
  final TextStyle titleLarge;

  /// Title, medium.
  final TextStyle titleMedium;

  /// Title, small.
  final TextStyle titleSmall;

  /// Label, large (buttons).
  final TextStyle labelLarge;

  /// Label, medium.
  final TextStyle labelMedium;

  /// Label, small.
  final TextStyle labelSmall;

  /// Body, large.
  final TextStyle bodyLarge;

  /// Body, medium (the default text style of a scaffold).
  final TextStyle bodyMedium;

  /// Body, small.
  final TextStyle bodySmall;

  /// A copy of this text theme with the given styles replaced.
  TextTheme copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
  }) => TextTheme(
    displayLarge: displayLarge ?? this.displayLarge,
    displayMedium: displayMedium ?? this.displayMedium,
    displaySmall: displaySmall ?? this.displaySmall,
    headlineLarge: headlineLarge ?? this.headlineLarge,
    headlineMedium: headlineMedium ?? this.headlineMedium,
    headlineSmall: headlineSmall ?? this.headlineSmall,
    titleLarge: titleLarge ?? this.titleLarge,
    titleMedium: titleMedium ?? this.titleMedium,
    titleSmall: titleSmall ?? this.titleSmall,
    labelLarge: labelLarge ?? this.labelLarge,
    labelMedium: labelMedium ?? this.labelMedium,
    labelSmall: labelSmall ?? this.labelSmall,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    bodyMedium: bodyMedium ?? this.bodyMedium,
    bodySmall: bodySmall ?? this.bodySmall,
  );

  /// A copy of this text theme with [fontFamily] in every style,
  /// [displayColor] in the display and headline styles and [bodyColor] in
  /// the others, as Flutter's `TextTheme.apply`.
  TextTheme apply({String? fontFamily, Color? bodyColor, Color? displayColor}) {
    TextStyle display(TextStyle style) =>
        style.copyWith(fontFamily: fontFamily, color: displayColor);
    TextStyle body(TextStyle style) =>
        style.copyWith(fontFamily: fontFamily, color: bodyColor);
    return TextTheme(
      displayLarge: display(displayLarge),
      displayMedium: display(displayMedium),
      displaySmall: display(displaySmall),
      headlineLarge: display(headlineLarge),
      headlineMedium: display(headlineMedium),
      headlineSmall: display(headlineSmall),
      titleLarge: body(titleLarge),
      titleMedium: body(titleMedium),
      titleSmall: body(titleSmall),
      labelLarge: body(labelLarge),
      labelMedium: body(labelMedium),
      labelSmall: body(labelSmall),
      bodyLarge: body(bodyLarge),
      bodyMedium: body(bodyMedium),
      bodySmall: body(bodySmall),
    );
  }

  /// The styles, in the order of the type scale.
  List<TextStyle> get styles => [
    displayLarge,
    displayMedium,
    displaySmall,
    headlineLarge,
    headlineMedium,
    headlineSmall,
    titleLarge,
    titleMedium,
    titleSmall,
    labelLarge,
    labelMedium,
    labelSmall,
    bodyLarge,
    bodyMedium,
    bodySmall,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! TextTheme) {
      return false;
    }
    final a = styles;
    final b = other.styles;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(styles);
}

/// The visual configuration of a Material app, as a Flutter `ThemeData`.
@immutable
class ThemeData {
  /// Creates a theme; without [colorScheme], the Material 3 baseline scheme
  /// (seed `0xFF6750A4`) of [brightness].
  ///
  /// [fontFamily] is applied to every style of [textTheme]; the colors of
  /// the backgrounds default to the surface of [colorScheme]; each component
  /// theme to the Material 3 values of its widget.
  factory ThemeData({
    ColorScheme? colorScheme,
    Brightness? brightness,
    TextTheme? textTheme,
    String? fontFamily,
    Color? scaffoldBackgroundColor,
    Color? canvasColor,
    IconThemeData? iconTheme,
    AppBarThemeData? appBarTheme,
    CardThemeData? cardTheme,
    ListTileThemeData? listTileTheme,
    DividerThemeData? dividerTheme,
    FloatingActionButtonThemeData? floatingActionButtonTheme,
    FilledButtonThemeData? filledButtonTheme,
    ElevatedButtonThemeData? elevatedButtonTheme,
    OutlinedButtonThemeData? outlinedButtonTheme,
    TextButtonThemeData? textButtonTheme,
    IconButtonThemeData? iconButtonTheme,
    InputDecorationThemeData? inputDecorationTheme,
    CheckboxThemeData? checkboxTheme,
    SwitchThemeData? switchTheme,
    Iterable<ThemeExtension<dynamic>>? extensions,
  }) {
    colorScheme ??= ColorScheme.fromSeed(
      seedColor: const Color(0xFF6750A4),
      brightness: brightness ?? Brightness.light,
    );
    textTheme ??= const TextTheme();
    if (fontFamily != null) {
      textTheme = textTheme.apply(fontFamily: fontFamily);
    }
    return ThemeData._(
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor ?? colorScheme.surface,
      canvasColor: canvasColor ?? colorScheme.surface,
      iconTheme: iconTheme ?? const IconThemeData(),
      appBarTheme: appBarTheme ?? const AppBarThemeData(),
      cardTheme: cardTheme ?? const CardThemeData(),
      listTileTheme: listTileTheme ?? const ListTileThemeData(),
      dividerTheme: dividerTheme ?? const DividerThemeData(),
      floatingActionButtonTheme:
          floatingActionButtonTheme ?? const FloatingActionButtonThemeData(),
      filledButtonTheme: filledButtonTheme ?? const FilledButtonThemeData(),
      elevatedButtonTheme:
          elevatedButtonTheme ?? const ElevatedButtonThemeData(),
      outlinedButtonTheme:
          outlinedButtonTheme ?? const OutlinedButtonThemeData(),
      textButtonTheme: textButtonTheme ?? const TextButtonThemeData(),
      iconButtonTheme: iconButtonTheme ?? const IconButtonThemeData(),
      inputDecorationTheme:
          inputDecorationTheme ?? const InputDecorationThemeData(),
      checkboxTheme: checkboxTheme ?? const CheckboxThemeData(),
      switchTheme: switchTheme ?? const SwitchThemeData(),
      extensions: _extensionMap(extensions),
    );
  }

  /// The Material 3 baseline theme, light.
  factory ThemeData.light() => ThemeData();

  /// The Material 3 baseline theme, dark.
  factory ThemeData.dark() => ThemeData(brightness: Brightness.dark);

  const ThemeData._({
    required this.colorScheme,
    required this.textTheme,
    required this.scaffoldBackgroundColor,
    required this.canvasColor,
    required this.iconTheme,
    required this.appBarTheme,
    required this.cardTheme,
    required this.listTileTheme,
    required this.dividerTheme,
    required this.floatingActionButtonTheme,
    required this.filledButtonTheme,
    required this.elevatedButtonTheme,
    required this.outlinedButtonTheme,
    required this.textButtonTheme,
    required this.iconButtonTheme,
    required this.inputDecorationTheme,
    required this.checkboxTheme,
    required this.switchTheme,
    this.extensions = const {},
  });

  static Map<Object, ThemeExtension<dynamic>> _extensionMap(
    Iterable<ThemeExtension<dynamic>>? extensions,
  ) => Map.unmodifiable({
    for (final extension in extensions ?? const <ThemeExtension<dynamic>>[])
      extension.type: extension,
  });

  /// The default theme, used when no [Theme] is above.
  factory ThemeData.fallback() => _fallback;

  static final _fallback = ThemeData();

  /// The colors.
  final ColorScheme colorScheme;

  /// The type scale.
  final TextTheme textTheme;

  /// The background of the scaffolds.
  final Color scaffoldBackgroundColor;

  /// The default color of a `Material`.
  final Color canvasColor;

  /// The default color and size of the icons.
  final IconThemeData iconTheme;

  /// The defaults of the app bars.
  final AppBarThemeData appBarTheme;

  /// The defaults of the cards.
  final CardThemeData cardTheme;

  /// The defaults of the list tiles.
  final ListTileThemeData listTileTheme;

  /// The defaults of the dividers.
  final DividerThemeData dividerTheme;

  /// The defaults of the floating action buttons.
  final FloatingActionButtonThemeData floatingActionButtonTheme;

  /// The style of the filled buttons.
  final FilledButtonThemeData filledButtonTheme;

  /// The style of the elevated buttons.
  final ElevatedButtonThemeData elevatedButtonTheme;

  /// The style of the outlined buttons.
  final OutlinedButtonThemeData outlinedButtonTheme;

  /// The style of the text buttons.
  final TextButtonThemeData textButtonTheme;

  /// The style of the icon buttons.
  final IconButtonThemeData iconButtonTheme;

  /// The defaults of the decorations of the text fields.
  final InputDecorationThemeData inputDecorationTheme;

  /// The colors and shape of the checkboxes.
  final CheckboxThemeData checkboxTheme;

  /// The colors of the switches.
  final SwitchThemeData switchTheme;

  /// The app's own values of this theme, by their type: see
  /// [ThemeExtension] and [extension].
  final Map<Object, ThemeExtension<dynamic>> extensions;

  /// The extension of type [T], null if the theme has none:
  /// `Theme.of(context).extension<MyColors>()`.
  T? extension<T>() => extensions[T] as T?;

  /// Light or dark, from [colorScheme].
  Brightness get brightness => colorScheme.brightness;

  /// A copy of this theme with the given fields replaced.
  ThemeData copyWith({
    ColorScheme? colorScheme,
    TextTheme? textTheme,
    Color? scaffoldBackgroundColor,
    Color? canvasColor,
    IconThemeData? iconTheme,
    AppBarThemeData? appBarTheme,
    CardThemeData? cardTheme,
    ListTileThemeData? listTileTheme,
    DividerThemeData? dividerTheme,
    FloatingActionButtonThemeData? floatingActionButtonTheme,
    FilledButtonThemeData? filledButtonTheme,
    ElevatedButtonThemeData? elevatedButtonTheme,
    OutlinedButtonThemeData? outlinedButtonTheme,
    TextButtonThemeData? textButtonTheme,
    IconButtonThemeData? iconButtonTheme,
    InputDecorationThemeData? inputDecorationTheme,
    CheckboxThemeData? checkboxTheme,
    SwitchThemeData? switchTheme,
    Iterable<ThemeExtension<dynamic>>? extensions,
  }) => ThemeData._(
    colorScheme: colorScheme ?? this.colorScheme,
    textTheme: textTheme ?? this.textTheme,
    scaffoldBackgroundColor:
        scaffoldBackgroundColor ?? this.scaffoldBackgroundColor,
    canvasColor: canvasColor ?? this.canvasColor,
    iconTheme: iconTheme ?? this.iconTheme,
    appBarTheme: appBarTheme ?? this.appBarTheme,
    cardTheme: cardTheme ?? this.cardTheme,
    listTileTheme: listTileTheme ?? this.listTileTheme,
    dividerTheme: dividerTheme ?? this.dividerTheme,
    floatingActionButtonTheme:
        floatingActionButtonTheme ?? this.floatingActionButtonTheme,
    filledButtonTheme: filledButtonTheme ?? this.filledButtonTheme,
    elevatedButtonTheme: elevatedButtonTheme ?? this.elevatedButtonTheme,
    outlinedButtonTheme: outlinedButtonTheme ?? this.outlinedButtonTheme,
    textButtonTheme: textButtonTheme ?? this.textButtonTheme,
    iconButtonTheme: iconButtonTheme ?? this.iconButtonTheme,
    inputDecorationTheme: inputDecorationTheme ?? this.inputDecorationTheme,
    checkboxTheme: checkboxTheme ?? this.checkboxTheme,
    switchTheme: switchTheme ?? this.switchTheme,
    extensions: extensions == null
        ? this.extensions
        : _extensionMap(extensions),
  );

  @override
  bool operator ==(Object other) {
    if (other is! ThemeData ||
        other.colorScheme != colorScheme ||
        other.textTheme != textTheme ||
        other.scaffoldBackgroundColor != scaffoldBackgroundColor ||
        other.canvasColor != canvasColor ||
        other.iconTheme != iconTheme ||
        other.appBarTheme != appBarTheme ||
        other.cardTheme != cardTheme ||
        other.listTileTheme != listTileTheme ||
        other.dividerTheme != dividerTheme ||
        other.floatingActionButtonTheme != floatingActionButtonTheme ||
        other.filledButtonTheme != filledButtonTheme ||
        other.elevatedButtonTheme != elevatedButtonTheme ||
        other.outlinedButtonTheme != outlinedButtonTheme ||
        other.textButtonTheme != textButtonTheme ||
        other.iconButtonTheme != iconButtonTheme ||
        other.inputDecorationTheme != inputDecorationTheme ||
        other.checkboxTheme != checkboxTheme ||
        other.switchTheme != switchTheme ||
        other.extensions.length != extensions.length) {
      return false;
    }
    for (final MapEntry(:key, :value) in extensions.entries) {
      if (other.extensions[key] != value) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    colorScheme,
    textTheme,
    scaffoldBackgroundColor,
    canvasColor,
    iconTheme,
    appBarTheme,
    cardTheme,
    listTileTheme,
    dividerTheme,
    floatingActionButtonTheme,
    filledButtonTheme,
    elevatedButtonTheme,
    outlinedButtonTheme,
    textButtonTheme,
    iconButtonTheme,
    inputDecorationTheme,
    checkboxTheme,
    switchTheme,
    Object.hashAllUnordered(extensions.values),
  );
}

/// The app's own values of a theme (a palette, spacings, its tokens), next
/// to its colors and type scale, as a Flutter `ThemeExtension`: given in
/// `ThemeData(extensions: [...])`, read with
/// `Theme.of(context).extension<T>()`. Its light and dark values are two
/// instances, in the theme and the dark theme of the app.
abstract class ThemeExtension<T extends ThemeExtension<T>> {
  /// Const constructor for subclasses.
  const ThemeExtension();

  /// Its key in [ThemeData.extensions]: [T].
  Object get type => T;

  /// A copy with the given fields replaced (each subclass has its own).
  ThemeExtension<T> copyWith();

  /// The values between this extension and [other] at [t] (0 to 1): a
  /// theme change animated (Flutter's `AnimatedTheme`).
  ThemeExtension<T> lerp(covariant ThemeExtension<T>? other, double t);
}

/// Which theme of a `MaterialApp` is used, as Flutter's `ThemeMode`.
enum ThemeMode {
  /// The one of the platform's brightness (the device, the browser).
  system,

  /// The theme.
  light,

  /// The dark theme.
  dark,
}

/// Applies a [ThemeData] to the widgets below, found with [Theme.of].
class Theme extends StatelessWidget {
  /// Applies [data] to [child].
  const Theme({super.key, required this.data, required this.child});

  /// The theme of the subtree.
  final ThemeData data;

  /// The widget below this widget in the tree.
  final Widget child;

  /// The theme of the nearest [Theme] above [context], or
  /// [ThemeData.fallback].
  static ThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InheritedTheme>()?.data ??
      ThemeData.fallback();

  @override
  Widget build(BuildContext context) =>
      _InheritedTheme(data: data, child: child);
}

class _InheritedTheme extends InheritedWidget {
  const _InheritedTheme({required this.data, required super.child});

  final ThemeData data;

  @override
  bool updateShouldNotify(_InheritedTheme oldWidget) => data != oldWidget.data;
}
