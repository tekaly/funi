// VectorShape in a real page (`dart test -p chrome`), an inline svg: what
// funi_ui_flutter's vector_shape_test.dart expects of Flutter's paint, the
// same shapes and the same points of their boxes.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/vector_shape.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// A right triangle: the top edge and the right edge of its space.
const _triangle = 'M0 0H24V12Z';
const _space = funi.Size(24, 12);

/// Relative commands and an arc: a box with its top right corner round.
const _rounded = 'M2 2h10a4 4 0 0 1 4 4v6h-14z';

const _fill = funi.Color(0xFF3157D5);
const _line = funi.Color(0xFFD53131);

/// The shape at the top left of the page.
funi.Widget _app(funi.Widget shape) => funi.MaterialApp(
  home: funi.Align(alignment: funi.Alignment.topLeft, child: shape),
);

/// The box of the shape of the page.
web.HTMLElement _box() =>
    web.document.querySelector('.funi-vector-shape')! as web.HTMLElement;

/// Whether the path is painted at [x], [y] of the box of the shape: the
/// page is asked what is there.
bool _painted(double x, double y) {
  final rect = _box().getBoundingClientRect();
  final found = web.document.elementFromPoint(rect.left + x, rect.top + y);
  return found?.tagName.toLowerCase() == 'path';
}

(double, double, double, double) _rect(web.Element element) {
  final rect = element.getBoundingClientRect();
  return (rect.left, rect.top, rect.width, rect.height);
}

void main() {
  testClient('a width: the box keeps the proportions, the path is scaled', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: _space,
            width: 48,
            color: _fill,
          ),
        ),
      ),
    );
    expect(_rect(_box()), (0.0, 0.0, 48.0, 24.0));
    expect(_painted(40, 5), isTrue);
    expect(_painted(47, 1), isTrue);
    expect(_painted(10, 20), isFalse);
    expect(_painted(1, 23), isFalse);
    final path = _box().querySelector('path')!;
    expect(_rect(path), (0.0, 0.0, 48.0, 24.0));
    final style = web.window.getComputedStyle(path);
    expect(style.fill, 'rgb(49, 87, 213)');
    expect(style.stroke, 'none');
    // Hidden from a screen reader without a label.
    expect(_box().getAttribute('aria-hidden'), 'true');
    expect(_box().getAttribute('role'), isNull);
  });

  testClient('no size: the space itself', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(const funi.VectorShape(_triangle, viewBox: _space, color: _fill)),
      ),
    );
    expect(_rect(_box()), (0.0, 0.0, 24.0, 12.0));
  });

  testClient('both sizes: scaled to fit, centered', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: _space,
            width: 60,
            height: 60,
            color: _fill,
          ),
        ),
      ),
    );
    expect(_rect(_box()), (0.0, 0.0, 60.0, 60.0));
    // The triangle is 60 by 30, 15 from the top.
    expect(_rect(_box().querySelector('path')!), (0.0, 15.0, 60.0, 30.0));
    expect(_painted(50, 25), isTrue);
    expect(_painted(50, 10), isFalse);
    expect(_painted(5, 50), isFalse);
  });

  testClient('an outline alone: the line, not the inside', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: _space,
            width: 48,
            strokeColor: _line,
            strokeWidth: 2,
          ),
        ),
      ),
    );
    final style = web.window.getComputedStyle(_box().querySelector('path')!);
    expect(style.fill, 'none');
    expect(style.stroke, 'rgb(213, 49, 49)');
    expect(style.strokeWidth, '2px');
    // On the top edge and on the right edge; not inside.
    expect(_painted(24, 1), isTrue);
    expect(_painted(47, 12), isTrue);
    expect(_painted(40, 8), isFalse);
    // The line is 2 of the space wide, so 4 here: half of it is outside
    // the box, and nothing clips it.
    final svg = _box().querySelector('svg')!;
    expect(web.window.getComputedStyle(svg).overflow, 'visible');
  });

  testClient('a line as wide as its space says, scaled', (tester) async {
    // 24 by 12 in 60 by 60: scaled by 2.5, 15 from the top. Its line of 2
    // is 5 wide, 2.5 on each side of the top edge (at 15).
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: _space,
            width: 60,
            height: 60,
            strokeColor: _line,
            strokeWidth: 2,
          ),
        ),
      ),
    );
    // On the line, above and below the top edge.
    expect(_painted(30.5, 13.5), isTrue);
    expect(_painted(30.5, 16.5), isTrue);
    // Past it: outside the shape, then inside (not filled).
    expect(_painted(30.5, 10.5), isFalse);
    expect(_painted(30.5, 19.5), isFalse);
  });

  testClient('a fill and its outline', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: _space,
            width: 48,
            color: _fill,
            strokeColor: _line,
            strokeWidth: 1.5,
          ),
        ),
      ),
    );
    final style = web.window.getComputedStyle(_box().querySelector('path')!);
    expect(style.fill, 'rgb(49, 87, 213)');
    expect(style.stroke, 'rgb(213, 49, 49)');
    expect(style.strokeWidth, '1.5px');
    expect(_painted(40, 5), isTrue);
  });

  testClient('no color at all: nothing drawn', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(const funi.VectorShape(_triangle, viewBox: _space, width: 48)),
      ),
    );
    final style = web.window.getComputedStyle(_box().querySelector('path')!);
    expect(style.fill, 'none');
    expect(style.stroke, 'none');
    expect(_painted(40, 5), isFalse);
  });

  testClient('a line of no width: nothing drawn', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: _space,
            width: 48,
            strokeColor: _line,
            strokeWidth: 0,
          ),
        ),
      ),
    );
    final style = web.window.getComputedStyle(_box().querySelector('path')!);
    expect(style.stroke, 'none');
    expect(_painted(24, 0.5), isFalse);
  });

  testClient('relative commands and an arc', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _rounded,
            viewBox: funi.Size(18, 14),
            color: _fill,
          ),
        ),
      ),
    );
    // Inside the round corner, and the bottom left the last `h` and the
    // `z` close.
    expect(_painted(14.5, 3.5), isTrue);
    expect(_painted(3, 11), isTrue);
    expect(_painted(15, 11), isTrue);
    // Outside the round corner, outside the box.
    expect(_painted(15.5, 2.5), isFalse);
    expect(_painted(1, 1), isFalse);
    expect(_painted(17, 8), isFalse);
  });

  testClient('data that is not valid is drawn up to its first error', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            '$_triangle L30 x',
            viewBox: _space,
            width: 48,
            color: _fill,
          ),
        ),
      ),
    );
    expect(_painted(40, 5), isTrue);
    expect(_painted(10, 20), isFalse);
  });

  testClient('nothing valid: nothing drawn', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(const funi.VectorShape('nothing', viewBox: _space, color: _fill)),
      ),
    );
    expect(_painted(20, 2.5), isFalse);
  });

  testClient('an empty space draws nothing', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: funi.Size.zero,
            width: 10,
            color: _fill,
          ),
        ),
      ),
    );
    expect(_rect(_box()), (0.0, 0.0, 10.0, 0.0));
    expect(_box().querySelector('svg'), isNull);
  });

  testClient('a change of color or of path is painted', (tester) async {
    final key = funi.GlobalKey<_HolderState>();
    tester.pumpComponent(
      funiUiJaspr.component(
        _Holder(
          key: key,
          shape: const funi.VectorShape(
            _triangle,
            viewBox: _space,
            color: _fill,
          ),
        ),
      ),
    );
    expect(
      web.window.getComputedStyle(_box().querySelector('path')!).fill,
      'rgb(49, 87, 213)',
    );
    final box = _box();
    // The mirror of the triangle, in another color: the point that was
    // out is in. The same element, changed.
    key.currentState!.show(
      const funi.VectorShape('M0 0V12H24Z', viewBox: _space, color: _line),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(_box(), same(box));
    expect(
      web.window.getComputedStyle(_box().querySelector('path')!).fill,
      'rgb(213, 49, 49)',
    );
    expect(_painted(5, 10), isTrue);
    expect(_painted(20, 2.5), isFalse);
  });

  testClient('a label makes it an image for a screen reader', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.VectorShape(
            _triangle,
            viewBox: _space,
            width: 48,
            color: _fill,
            semanticLabel: 'A pointer',
          ),
        ),
      ),
    );
    expect(_box().getAttribute('role'), 'img');
    expect(_box().getAttribute('aria-label'), 'A pointer');
    expect(_box().getAttribute('aria-hidden'), isNull);
    expect(_rect(_box()), (0.0, 0.0, 48.0, 24.0));
  });

  testClient('its box is measured as any widget', (tester) async {
    final key = funi.GlobalKey<_ProbeState>();
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.Padding(
            padding: const funi.EdgeInsets.only(left: 7, top: 3),
            child: _Probe(
              key: key,
              child: const funi.VectorShape(
                _triangle,
                viewBox: _space,
                width: 48,
                color: _fill,
              ),
            ),
          ),
        ),
      ),
    );
    final box = key.currentState!.box!;
    expect(box.size, const funi.Size(48, 24));
    expect(box.localToGlobal(funi.Offset.zero), const funi.Offset(7, 3));
  });
}

/// Gives the box of its child.
class _Probe extends funi.StatefulWidget {
  const _Probe({super.key, required this.child});

  final funi.Widget child;

  @override
  funi.State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends funi.State<_Probe> {
  funi.RenderBox? get box => context.findRenderObject() as funi.RenderBox?;

  @override
  funi.Widget build(funi.BuildContext context) => widget.child;
}

/// Shows a shape, changed from outside.
class _Holder extends funi.StatefulWidget {
  const _Holder({super.key, required this.shape});

  final funi.VectorShape shape;

  @override
  funi.State<_Holder> createState() => _HolderState();
}

class _HolderState extends funi.State<_Holder> {
  late funi.VectorShape _shape = widget.shape;

  void show(funi.VectorShape shape) => setState(() => _shape = shape);

  @override
  funi.Widget build(funi.BuildContext context) => _app(_shape);
}
