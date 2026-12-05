import 'dart:math';

import 'package:funi_demo_fonts/funi_demo_fonts.dart';
import 'package:funi_ui/funi_ui_material.dart';

/// The colors of Sylvora, a theme extension (as a festenao_theme palette):
/// [SylvoraPalette.light], forest greens and a sun yellow on white, and
/// [SylvoraPalette.dark]. Read with `context.palette`.
class SylvoraPalette extends ThemeExtension<SylvoraPalette> {
  /// Creates a palette.
  const SylvoraPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryStrong,
    required this.primarySoft,
    required this.outline,
    required this.bar,
    required this.barBorder,
    required this.onBar,
    required this.highlight,
    required this.onHighlight,
    required this.text,
    required this.textSoft,
    required this.muted,
    required this.subtle,
    required this.line,
    required this.lineStrong,
    required this.background,
    required this.surface,
    required this.neutral,
    required this.chip,
    required this.chipText,
    required this.placeholder,
    required this.warmSoft,
    required this.onWarmSoft,
    required this.info,
    required this.infoLine,
    required this.onInfo,
    required this.heroStart,
    required this.heroMiddle,
    required this.heroEnd,
    required this.shadow,
  });

  /// The light palette, the one of the original site.
  static const light = SylvoraPalette(
    primary: Color(0xFF1F7A4D),
    onPrimary: Color(0xFFFFFFFF),
    primaryStrong: Color(0xFF155C39),
    primarySoft: Color(0xFFEAF6EE),
    outline: Color(0xFFA9D3B9),
    bar: Color(0xFF1F7A4D),
    barBorder: Color(0xFF155C39),
    onBar: Color(0xFFFFFFFF),
    highlight: Color(0xFFFFEA28),
    onHighlight: Color(0xFF2B2721),
    text: Color(0xFF20222A),
    textSoft: Color(0xFF494D57),
    muted: Color(0xFF686C76),
    subtle: Color(0xFF6C7078),
    line: Color(0xFFE7E8ED),
    lineStrong: Color(0xFFD9DBE1),
    background: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    neutral: Color(0xFFEFF0F4),
    chip: Color(0xFFF1F1F4),
    chipText: Color(0xFF545964),
    placeholder: Color(0xFFF3F4F6),
    warmSoft: Color(0xFFFFFBE2),
    onWarmSoft: Color(0xFF5C4D21),
    info: Color(0xFFF0F5FA),
    infoLine: Color(0xFFD9E8F6),
    onInfo: Color(0xFF344F6B),
    heroStart: Color(0xFF1B7147),
    heroMiddle: Color(0xFF2A8F5B),
    heroEnd: Color(0xFF145A37),
    shadow: Color(0x0E191417),
  );

  /// The dark palette: the same greens, dimmed, on a dark green gray.
  static const dark = SylvoraPalette(
    primary: Color(0xFF6CC895),
    onPrimary: Color(0xFF0B2817),
    primaryStrong: Color(0xFFA5E3BF),
    primarySoft: Color(0xFF1F3A2B),
    outline: Color(0xFF3F7A58),
    bar: Color(0xFF143A27),
    barBorder: Color(0xFF0D2A1B),
    onBar: Color(0xFFFFFFFF),
    highlight: Color(0xFFFFEA28),
    onHighlight: Color(0xFF2B2721),
    text: Color(0xFFE4E8E5),
    textSoft: Color(0xFFC5CCC7),
    muted: Color(0xFF9CA59F),
    subtle: Color(0xFFA3ABA6),
    line: Color(0xFF2C3530),
    lineStrong: Color(0xFF3A443E),
    background: Color(0xFF101512),
    surface: Color(0xFF1A211D),
    neutral: Color(0xFF2A312D),
    chip: Color(0xFF262D29),
    chipText: Color(0xFFB8C0BB),
    placeholder: Color(0xFF232A26),
    warmSoft: Color(0xFF3A3420),
    onWarmSoft: Color(0xFFF0DE9A),
    info: Color(0xFF17212B),
    infoLine: Color(0xFF2A3A4C),
    onInfo: Color(0xFFAFC8E2),
    heroStart: Color(0xFF14522F),
    heroMiddle: Color(0xFF1D6A43),
    heroEnd: Color(0xFF0F4027),
    shadow: Color(0x4D000000),
  );

  /// The palette of the theme of [context], [light] without one.
  static SylvoraPalette of(BuildContext context) =>
      Theme.of(context).extension<SylvoraPalette>() ?? light;

  /// The color of the place: the buttons, the icons, the links.
  final Color primary;

  /// The text on [primary].
  final Color onPrimary;

  /// The text of the green chips.
  final Color primaryStrong;

  /// The background of the green chips and icons.
  final Color primarySoft;

  /// The border of the outlined buttons.
  final Color outline;

  /// The top bar and the bottom bar.
  final Color bar;

  /// The border of the bottom bar.
  final Color barBorder;

  /// The text and the icons on [bar].
  final Color onBar;

  /// The sun yellow: the active tab, the help button.
  final Color highlight;

  /// The text on [highlight].
  final Color onHighlight;

  /// The text.
  final Color text;

  /// A softer text (the title of an empty notice).
  final Color textSoft;

  /// The secondary text.
  final Color muted;

  /// The text of the filters not selected.
  final Color subtle;

  /// The borders.
  final Color line;

  /// A stronger border (an empty notice).
  final Color lineStrong;

  /// The background of the screens.
  final Color background;

  /// The cards.
  final Color surface;

  /// The neutral buttons.
  final Color neutral;

  /// The neutral chips.
  final Color chip;

  /// The text of the neutral chips.
  final Color chipText;

  /// Where an image is missing.
  final Color placeholder;

  /// The chips of the trainings.
  final Color warmSoft;

  /// The text on [warmSoft].
  final Color onWarmSoft;

  /// An information box.
  final Color info;

  /// The border of [info].
  final Color infoLine;

  /// The text on [info].
  final Color onInfo;

  /// The help card gradient, its start.
  final Color heroStart;

  /// The help card gradient, at 68%.
  final Color heroMiddle;

  /// The help card gradient, its end.
  final Color heroEnd;

  /// The shadow of the cards.
  final Color shadow;

  @override
  SylvoraPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryStrong,
    Color? primarySoft,
    Color? outline,
    Color? bar,
    Color? barBorder,
    Color? onBar,
    Color? highlight,
    Color? onHighlight,
    Color? text,
    Color? textSoft,
    Color? muted,
    Color? subtle,
    Color? line,
    Color? lineStrong,
    Color? background,
    Color? surface,
    Color? neutral,
    Color? chip,
    Color? chipText,
    Color? placeholder,
    Color? warmSoft,
    Color? onWarmSoft,
    Color? info,
    Color? infoLine,
    Color? onInfo,
    Color? heroStart,
    Color? heroMiddle,
    Color? heroEnd,
    Color? shadow,
  }) => SylvoraPalette(
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryStrong: primaryStrong ?? this.primaryStrong,
    primarySoft: primarySoft ?? this.primarySoft,
    outline: outline ?? this.outline,
    bar: bar ?? this.bar,
    barBorder: barBorder ?? this.barBorder,
    onBar: onBar ?? this.onBar,
    highlight: highlight ?? this.highlight,
    onHighlight: onHighlight ?? this.onHighlight,
    text: text ?? this.text,
    textSoft: textSoft ?? this.textSoft,
    muted: muted ?? this.muted,
    subtle: subtle ?? this.subtle,
    line: line ?? this.line,
    lineStrong: lineStrong ?? this.lineStrong,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    neutral: neutral ?? this.neutral,
    chip: chip ?? this.chip,
    chipText: chipText ?? this.chipText,
    placeholder: placeholder ?? this.placeholder,
    warmSoft: warmSoft ?? this.warmSoft,
    onWarmSoft: onWarmSoft ?? this.onWarmSoft,
    info: info ?? this.info,
    infoLine: infoLine ?? this.infoLine,
    onInfo: onInfo ?? this.onInfo,
    heroStart: heroStart ?? this.heroStart,
    heroMiddle: heroMiddle ?? this.heroMiddle,
    heroEnd: heroEnd ?? this.heroEnd,
    shadow: shadow ?? this.shadow,
  );

  @override
  SylvoraPalette lerp(SylvoraPalette? other, double t) {
    if (other == null) {
      return this;
    }
    return SylvoraPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryStrong: Color.lerp(primaryStrong, other.primaryStrong, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      bar: Color.lerp(bar, other.bar, t)!,
      barBorder: Color.lerp(barBorder, other.barBorder, t)!,
      onBar: Color.lerp(onBar, other.onBar, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      onHighlight: Color.lerp(onHighlight, other.onHighlight, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSoft: Color.lerp(textSoft, other.textSoft, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      chipText: Color.lerp(chipText, other.chipText, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
      warmSoft: Color.lerp(warmSoft, other.warmSoft, t)!,
      onWarmSoft: Color.lerp(onWarmSoft, other.onWarmSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoLine: Color.lerp(infoLine, other.infoLine, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroMiddle: Color.lerp(heroMiddle, other.heroMiddle, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }

  List<Color> get _colors => [
    primary,
    onPrimary,
    primaryStrong,
    primarySoft,
    outline,
    bar,
    barBorder,
    onBar,
    highlight,
    onHighlight,
    text,
    textSoft,
    muted,
    subtle,
    line,
    lineStrong,
    background,
    surface,
    neutral,
    chip,
    chipText,
    placeholder,
    warmSoft,
    onWarmSoft,
    info,
    infoLine,
    onInfo,
    heroStart,
    heroMiddle,
    heroEnd,
    shadow,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! SylvoraPalette) {
      return false;
    }
    final colors = _colors;
    final others = other._colors;
    for (var i = 0; i < colors.length; i++) {
      if (colors[i] != others[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_colors);
}

/// The fonts of Sylvora (`MaterialApp.fonts`): Poppins, with its italic
/// (the news).
const sylvoraFonts = <FontAsset>[...poppinsFonts, poppinsItalicFont];

/// The theme of Sylvora: Material colors from its green and its palette,
/// in Poppins.
final sylvoraTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: SylvoraPalette.light.primary),
  fontFamily: poppinsFontFamily,
  extensions: const [SylvoraPalette.light],
);

/// The dark theme of Sylvora.
final sylvoraDarkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: SylvoraPalette.light.primary,
    brightness: Brightness.dark,
  ),
  fontFamily: poppinsFontFamily,
  extensions: const [SylvoraPalette.dark],
);

/// The shadow of the cards (in css: `0 10px 36px rgba(25,20,23,.055)`, a
/// css blur of 36 being a Flutter blur radius of 30).
List<BoxShadow> sylvoraShadow(SylvoraPalette palette) => [
  BoxShadow(color: palette.shadow, offset: const Offset(0, 10), blurRadius: 30),
];

/// The text styles of a palette (1rem = 16px; the `h1`, `h2`, `h3` have a
/// line height of 1.2 and a letter spacing of -.03em): `context.texts`.
class SylvoraText {
  /// The styles of [palette].
  const SylvoraText(this.palette);

  /// Their colors.
  final SylvoraPalette palette;

  /// `h1` on a phone (1.55rem).
  TextStyle get h1 => TextStyle(
    fontSize: 24.8,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.74,
    color: palette.text,
  );

  /// `.section-head h2` (1.12rem).
  TextStyle get sectionTitle => TextStyle(
    fontSize: 17.9,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.54,
    color: palette.text,
  );

  /// `.news-card h3` (.98rem).
  TextStyle get cardTitle => TextStyle(
    fontSize: 15.7,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.47,
    color: palette.text,
  );

  /// The body text (`line-height: 1.45`).
  TextStyle get body =>
      TextStyle(fontSize: 16, height: 1.45, color: palette.text);

  /// A secondary text of [fontSize].
  TextStyle muted(double fontSize) => TextStyle(
    fontSize: fontSize,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: palette.muted,
  );
}

/// The palette and the text styles of the theme of a context.
extension SylvoraStyleContext on BuildContext {
  /// The palette of the theme.
  SylvoraPalette get palette => SylvoraPalette.of(this);

  /// The text styles of [palette].
  SylvoraText get texts => SylvoraText(palette);
}

/// From this window width, the drawer replaces the bottom bar (the
/// expanded window class of Material).
const sylvoraWideWidth = 840.0;

/// The width of the drawer.
const sylvoraDrawerWidth = 280.0;

/// The widest the content of a screen gets: centered beyond.
const sylvoraContentMaxWidth = 920.0;

/// The padding of the list of a screen: 16 on the sides, more on a wide
/// window to center [sylvoraContentMaxWidth] (the list keeps the whole
/// width: its scroll bar at the edge, the wheel anywhere).
EdgeInsets sylvoraListPadding(
  BuildContext context, {
  required double top,
  double bottom = 0,
}) {
  final width = MediaQuery.maybeSizeOf(context)?.width ?? 0;
  final body = width >= sylvoraWideWidth ? width - sylvoraDrawerWidth : width;
  final side = max(16.0, (body - sylvoraContentMaxWidth) / 2);
  return EdgeInsets.fromLTRB(side, top, side, bottom);
}
