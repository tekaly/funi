import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/responsive.dart';
import 'package:test/test.dart';

/// An app's own tokens, as festenao_theme's.
class _Tokens extends ThemeExtension<_Tokens> {
  const _Tokens(this.accent);

  final Color accent;

  @override
  _Tokens copyWith({Color? accent}) => _Tokens(accent ?? this.accent);

  @override
  _Tokens lerp(_Tokens? other, double t) =>
      t < 0.5 || other == null ? this : other;

  @override
  bool operator ==(Object other) => other is _Tokens && other.accent == accent;

  @override
  int get hashCode => accent.hashCode;
}

class _Other extends ThemeExtension<_Other> {
  const _Other();

  @override
  _Other copyWith() => this;

  @override
  _Other lerp(_Other? other, double t) => this;
}

void main() {
  test('theme extensions', () {
    const tokens = _Tokens(Color(0xFF00897B));
    final theme = ThemeData(extensions: const [tokens]);
    expect(theme.extension<_Tokens>(), tokens);
    expect(theme.extension<_Other>(), isNull);
    expect(theme.extensions.keys, [_Tokens]);
    // Equal values, equal themes.
    expect(ThemeData(extensions: const [_Tokens(Color(0xFF00897B))]), theme);
    expect(
      ThemeData(extensions: const [_Tokens(Color(0xFF000000))]) == theme,
      isFalse,
    );
    expect(ThemeData() == theme, isFalse);
    final both = theme.copyWith(extensions: const [tokens, _Other()]);
    expect(both.extension<_Other>(), isNotNull);
    expect(both.extension<_Tokens>(), tokens);
    // copyWith without extensions keeps them.
    expect(
      theme.copyWith(textTheme: const TextTheme()).extension<_Tokens>(),
      tokens,
    );
    expect(tokens.type, _Tokens);
    expect(ThemeData.dark().brightness, Brightness.dark);
  });

  test('the theme of an app, light or dark', () {
    final light = ThemeData.light();
    final dark = ThemeData.dark();
    MaterialApp app(ThemeMode mode, {bool withDark = true}) => MaterialApp(
      theme: light,
      darkTheme: withDark ? dark : null,
      themeMode: mode,
    );
    expect(app(ThemeMode.system).themeFor(Brightness.light), light);
    expect(app(ThemeMode.system).themeFor(Brightness.dark), dark);
    expect(app(ThemeMode.light).themeFor(Brightness.dark), light);
    expect(app(ThemeMode.dark).themeFor(Brightness.light), dark);
    // No dark theme: the theme in every mode.
    expect(
      app(ThemeMode.dark, withDark: false).themeFor(Brightness.dark),
      light,
    );
    expect(const MaterialApp().themeFor(Brightness.dark), ThemeData.fallback());
  });

  test('colors: alpha, luminance, blending (as Flutter)', () {
    const accent = Color(0xFF3157D5);
    final soft = accent.withValues(alpha: 0.12);
    expect(soft, const Color(0x1F3157D5));
    expect(accent.withValues(red: 1), const Color(0xFFFF57D5));
    // festenao's primary container: the soft accent over the white card.
    expect(
      Color.alphaBlend(soft, const Color(0xFFFFFFFF)),
      const Color(0xFFE6EBFA),
    );
    expect(Color.alphaBlend(accent, const Color(0xFF000000)), accent);
    expect(const Color(0xFFFFFFFF).computeLuminance(), 1);
    expect(const Color(0xFF000000).computeLuminance(), 0);
    expect(const Color(0xFF808080).computeLuminance(), closeTo(0.2158, 1e-3));
  });

  test('scheme variants: their own palette, every role', () {
    const seed = Color(0xFF1565C0);
    final schemes = {
      for (final variant in DynamicSchemeVariant.values)
        variant: ColorScheme.fromSeed(
          seedColor: seed,
          dynamicSchemeVariant: variant,
        ),
    };
    expect(
      schemes.values.map((scheme) => scheme.primary).toSet().length,
      greaterThan(5),
    );
    final monochrome = schemes[DynamicSchemeVariant.monochrome]!;
    expect(monochrome.dynamicSchemeVariant, DynamicSchemeVariant.monochrome);
    // Monochrome: greys.
    expect(monochrome.primary.red, monochrome.primary.green);
    expect(monochrome.primary.green, monochrome.primary.blue);
    // The surface containers, from the lowest to the highest (light).
    final scheme = schemes[DynamicSchemeVariant.tonalSpot]!;
    final containers = [
      scheme.surfaceContainerLowest,
      scheme.surfaceContainerLow,
      scheme.surfaceContainer,
      scheme.surfaceContainerHigh,
      scheme.surfaceContainerHighest,
    ].map((color) => color.computeLuminance()).toList();
    expect(containers, [...containers]..sort((a, b) => b.compareTo(a)));
    expect(containers.toSet(), hasLength(5));
    expect(scheme.surfaceDim, isNot(scheme.surface));
    expect(scheme.errorContainer, isNot(scheme.error));
    // Without the newer roles: the closest one.
    final plain = ColorScheme(
      brightness: Brightness.light,
      primary: scheme.primary,
      onPrimary: scheme.onPrimary,
      primaryContainer: scheme.primaryContainer,
      onPrimaryContainer: scheme.onPrimaryContainer,
      secondary: scheme.secondary,
      onSecondary: scheme.onSecondary,
      secondaryContainer: scheme.secondaryContainer,
      onSecondaryContainer: scheme.onSecondaryContainer,
      tertiary: scheme.tertiary,
      onTertiary: scheme.onTertiary,
      error: scheme.error,
      onError: scheme.onError,
      surface: scheme.surface,
      onSurface: scheme.onSurface,
      onSurfaceVariant: scheme.onSurfaceVariant,
      surfaceContainerLow: scheme.surfaceContainerLow,
      surfaceContainerHighest: scheme.surfaceContainerHighest,
      outline: scheme.outline,
      outlineVariant: scheme.outlineVariant,
      shadow: scheme.shadow,
      inverseSurface: scheme.inverseSurface,
      onInverseSurface: scheme.onInverseSurface,
      inversePrimary: scheme.inversePrimary,
    );
    expect(plain.surfaceContainer, scheme.surface);
    expect(plain.errorContainer, scheme.error);
    expect(plain.surfaceTint, scheme.primary);
  });

  test('text theme: a family and the colors applied', () {
    const body = Color(0xFF111111);
    const display = Color(0xFF222222);
    final text = const TextTheme().apply(
      fontFamily: 'Poppins',
      bodyColor: body,
      displayColor: display,
    );
    for (final style in text.styles) {
      expect(style.fontFamily, 'Poppins');
    }
    expect(text.displayLarge.color, display);
    expect(text.headlineSmall.color, display);
    expect(text.titleLarge.color, body);
    expect(text.bodyMedium.color, body);
    expect(text.labelSmall.color, body);
    final copy = text.copyWith(bodyMedium: const TextStyle(fontSize: 20));
    expect(copy.bodyMedium.fontSize, 20);
    expect(copy.bodyLarge, text.bodyLarge);
  });

  test('theme data: its surfaces and component themes', () {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4));
    final plain = ThemeData(colorScheme: scheme);
    expect(plain.scaffoldBackgroundColor, scheme.surface);
    expect(plain.canvasColor, scheme.surface);
    expect(plain.iconTheme, const IconThemeData());
    expect(plain.appBarTheme, const AppBarThemeData());
    expect(plain.cardTheme, const CardThemeData());
    expect(plain.listTileTheme, const ListTileThemeData());
    expect(plain.dividerTheme, const DividerThemeData());
    expect(
      plain.floatingActionButtonTheme,
      const FloatingActionButtonThemeData(),
    );
    const card = CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    );
    ThemeData themed() => plain.copyWith(
      cardTheme: card,
      scaffoldBackgroundColor: const Color(0xFFF3F4F6),
      iconTheme: const IconThemeData(size: 22),
    );
    expect(themed().cardTheme, card);
    expect(themed().canvasColor, scheme.surface);
    expect(themed(), themed());
    expect(themed().hashCode, themed().hashCode);
    expect(themed(), isNot(plain));
    expect(
      ThemeData(
        colorScheme: scheme,
        fontFamily: 'Poppins',
      ).textTheme.bodySmall.fontFamily,
      'Poppins',
    );
  });

  test('value notifier', () {
    final notifier = ValueNotifier(ThemeMode.system);
    var notified = 0;
    void listener() => notified++;
    notifier.addListener(listener);
    notifier.value = ThemeMode.dark;
    notifier.value = ThemeMode.dark;
    expect(notified, 1);
    expect(notifier.value, ThemeMode.dark);
    notifier.removeListener(listener);
    notifier.value = ThemeMode.light;
    expect(notified, 1);
  });
  test('responsiveGridColumns: css grid auto-fill', () {
    int columns(double width) =>
        responsiveGridColumns(width, minItemWidth: 300, spacing: 16);
    expect(columns(1032), 3);
    // Three items and their two gaps, just.
    expect(columns(932), 3);
    expect(columns(931.9), 2);
    expect(columns(720), 2);
    expect(columns(342), 1);
    expect(columns(100), 1);
    expect(columns(double.infinity), greaterThan(1000));
  });
  test('responsiveRowRuns: css flex-wrap', () {
    List<List<double>> runs(double width) => responsiveRowRuns(
      width,
      minWidths: [200, 300, 150],
      flexes: [1, 2, 1],
      spacing: 10,
    );
    // All three: 30px left, shared 1:2:1.
    expect(runs(700), [
      [207.5, 315, 157.5],
    ]);
    // Their minimums and two gaps, just.
    expect(runs(670), [
      [200, 300, 150],
    ]);
    // The third on a run of its own, as wide as the row.
    expect(runs(600), [
      [230, 360],
      [600],
    ]);
    // One a run, the second shrunk to the row.
    expect(runs(250), [
      [250],
      [250],
      [250],
    ]);
    expect(runs(double.infinity), [
      [200, 300, 150],
    ]);
    expect(runs(100).length, 3);
  });
}
