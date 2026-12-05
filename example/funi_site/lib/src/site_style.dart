import 'package:funi_ui/funi_ui_material.dart';

/// The seed of the colors of the site: a blue, Flutter's side of the
/// wordmark.
const siteSeedColor = Color(0xFF3157D5);

/// The theme of the site: Material 3 from [siteSeedColor], light, in the
/// font of the platform (Roboto).
final siteTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: siteSeedColor),
);

/// The font of the code: the monospace one of the platform.
const siteCodeFontFamily = 'monospace';

/// The orange of html (jaspr) next to the blue of Flutter (the primary): the
/// two dots of the wordmark, of the steps and of the demo links. Not text:
/// 4.4 to 1 on the cards, 3 needed.
const siteHtmlOrange = Color(0xFFE4572E);

/// The colors and the type scale of the page, from the color scheme of
/// the theme.
class SiteStyle {
  SiteStyle._(this.scheme);

  /// The style of the theme of [context].
  factory SiteStyle.of(BuildContext context) =>
      SiteStyle._(Theme.of(context).colorScheme);

  /// The color scheme.
  final ColorScheme scheme;

  /// The page.
  Color get paper => scheme.surface;

  /// The cards.
  Color get card => scheme.surfaceContainerLowest;

  /// The code chips.
  Color get sunk => scheme.surfaceContainerHigh;

  /// The borders.
  Color get line => scheme.outlineVariant;

  /// The text.
  Color get ink => scheme.onSurface;

  /// The secondary text.
  Color get ink2 => scheme.onSurfaceVariant;

  /// Flutter: the primary.
  Color get flutterBlue => scheme.primary;

  /// The text on it.
  Color get onFlutterBlue => scheme.onPrimary;

  /// html.
  Color get htmlOrange => siteHtmlOrange;

  TextStyle _text(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    double letterSpacing = 0,
    Color? color,
  }) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: letterSpacing,
    color: color ?? ink,
  );

  /// The letters of the wordmark ([size]): bold, the line box ending on
  /// the baseline (a height of 0.7), so the dots sit above the `ı`.
  TextStyle wordmark(double size) => _text(
    size,
    weight: FontWeight.w700,
    height: 0.7,
    letterSpacing: -0.03 * size,
  );

  /// The heading of the page.
  TextStyle get h1 =>
      _text(40, weight: FontWeight.w700, height: 1.15, letterSpacing: -0.8);

  /// A section heading.
  TextStyle get h2 =>
      _text(28, weight: FontWeight.w700, height: 1.2, letterSpacing: -0.4);

  /// A card or a question.
  TextStyle get h3 => _text(18, weight: FontWeight.w600, height: 1.35);

  /// The text of the hero.
  TextStyle get lead => _text(18, height: 1.6, color: ink2);

  /// The text.
  TextStyle get body => _text(16, height: 1.6, color: ink2);

  /// Small text: the footer, notes.
  TextStyle get small => _text(14, height: 1.5, color: ink2);

  /// A link, a button.
  TextStyle get label => _text(16, weight: FontWeight.w600, height: 1.4);

  /// Code.
  TextStyle get code => TextStyle(
    fontFamily: siteCodeFontFamily,
    fontSize: 13,
    height: 1.6,
    color: ink,
  );
}
