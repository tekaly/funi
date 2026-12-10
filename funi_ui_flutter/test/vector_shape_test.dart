// VectorShape with Flutter (a CustomPaint of the parsed path): what
// funi_ui_jaspr's vector_shape_browser_test.dart expects of an inline svg,
// the same shapes and the same points of their boxes.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/vector_shape.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

/// A right triangle: the top edge and the right edge of its space.
const _triangle = 'M0 0H24V12Z';
const _space = funi.Size(24, 12);

/// Relative commands and an arc: a box with its top right corner round.
const _rounded = 'M2 2h10a4 4 0 0 1 4 4v6h-14z';

const _fill = funi.Color(0xFF3157D5);
const _line = funi.Color(0xFFD53131);
const _flutterFill = m.Color(0xFF3157D5);
const _flutterLine = m.Color(0xFFD53131);

const _id = funi.ValueKey('shape');

/// The Flutter key of the funi key of the shape.
const m.Key _key = m.ValueKey<funi.Key>(_id);

/// The shape at the top left of the screen.
m.Widget _app(funi.Widget shape) => funiUiFlutter.widget(
  funi.MaterialApp(
    home: funi.Align(alignment: funi.Alignment.topLeft, child: shape),
  ),
);

/// The point of the path of [shape] drawn at [x], [y] of its box.
m.Offset _at(funi.VectorShape shape, double x, double y) => m.Offset(
  (x - shape.origin.dx) / shape.scale,
  (y - shape.origin.dy) / shape.scale,
);

void main() {
  testWidgets('a width: the box keeps the proportions, the path is scaled', (
    tester,
  ) async {
    const shape = funi.VectorShape(
      _triangle,
      key: _id,
      viewBox: _space,
      width: 48,
      color: _fill,
    );
    await tester.pumpWidget(_app(shape));
    expect(
      tester.getRect(find.byKey(_key)),
      const m.Rect.fromLTWH(0, 0, 48, 24),
    );
    expect(
      find.byKey(_key),
      paints
        ..save()
        ..translate(x: 0, y: 0)
        ..scale(x: 2, y: 2)
        ..path(
          color: _flutterFill,
          style: m.PaintingStyle.fill,
          includes: [_at(shape, 40, 5), _at(shape, 47, 1)],
          excludes: [_at(shape, 10, 20), _at(shape, 1, 23)],
        )
        ..restore(),
    );
    // No size: the space itself.
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: _space,
          color: _fill,
        ),
      ),
    );
    expect(
      tester.getRect(find.byKey(_key)),
      const m.Rect.fromLTWH(0, 0, 24, 12),
    );
  });

  testWidgets('both sizes: scaled to fit, centered', (tester) async {
    const shape = funi.VectorShape(
      _triangle,
      key: _id,
      viewBox: _space,
      width: 60,
      height: 60,
      color: _fill,
    );
    await tester.pumpWidget(_app(shape));
    expect(
      tester.getRect(find.byKey(_key)),
      const m.Rect.fromLTWH(0, 0, 60, 60),
    );
    expect(
      find.byKey(_key),
      paints
        ..save()
        ..translate(x: 0, y: 15)
        ..scale(x: 2.5, y: 2.5)
        ..path(
          color: _flutterFill,
          includes: [_at(shape, 50, 25)],
          excludes: [_at(shape, 50, 10), _at(shape, 5, 50)],
        )
        ..restore(),
    );
  });

  testWidgets('an outline alone, then a fill and its outline', (tester) async {
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: _space,
          width: 48,
          strokeColor: _line,
          strokeWidth: 2,
        ),
      ),
    );
    // The first path drawn is the line: nothing is filled.
    expect(
      find.byKey(_key),
      paints..path(
        color: _flutterLine,
        style: m.PaintingStyle.stroke,
        strokeWidth: 2,
      ),
    );
    // Both: filled, then the line above it.
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: _space,
          width: 48,
          color: _fill,
          strokeColor: _line,
          strokeWidth: 1.5,
        ),
      ),
    );
    expect(
      find.byKey(_key),
      paints
        ..path(color: _flutterFill, style: m.PaintingStyle.fill)
        ..path(
          color: _flutterLine,
          style: m.PaintingStyle.stroke,
          strokeWidth: 1.5,
        ),
    );
    // No color at all, or a line of no width: nothing drawn.
    await tester.pumpWidget(
      _app(const funi.VectorShape(_triangle, key: _id, viewBox: _space)),
    );
    expect(find.byKey(_key), isNot(paints..path()));
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: _space,
          strokeColor: _line,
          strokeWidth: 0,
        ),
      ),
    );
    expect(find.byKey(_key), isNot(paints..path()));
  });

  testWidgets('the pixels: a line as wide as its space says, scaled', (
    tester,
  ) async {
    // 24 by 12 in 60 by 60: scaled by 2.5, 15 from the top. Its line of 2
    // is 5 wide, 2.5 on each side of the top edge (at 15).
    final boundary = m.GlobalKey();
    await tester.pumpWidget(
      m.RepaintBoundary(
        key: boundary,
        child: _app(
          const funi.VectorShape(
            _triangle,
            key: _id,
            viewBox: _space,
            width: 60,
            height: 60,
            color: _fill,
            strokeColor: _line,
            strokeWidth: 2,
          ),
        ),
      ),
    );
    final render = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundary),
    );
    final (width, pixels) = (await tester.runAsync(() async {
      final image = await render.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return (image.width, data!);
    }))!;
    // The pixel at x, y as 0xRRGGBBAA.
    int pixel(int x, int y) => pixels.getUint32((y * width + x) * 4);
    const fill = 0x3157D5FF;
    const line = 0xD53131FF;
    // On the line, above and below the top edge.
    expect(pixel(30, 13), line);
    expect(pixel(30, 16), line);
    // Past it: outside the shape, then inside (filled).
    expect(pixel(30, 10), isNot(anyOf(line, fill)));
    expect(pixel(30, 19), fill);
    expect(pixel(50, 25), fill);
    // Under the long side.
    expect(pixel(5, 50), isNot(anyOf(line, fill)));
  });

  testWidgets('relative commands and an arc', (tester) async {
    const shape = funi.VectorShape(
      _rounded,
      key: _id,
      viewBox: funi.Size(18, 14),
      color: _fill,
    );
    await tester.pumpWidget(_app(shape));
    expect(
      find.byKey(_key),
      paints..path(
        // Inside the round corner, and the bottom left the last `h` and
        // the `z` close.
        includes: [
          _at(shape, 14.5, 3.5),
          _at(shape, 3, 11),
          _at(shape, 15, 11),
        ],
        // Outside the round corner, outside the box.
        excludes: [_at(shape, 15.5, 2.5), _at(shape, 1, 1), _at(shape, 17, 8)],
      ),
    );
  });

  testWidgets('data that is not valid is drawn up to its first error', (
    tester,
  ) async {
    const shape = funi.VectorShape(
      '$_triangle L30 x',
      key: _id,
      viewBox: _space,
      width: 48,
      color: _fill,
    );
    await tester.pumpWidget(_app(shape));
    expect(tester.takeException(), isNull);
    expect(
      find.byKey(_key),
      paints
        ..path(includes: [_at(shape, 40, 5)], excludes: [_at(shape, 10, 20)]),
    );
    // Nothing valid: nothing drawn, no error.
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          'nothing',
          key: _id,
          viewBox: _space,
          color: _fill,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(_key), paints..path(excludes: [const m.Offset(20, 2.5)]));
  });

  testWidgets('an empty space draws nothing', (tester) async {
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: funi.Size.zero,
          width: 10,
          color: _fill,
        ),
      ),
    );
    expect(
      tester.getRect(find.byKey(_key)),
      const m.Rect.fromLTWH(0, 0, 10, 0),
    );
    expect(find.byKey(_key), paintsNothing);
  });

  testWidgets('a change of color or of path is painted', (tester) async {
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: _space,
          color: _fill,
        ),
      ),
    );
    expect(find.byKey(_key), paints..path(color: _flutterFill));
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: _space,
          color: _line,
        ),
      ),
    );
    expect(find.byKey(_key), paints..path(color: _flutterLine));
    // The mirror of the triangle: the point that was out is in.
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          'M0 0V12H24Z',
          key: _id,
          viewBox: _space,
          color: _line,
        ),
      ),
    );
    expect(
      find.byKey(_key),
      paints..path(
        includes: [const m.Offset(5, 10)],
        excludes: [const m.Offset(20, 2.5)],
      ),
    );
  });

  testWidgets('a label makes it an image for a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const funi.VectorShape(
          _triangle,
          key: _id,
          viewBox: _space,
          width: 48,
          color: _fill,
          semanticLabel: 'A pointer',
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byKey(_key)),
      matchesSemantics(label: 'A pointer', isImage: true),
    );
    expect(
      tester.getRect(find.byKey(_key)),
      const m.Rect.fromLTWH(0, 0, 48, 24),
    );
    handle.dispose();
  });

  testWidgets('its box is measured as any widget', (tester) async {
    final key = funi.GlobalKey<_ProbeState>();
    await tester.pumpWidget(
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
