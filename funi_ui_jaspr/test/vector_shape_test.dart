// The html of a VectorShape without a browser: what it writes in the page.
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/vector_shape.dart' as funi;
import 'package:funi_ui_jaspr/server.dart';
import 'package:test/test.dart';

Future<String> _page(funi.Widget child) =>
    renderFuniPage(funi.MaterialApp(home: funi.Center(child: child)));

void main() {
  test('a box of its size, an svg of its space, a path', () async {
    final page = await _page(
      const funi.VectorShape(
        'M0 0H24V12Z',
        viewBox: funi.Size(24, 12),
        width: 48,
        color: funi.Color(0xFF3157D5),
      ),
    );
    expect(
      page,
      contains(
        '<span class="funi-vector-shape" style="width: 48px; height: 24px" '
        'aria-hidden="true">'
        '<svg viewBox="0 0 24 12" width="100%" height="100%">'
        '<path style="fill: #3157d5" d="M0 0H24V12Z">',
      ),
    );
    // Its css: laid out as a box, nothing clipped.
    expect(page, contains('.funi-vector-shape > svg { display: block; '));
    expect(page, contains('overflow: visible;'));
  });

  test('an outline, a color partly transparent, a label', () async {
    final page = await _page(
      const funi.VectorShape(
        'M1 1L5 5',
        viewBox: funi.Size(6.5, 6),
        color: funi.Color(0x803157D5),
        strokeColor: funi.Color(0xFFD53131),
        strokeWidth: 1.25,
        semanticLabel: 'A "line" & more',
      ),
    );
    expect(
      page,
      contains(
        '<span class="funi-vector-shape" style="width: 6.5px; height: 6px" '
        'role="img" aria-label="A &quot;line&quot; &amp; more">'
        '<svg viewBox="0 0 6.5 6" width="100%" height="100%">'
        '<path style="fill: rgba(49, 87, 213, 0.502); '
        'stroke: #d53131; stroke-width: 1.25" d="M1 1L5 5">',
      ),
    );
  });

  test('no color: not filled; an empty space: no svg', () async {
    expect(
      await _page(const funi.VectorShape('M0 0H4', viewBox: funi.Size(4, 4))),
      contains('<path style="fill: none" d="M0 0H4">'),
    );
    final empty = await _page(
      const funi.VectorShape(
        'M0 0H4',
        viewBox: funi.Size.zero,
        width: 10,
        color: funi.Color(0xFF000000),
      ),
    );
    expect(
      empty,
      contains(
        '<span class="funi-vector-shape" style="width: 10px; height: 0px" '
        'aria-hidden="true"></span>',
      ),
    );
  });
}
