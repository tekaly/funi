import 'package:flutter/widgets.dart'
    show BoxDecoration, Container, Rect, Size, Title;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_site/funi_site.dart';
import 'package:funi_site_flutter_app/main.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// A window of [width] x [height] logical pixels at [ratio].
void _view(WidgetTester tester, double width, double height, double ratio) {
  tester.view.physicalSize = Size(width * ratio, height * ratio);
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
}

/// The fonts of the page (Poppins, JetBrains Mono), drawn as on a device:
/// the glyphs of the test font are squares, a line twice as wide.
Future<void> _fonts(WidgetTester tester) =>
    tester.runAsync(() => funiUiFlutter.loadFonts(siteFonts));

void main() {
  testWidgets('the page, the counter, the language switched in place', (
    tester,
  ) async {
    _view(tester, 1280, 800, 1);
    final semantics = tester.ensureSemantics();
    await _fonts(tester);
    await tester.pumpWidget(funiUiFlutter.widget(const FuniSiteFlutterApp()));
    await tester.pumpAndSettle();
    expect(find.text(siteCopyEn.heroTitle), findsOneWidget);
    expect(find.text(siteCopyEn.flutterProof), findsOneWidget);
    // Drawn in Poppins, not in the square glyphs of the test font (three
    // squares of 112px, letter spacing -3.36px each): the fonts loaded.
    expect(tester.getSize(find.text('fun')).width, lessThan(250));
    // The heading of the page, for screen readers.
    expect(
      tester.getSemantics(find.text(siteCopyEn.heroTitle)),
      isSemantics(isHeader: true),
    );
    // The title of the page: the tab, the task switcher.
    expect(
      tester.widgetList<Title>(find.byType(Title)).map((title) => title.title),
      contains(siteCopyEn.title),
    );

    // The counter of the page counts.
    await tester.ensureVisible(find.text('Tapped 0 times'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tapped 0 times'));
    await tester.pumpAndSettle();
    expect(find.text('Tapped 1 time'), findsOneWidget);

    // French, in place.
    await tester.ensureVisible(find.text('Français').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français').first);
    await tester.pumpAndSettle();
    expect(find.text(siteCopyFr.heroTitle), findsOneWidget);
    expect(find.text('English'), findsWidgets);
    semantics.dispose();
  });

  testWidgets('a desktop: three cards a row; a phone: one', (tester) async {
    Future<(Rect, Rect)> firstTwo(
      double width,
      double height,
      double ratio,
    ) async {
      _view(tester, width, height, ratio);
      await _fonts(tester);
      await tester.pumpWidget(
        funiUiFlutter.widget(const FuniSiteFlutterApp(lang: SiteLang.fr)),
      );
      await tester.pumpAndSettle();
      final steps = siteCopyFr.steps;
      return (
        tester.getRect(find.text(steps[0].title)),
        tester.getRect(find.text(steps[1].title)),
      );
    }

    final (first, second) = await firstTwo(1280, 800, 1);
    expect(second.top, first.top);
    expect(second.left, greaterThan(first.right));
    final (phoneFirst, phoneSecond) = await firstTwo(390, 844, 3);
    // Under the first card, in the same column (the first title has two
    // dots before it, the second one).
    expect(phoneSecond.top, greaterThan(phoneFirst.bottom));
    expect(phoneSecond.left, lessThan(phoneFirst.right));
  });

  testWidgets('the cards fit their content, fonts loaded after the first '
      'frame', (tester) async {
    // As on the web: the first frames in the fallback font, the fonts after
    // (Flutter's RenderParagraph then kept measuring its intrinsic size in
    // the fallback font: a grid row of IntrinsicHeight was too short there,
    // too tall here, the test font being wider).
    _view(tester, 1280, 800, 1);
    await tester.pumpWidget(
      funiUiFlutter.widget(const FuniSiteFlutterApp(lang: SiteLang.fr)),
    );
    await tester.pump();
    await _fonts(tester);
    await tester.pumpAndSettle();
    // Below each code chip: its padding (4), the card's (20), its border.
    final below = [
      for (final step in siteCopyFr.steps)
        () {
          final code = find.text(step.code);
          final card = find
              .ancestor(
                of: code,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Container &&
                      widget.decoration is BoxDecoration &&
                      (widget.decoration! as BoxDecoration).border != null,
                ),
              )
              .first;
          return tester.getRect(card).bottom - tester.getRect(code).bottom;
        }(),
    ];
    for (final space in below) {
      expect(space, greaterThanOrEqualTo(25));
    }
    // The tallest card: as tall as its content, no more.
    expect(below.reduce((a, b) => a < b ? a : b), closeTo(25, 0.01));
  });
}
