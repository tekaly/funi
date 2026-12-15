// Where a list tile puts its title and its subtitle with Flutter: the rules
// funi_ui_jaspr's list_tile_browser_test.dart checks in a page, the same
// tiles.
import 'package:flutter/rendering.dart' as r;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

/// Four tiles of a title and a subtitle: two lines, dense, three lines, and
/// a dense one whose subtitle has two lines (too tall for its 64).
const _tiles = funi.MaterialApp(
  home: funi.Scaffold(
    body: funi.Column(
      crossAxisAlignment: funi.CrossAxisAlignment.stretch,
      children: [
        funi.ListTile(title: funi.Text('Two'), subtitle: funi.Text('lines')),
        funi.ListTile(
          dense: true,
          title: funi.Text('Dense'),
          subtitle: funi.Text('tile'),
        ),
        funi.ListTile(
          isThreeLine: true,
          title: funi.Text('Three'),
          subtitle: funi.Text('lines\nof text'),
        ),
        funi.ListTile(
          dense: true,
          title: funi.Text('Too'),
          subtitle: funi.Text('tall\nfor it'),
        ),
      ],
    ),
  ),
);

/// Where a text is in its tile: [top, baseline, bottom] from the top of the
/// tile.
typedef _Place = List<double>;

/// The rules of Flutter's `_RenderListTile` that both renderers follow,
/// for the [title] and [subtitle] of each tile ([tile] its index), within
/// [tolerance] pixels.
void _expectPlaces(
  int tile,
  _Place title,
  _Place subtitle, {
  double tolerance = 0.5,
}) {
  Matcher near(num value) => closeTo(value, tolerance);
  switch (tile) {
    // Two lines: the texts would overlap on their lines (32, 52), they
    // touch, their baselines around 42.
    case 0:
      expect(subtitle[0], near(title[2]));
      expect((title[1] + subtitle[1]) / 2, near(42));
    // Dense: the baselines on their lines, 28 and 48.
    case 1:
      expect(title[1], near(28));
      expect(subtitle[1], near(48));
    // Three lines: they touch, their baselines around 38 (28, 48).
    case 2:
      expect(subtitle[0], near(title[2]));
      expect((title[1] + subtitle[1]) / 2, near(38));
    // Too tall: both at the top, below its padding of 8.
    case 3:
      expect(title[0], near(8));
      expect(subtitle[0], near(title[2]));
  }
}

void main() {
  testWidgets('a title and a subtitle where Flutter puts them', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(_tiles));
    await tester.pumpAndSettle();
    final tiles = find.byType(m.ListTile);
    expect(tiles, findsNWidgets(4));
    _Place place(int tile, String text) {
      final top = tester.getRect(tiles.at(tile)).top;
      final rect = tester.getRect(find.text(text));
      // Its first baseline: its text laid out again as wide.
      final paragraph = tester.renderObject<r.RenderParagraph>(find.text(text));
      final painter = r.TextPainter(
        text: paragraph.text,
        textDirection: r.TextDirection.ltr,
        textScaler: paragraph.textScaler,
      )..layout(maxWidth: paragraph.size.width);
      final baseline = painter.computeDistanceToActualBaseline(
        r.TextBaseline.alphabetic,
      );
      painter.dispose();
      return [rect.top - top, rect.top - top + baseline, rect.bottom - top];
    }

    const texts = [
      ('Two', 'lines'),
      ('Dense', 'tile'),
      ('Three', 'lines\nof text'),
      ('Too', 'tall\nfor it'),
    ];
    for (final (index, (title, subtitle)) in texts.indexed) {
      _expectPlaces(index, place(index, title), place(index, subtitle));
    }
  });
}
