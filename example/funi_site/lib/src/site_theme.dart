import 'package:funi_ui/funi_ui_material.dart';

import 'site_fonts.dart';

/// The colors of the site, read from the theme (`SiteTokens.of(context)`):
/// paper and ink, one accent. The neutral look of festenao_theme
/// (`tekaly/festenao`, `packages_flutter/festenao_theme`), light: its
/// paper, its cards, its lines, its blue.
class SiteTokens extends ThemeExtension<SiteTokens> {
  /// Creates the tokens.
  const SiteTokens({
    required this.paper,
    required this.card,
    required this.sunk,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.ink2,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.accentText,
    required this.ok,
    required this.bad,
    this.cardRadius = 16,
  });

  /// The light tokens: the ones of the site.
  static const light = SiteTokens(
    paper: Color(0xFFF3F4F6),
    card: Color(0xFFFFFFFF),
    sunk: Color(0xFFECEEF1),
    line: Color(0xFFE1E3E8),
    lineStrong: Color(0xFFC9CDD4),
    ink: Color(0xFF16181D),
    ink2: Color(0xFF4E535E),
    accent: Color(0xFF3157D5),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x1F3157D5),
    accentText: Color(0xFF2747B8),
    ok: Color(0xFF1C7C45),
    bad: Color(0xFFC2302D),
  );

  /// The tokens of the theme of [context], [light] without any.
  static SiteTokens of(BuildContext context) =>
      Theme.of(context).extension<SiteTokens>() ?? light;

  /// The page.
  final Color paper;

  /// The cards, raised on the paper.
  final Color card;

  /// What is sunk in a card or the paper: the code chips.
  final Color sunk;

  /// The borders and the dividers.
  final Color line;

  /// The borders of what is typed in or pressed.
  final Color lineStrong;

  /// The text.
  final Color ink;

  /// The secondary text.
  final Color ink2;

  /// The accent: the action, the selection (Flutter's dot of the wordmark).
  final Color accent;

  /// The text on [accent].
  final Color onAccent;

  /// [accent] as a wash (translucent): a selected row.
  final Color accentSoft;

  /// [accent] as text on the paper or a card.
  final Color accentText;

  /// A success.
  final Color ok;

  /// An error.
  final Color bad;

  /// The corners of the cards.
  final double cardRadius;

  /// [color] as a wash (translucent), as [accentSoft] is of [accent].
  Color soft(Color color) => color.withAlpha(accentSoft.alpha);

  @override
  SiteTokens copyWith({
    Color? paper,
    Color? card,
    Color? sunk,
    Color? line,
    Color? lineStrong,
    Color? ink,
    Color? ink2,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? accentText,
    Color? ok,
    Color? bad,
    double? cardRadius,
  }) => SiteTokens(
    paper: paper ?? this.paper,
    card: card ?? this.card,
    sunk: sunk ?? this.sunk,
    line: line ?? this.line,
    lineStrong: lineStrong ?? this.lineStrong,
    ink: ink ?? this.ink,
    ink2: ink2 ?? this.ink2,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentSoft: accentSoft ?? this.accentSoft,
    accentText: accentText ?? this.accentText,
    ok: ok ?? this.ok,
    bad: bad ?? this.bad,
    cardRadius: cardRadius ?? this.cardRadius,
  );

  @override
  SiteTokens lerp(SiteTokens? other, double t) {
    if (other == null) {
      return this;
    }
    return SiteTokens(
      paper: Color.lerp(paper, other.paper, t)!,
      card: Color.lerp(card, other.card, t)!,
      sunk: Color.lerp(sunk, other.sunk, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      bad: Color.lerp(bad, other.bad, t)!,
      cardRadius: t < 0.5 ? cardRadius : other.cardRadius,
    );
  }
}

/// The theme of [tokens]: the paper and ink surfaces, the accent for the
/// action and the selection, Material 3's type scale in Poppins, the
/// component themes of the widgets of the site (app bar, card, list tile,
/// divider, icons), the tokens as an extension.
///
/// The way festenao_theme builds its `ThemeData` from a palette, for the
/// part funi has: a funi app on this theme sits next to a Flutter app on
/// festenao_theme.
ThemeData siteThemeData(SiteTokens tokens) {
  final t = tokens;
  final scheme = ColorScheme(
    brightness: Brightness.light,
    primary: t.accent,
    onPrimary: t.onAccent,
    primaryContainer: Color.alphaBlend(t.accentSoft, t.card),
    onPrimaryContainer: t.accentText,
    secondary: t.accent,
    onSecondary: t.onAccent,
    secondaryContainer: Color.alphaBlend(t.accentSoft, t.card),
    onSecondaryContainer: t.ink,
    tertiary: t.ok,
    onTertiary: _onColor(t.ok),
    tertiaryContainer: Color.alphaBlend(t.soft(t.ok), t.card),
    onTertiaryContainer: t.ink,
    error: t.bad,
    onError: _onColor(t.bad),
    errorContainer: Color.alphaBlend(t.soft(t.bad), t.card),
    onErrorContainer: t.bad,
    surface: t.card,
    onSurface: t.ink,
    surfaceDim: t.paper,
    surfaceBright: t.card,
    surfaceContainerLowest: t.card,
    surfaceContainerLow: t.paper,
    surfaceContainer: t.paper,
    surfaceContainerHigh: t.sunk,
    surfaceContainerHighest: Color.lerp(t.sunk, t.line, 0.5)!,
    onSurfaceVariant: t.ink2,
    outline: t.lineStrong,
    outlineVariant: t.line,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: t.ink,
    onInverseSurface: t.paper,
    inversePrimary: t.accentText,
    surfaceTint: Colors.transparent,
  );

  // Flutter's Material 3 type scale, in the font and the ink.
  final base = const TextTheme().apply(
    fontFamily: sitePoppinsFontFamily,
    bodyColor: t.ink,
    displayColor: t.ink,
  );
  const heading = FontWeight.w600;
  final textTheme = base.copyWith(
    displaySmall: base.displaySmall.copyWith(
      fontSize: 36,
      fontWeight: heading,
      letterSpacing: -0.5,
    ),
    headlineMedium: base.headlineMedium.copyWith(
      fontWeight: heading,
      letterSpacing: -0.3,
    ),
    headlineSmall: base.headlineSmall.copyWith(
      fontSize: 24,
      fontWeight: heading,
      letterSpacing: -0.3,
    ),
    titleLarge: base.titleLarge.copyWith(
      fontSize: 18,
      fontWeight: heading,
      letterSpacing: -0.1,
    ),
    titleMedium: base.titleMedium.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: base.titleSmall.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: base.bodyLarge.copyWith(fontSize: 16, letterSpacing: 0),
    bodyMedium: base.bodyMedium.copyWith(fontSize: 14, letterSpacing: 0),
    bodySmall: base.bodySmall.copyWith(fontSize: 12.5, color: t.ink2),
    labelLarge: base.labelLarge.copyWith(fontWeight: FontWeight.w600),
    labelMedium: base.labelMedium.copyWith(color: t.ink2),
    labelSmall: base.labelSmall.copyWith(color: t.ink2),
  );

  return ThemeData(
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: t.paper,
    canvasColor: t.paper,
    iconTheme: IconThemeData(color: t.ink2, size: 22),
    appBarTheme: AppBarThemeData(
      backgroundColor: t.paper,
      foregroundColor: t.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: t.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.cardRadius),
        side: BorderSide(color: t.line),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: t.ink2,
      textColor: t.ink,
      titleTextStyle: textTheme.bodyLarge.copyWith(fontWeight: FontWeight.w500),
      subtitleTextStyle: textTheme.bodySmall,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      minVerticalPadding: 10,
      selectedColor: t.accentText,
      selectedTileColor: t.accentSoft,
    ),
    dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
    extensions: [t],
  );
}

/// The theme of the site: [SiteTokens.light], in Poppins.
final siteTheme = siteThemeData(SiteTokens.light);

/// Black or white, whichever reads on [color].
Color _onColor(Color color) =>
    color.computeLuminance() > 0.45 ? const Color(0xFF111111) : Colors.white;
