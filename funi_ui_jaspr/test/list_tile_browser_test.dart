// Where a list tile puts its title and its subtitle in a page (`dart test
// -p chrome`): the rules funi_ui_flutter's list_tile_test.dart checks with
// Flutter, the same tiles.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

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
  testClient('a title and a subtitle where Flutter puts them', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_tiles));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final tiles = web.document.querySelectorAll('.funi-list-tile');
    expect(tiles.length, 4);
    _Place place(web.Element tile, String part) {
      final top = tile.getBoundingClientRect().top;
      final text = tile.querySelector('$part .funi-text')!;
      final rect = text.getBoundingClientRect();
      // The baseline of its first line: where an empty inline block sits.
      final marker = web.document.createElement('span') as web.HTMLElement;
      marker.style.display = 'inline-block';
      text.insertBefore(marker, text.firstChild);
      final baseline = marker.getBoundingClientRect().bottom;
      marker.remove();
      return [rect.top - top, baseline - top, rect.bottom - top];
    }

    for (var index = 0; index < 4; index++) {
      final tile = tiles.item(index)! as web.Element;
      // The html places the texts by an estimate of the font's baseline
      // (0.35 of its size, Poppins'): about 0.1px off in Roboto, 0.6 in
      // the default font of a Linux Chrome without Roboto (the CI's).
      _expectPlaces(
        index,
        place(tile, '.funi-list-tile-title'),
        place(tile, '.funi-list-tile-subtitle'),
        tolerance: 1,
      );
    }
  });
}
