import 'package:funi_demo_fonts/funi_demo_fonts.dart';
import 'package:funi_ui/funi_ui_material.dart';

/// The design tokens of a preset beyond its colors: a theme extension,
/// as an app declares its own, read with
/// [PlaygroundTokens.of] (`Theme.of(context).extension<PlaygroundTokens>()`).
class PlaygroundTokens extends ThemeExtension<PlaygroundTokens> {
  /// Creates the tokens.
  const PlaygroundTokens({
    required this.radius,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
  });

  /// The tokens of a theme without any.
  static const fallback = PlaygroundTokens(
    radius: 12,
    heroStart: Color(0xFF6750A4),
    heroEnd: Color(0xFF7D5260),
    onHero: Color(0xFFFFFFFF),
  );

  /// The tokens of the theme of [context], [fallback] without any.
  static PlaygroundTokens of(BuildContext context) =>
      Theme.of(context).extension<PlaygroundTokens>() ?? fallback;

  /// The corners of the cards and the sections.
  final double radius;

  /// The start of the gradient of the home card.
  final Color heroStart;

  /// The end of the gradient of the home card.
  final Color heroEnd;

  /// The text on the home card.
  final Color onHero;

  @override
  PlaygroundTokens copyWith({
    double? radius,
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
  }) => PlaygroundTokens(
    radius: radius ?? this.radius,
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
    onHero: onHero ?? this.onHero,
  );

  @override
  PlaygroundTokens lerp(PlaygroundTokens? other, double t) {
    if (other == null) {
      return this;
    }
    return PlaygroundTokens(
      radius: radius + (other.radius - radius) * t,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlaygroundTokens &&
      other.radius == radius &&
      other.heroStart == heroStart &&
      other.heroEnd == heroEnd &&
      other.onHero == onHero;

  @override
  int get hashCode => Object.hash(radius, heroStart, heroEnd, onHero);
}

/// The fonts of the playground (`MaterialApp.fonts`): Poppins, with its
/// italics (the text page, and the weight 600 of the effects page), and
/// JetBrains Mono for the code of the markdown page: a Flutter web app has
/// no font of the system, `monospace` is its default font there (Roboto,
/// not a monospaced one).
const playgroundFonts = <FontAsset>[
  ...poppinsFonts,
  poppinsItalicFont,
  poppinsSemiBoldItalicFont,
  ...jetBrainsMonoFonts,
];

/// A theme preset: a light and a dark theme from one seed color, in
/// Poppins, each with its [PlaygroundTokens].
class PlaygroundPreset {
  /// Creates a preset.
  PlaygroundPreset(this.id, {required this.seed, required this.radius});

  /// Its key in the settings (`forest`).
  final String id;

  /// The seed of its color schemes.
  final Color seed;

  /// The corners of its cards.
  final double radius;

  /// The light theme.
  late final ThemeData light = _theme(Brightness.light);

  /// The dark theme.
  late final ThemeData dark = _theme(Brightness.dark);

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: poppinsFontFamily,
      extensions: [
        PlaygroundTokens(
          radius: radius,
          heroStart: scheme.primary,
          heroEnd: scheme.tertiary,
          onHero: scheme.onPrimary,
        ),
      ],
    );
  }
}

/// The presets of the settings, the first one by default.
final playgroundPresets = [
  PlaygroundPreset('baseline', seed: const Color(0xFF6750A4), radius: 12),
  PlaygroundPreset('forest', seed: const Color(0xFF1F7A4D), radius: 18),
  PlaygroundPreset('ocean', seed: const Color(0xFF0061A4), radius: 8),
  PlaygroundPreset('sunset', seed: const Color(0xFFE8590C), radius: 24),
  PlaygroundPreset('graphite', seed: const Color(0xFF5F6368), radius: 4),
];

/// The preset of [id], the first one when unknown.
PlaygroundPreset playgroundPreset(String? id) => playgroundPresets.firstWhere(
  (preset) => preset.id == id,
  orElse: () => playgroundPresets.first,
);

/// `#rrggbb` (`#rrggbbaa` when not opaque).
String hexOf(Color color) {
  String hex(int value) => value.toRadixString(16).padLeft(2, '0');
  final rgb = '#${hex(color.red)}${hex(color.green)}${hex(color.blue)}';
  return color.alpha == 0xff ? rgb : '$rgb${hex(color.alpha)}';
}

/// Black or white, the one readable on [color].
Color onColorFor(Color color) {
  final luminance =
      (0.299 * color.red + 0.587 * color.green + 0.114 * color.blue) / 255;
  return luminance > 0.55 ? Colors.black : Colors.white;
}
