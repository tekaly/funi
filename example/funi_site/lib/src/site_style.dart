import 'package:funi_ui/funi_ui_material.dart';

import 'site_fonts.dart';
import 'site_theme.dart';

/// The orange of html (jaspr) next to the blue of Flutter (the accent): the
/// two dots of the wordmark, of the steps and of the demo links. Not text:
/// 4.4 to 1 on the cards, 3 needed.
const siteHtmlOrange = Color(0xFFE4572E);

/// The colors and the type scale of the page, from the tokens of the
/// theme ([SiteTokens]).
class SiteStyle {
  SiteStyle._(this.tokens);

  /// The style of the theme of [context].
  factory SiteStyle.of(BuildContext context) =>
      SiteStyle._(SiteTokens.of(context));

  /// The tokens of the theme.
  final SiteTokens tokens;

  /// The page.
  Color get paper => tokens.paper;

  /// The cards.
  Color get card => tokens.card;

  /// The code chips.
  Color get sunk => tokens.sunk;

  /// The borders.
  Color get line => tokens.line;

  /// The text.
  Color get ink => tokens.ink;

  /// The secondary text.
  Color get ink2 => tokens.ink2;

  /// Flutter: the accent.
  Color get flutterBlue => tokens.accent;

  /// The text on it.
  Color get onFlutterBlue => tokens.onAccent;

  /// html.
  Color get htmlOrange => siteHtmlOrange;

  TextStyle _poppins(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    double letterSpacing = 0,
    Color? color,
  }) => TextStyle(
    fontFamily: sitePoppinsFontFamily,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: letterSpacing,
    color: color ?? ink,
  );

  /// The letters of the wordmark ([size]): bold, the line box ending on
  /// the baseline (a height of 0.7), so the dots sit above the `ı`.
  TextStyle wordmark(double size) => _poppins(
    size,
    weight: FontWeight.w700,
    height: 0.7,
    letterSpacing: -0.03 * size,
  );

  /// The heading of the page.
  TextStyle get h1 =>
      _poppins(40, weight: FontWeight.w700, height: 1.15, letterSpacing: -0.8);

  /// A section heading.
  TextStyle get h2 =>
      _poppins(28, weight: FontWeight.w700, height: 1.2, letterSpacing: -0.4);

  /// A card or a question.
  TextStyle get h3 => _poppins(18, weight: FontWeight.w600, height: 1.35);

  /// The text of the hero.
  TextStyle get lead => _poppins(18, height: 1.6, color: ink2);

  /// The text.
  TextStyle get body => _poppins(16, height: 1.6, color: ink2);

  /// Small text: the footer, notes.
  TextStyle get small => _poppins(14, height: 1.5, color: ink2);

  /// A link, a button.
  TextStyle get label => _poppins(16, weight: FontWeight.w600, height: 1.4);

  /// Code.
  TextStyle get code => TextStyle(
    fontFamily: siteMonoFontFamily,
    fontSize: 13,
    height: 1.6,
    color: ink,
  );
}
