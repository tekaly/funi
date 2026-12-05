// The theme of the site: its tokens in the color scheme and the component
// themes, readable contrasts, Poppins.
import 'dart:math' as math;

import 'package:funi_site/funi_site.dart';
import 'package:funi_ui/funi_ui_material.dart';
import 'package:test/test.dart';

/// The WCAG contrast of [a] on [b].
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  const tokens = SiteTokens.light;

  test('the tokens are in the theme', () {
    expect(siteTheme.extension<SiteTokens>(), same(tokens));
    final scheme = siteTheme.colorScheme;
    expect(scheme.brightness, Brightness.light);
    expect(scheme.primary, tokens.accent);
    expect(scheme.onPrimary, tokens.onAccent);
    expect(scheme.surface, tokens.card);
    expect(scheme.onSurface, tokens.ink);
    expect(scheme.onSurfaceVariant, tokens.ink2);
    expect(scheme.surfaceContainerHigh, tokens.sunk);
    expect(scheme.outlineVariant, tokens.line);
    expect(scheme.outline, tokens.lineStrong);
    expect(scheme.error, tokens.bad);
    // The washes, opaque on a card.
    expect(scheme.primaryContainer, const Color(0xFFE6EBFA));
    expect(scheme.errorContainer.alpha, 0xFF);
    expect(siteTheme.scaffoldBackgroundColor, tokens.paper);
  });

  test('the component themes of the widgets of the site', () {
    expect(siteTheme.appBarTheme.backgroundColor, tokens.paper);
    expect(siteTheme.appBarTheme.foregroundColor, tokens.ink);
    expect(siteTheme.cardTheme.color, tokens.card);
    expect(siteTheme.cardTheme.elevation, 0);
    expect(
      siteTheme.cardTheme.shape,
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        side: BorderSide(color: tokens.line),
      ),
    );
    expect(siteTheme.dividerTheme.color, tokens.line);
    expect(siteTheme.listTileTheme.selectedTileColor, tokens.accentSoft);
    expect(siteTheme.iconTheme.color, tokens.ink2);
  });

  test('Poppins, in the ink', () {
    final text = siteTheme.textTheme;
    for (final style in [text.bodyLarge, text.titleLarge, text.labelLarge]) {
      expect(style.fontFamily, sitePoppinsFontFamily);
    }
    expect(text.bodyLarge.color, tokens.ink);
    expect(text.bodySmall.color, tokens.ink2);
    expect(text.titleLarge.fontWeight, FontWeight.w600);
    // Each family and weight the styles ask for has its file.
    expect(
      {for (final font in sitePoppinsFonts) font.weight.value},
      {400, 500, 600, 700},
    );
    expect(siteFonts.map((font) => font.family).toSet(), {
      sitePoppinsFontFamily,
      siteMonoFontFamily,
    });
  });

  test('contrasts: the text reads on its surfaces (WCAG AA)', () {
    for (final surface in [tokens.paper, tokens.card, tokens.sunk]) {
      expect(_contrast(tokens.ink, surface), greaterThan(7));
      expect(_contrast(tokens.ink2, surface), greaterThan(4.5));
      expect(_contrast(tokens.accentText, surface), greaterThan(4.5));
    }
    expect(_contrast(tokens.onAccent, tokens.accent), greaterThan(4.5));
    // The dots: not text, 3 to 1 on a card.
    expect(_contrast(siteHtmlOrange, tokens.card), greaterThan(3));
    expect(_contrast(tokens.accent, tokens.card), greaterThan(3));
  });

  test('copyWith, lerp', () {
    const dark = Color(0xFF101114);
    final other = tokens.copyWith(paper: dark, cardRadius: 8);
    expect(other.paper, dark);
    expect(other.card, tokens.card);
    expect(tokens.lerp(other, 0).paper, tokens.paper);
    expect(tokens.lerp(other, 1).paper, dark);
    expect(tokens.lerp(other, 1).cardRadius, 8);
    expect(tokens.lerp(null, 0.5), same(tokens));
    expect(tokens.soft(tokens.ok).alpha, tokens.accentSoft.alpha);
  });
}
