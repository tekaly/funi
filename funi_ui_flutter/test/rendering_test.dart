// Where a widget is (`findRenderObject`, `RenderBox`) and the call after
// the frame (`WidgetsBinding.addPostFrameCallback`) with Flutter: what
// funi_ui_jaspr's rendering_browser_test.dart expects of a page, the same
// scene.
import 'package:flutter/rendering.dart' as r;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

/// Gives its box, and reads its size in a post frame callback asked when
/// it is created.
class _Probe extends funi.StatefulWidget {
  const _Probe({super.key, required this.child});

  final funi.Widget child;

  @override
  funi.State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends funi.State<_Probe> {
  var frames = 0;
  funi.Size? firstSize;

  funi.RenderBox? get box => context.findRenderObject() as funi.RenderBox?;

  @override
  void initState() {
    super.initState();
    funi.WidgetsBinding.instance.addPostFrameCallback((_) {
      frames++;
      firstSize = box?.size;
    });
  }

  @override
  funi.Widget build(funi.BuildContext context) => widget.child;
}

final _scene = funi.GlobalKey<_ProbeState>();
final _a = funi.GlobalKey<_ProbeState>();
final _b = funi.GlobalKey<_ProbeState>();

/// A scene of 300 by 200, 7 and 9 from the corner of the window and
/// scaled by [scale]; in it the box a (100 by 50 at 40, 30) and the box b
/// (20 by 10 at 10, 120, painted twice its size).
funi.Widget _app({double scale = 1}) => funi.MaterialApp(
  home: funi.Align(
    alignment: funi.Alignment.topLeft,
    child: funi.Padding(
      padding: const funi.EdgeInsets.only(left: 7, top: 9),
      child: funi.Transform.scale(
        scale: scale,
        alignment: funi.Alignment.topLeft,
        child: _Probe(
          key: _scene,
          child: funi.SizedBox(
            width: 300,
            height: 200,
            child: funi.Stack(
              children: [
                funi.Positioned(
                  left: 40,
                  top: 30,
                  child: _Probe(
                    key: _a,
                    child: const funi.SizedBox(width: 100, height: 50),
                  ),
                ),
                funi.Positioned(
                  left: 10,
                  top: 120,
                  child: funi.Transform.scale(
                    scale: 2,
                    alignment: funi.Alignment.topLeft,
                    child: _Probe(
                      key: _b,
                      child: const funi.SizedBox(width: 20, height: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

List<double> _xy(funi.Offset offset) => [offset.dx, offset.dy];
List<double> _wh(funi.Size size) => [size.width, size.height];

/// What the boxes say, the scene scaled by [scale]: the same on both
/// renderers.
void _expectBoxes(double scale) {
  final scene = _scene.currentState!.box!;
  final a = _a.currentState!.box!;
  final b = _b.currentState!.box!;
  List<Matcher> near(List<double> values) => [
    for (final value in values) closeTo(value, 0.01),
  ];
  // The sizes of the layout, whatever scales them.
  expect(_wh(scene.size), near([300, 200]));
  expect(_wh(a.size), near([100, 50]));
  expect(_wh(b.size), near([20, 10]));
  // In the scene, in its own pixels.
  expect(
    _xy(a.localToGlobal(funi.Offset.zero, ancestor: scene)),
    near([40, 30]),
  );
  expect(
    _xy(a.localToGlobal(const funi.Offset(100, 50), ancestor: scene)),
    near([140, 80]),
  );
  expect(
    _xy(b.localToGlobal(funi.Offset.zero, ancestor: scene)),
    near([10, 120]),
  );
  // b is painted twice its size: its far corner is 40 by 20 away.
  expect(
    _xy(b.localToGlobal(const funi.Offset(20, 10), ancestor: scene)),
    near([50, 140]),
  );
  // On the screen: the scale of the scene applies.
  final origin = scene.localToGlobal(funi.Offset.zero);
  expect(
    _xy(a.localToGlobal(funi.Offset.zero) - origin),
    near([40 * scale, 30 * scale]),
  );
  expect(
    _xy(b.localToGlobal(const funi.Offset(20, 10)) - origin),
    near([50 * scale, 140 * scale]),
  );
}

void main() {
  testWidgets('the boxes of widgets, after their first frame', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    // Asked in initState, called at the end of that frame, the box there.
    for (final key in [_scene, _a, _b]) {
      expect(key.currentState!.frames, 1);
    }
    expect(_wh(_a.currentState!.firstSize!), [100, 50]);
    expect(_wh(_scene.currentState!.firstSize!), [300, 200]);
    _expectBoxes(1);
    // On the screen: the padding of the scene.
    expect(_xy(_scene.currentState!.box!.localToGlobal(funi.Offset.zero)), [
      7,
      9,
    ]);
    // They are Flutter's own.
    expect(
      tester.getRect(find.byKey(m.ValueKey<funi.Key>(_a))),
      const m.Rect.fromLTWH(47, 39, 100, 50),
    );
  });

  testWidgets('a scaled scene: its own pixels inside, the screen outside', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app(scale: 0.5)));
    _expectBoxes(0.5);
  });

  testWidgets('no box once out of the tree, no callback without a frame', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    final context = _a.currentContext!;
    expect(context.findRenderObject(), isNotNull);
    var calls = 0;
    funi.WidgetsBinding.instance.addPostFrameCallback((_) => calls++);
    // Not before the end of a frame.
    expect(calls, 0);
    await tester.pumpWidget(const m.SizedBox());
    expect(calls, 1);
    expect(context.findRenderObject(), isNull);
  });
  testWidgets('a letter spacing: after each glyph, each line half of it '
      'to the right', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.Text(
                'Ab\nCd',
                style: funi.TextStyle(fontSize: 10, letterSpacing: 4),
              ),
            ],
          ),
        ),
      ),
    );
    final paragraph = tester.renderObject<r.RenderParagraph>(
      find.text('Ab\nCd'),
    );
    List<double> glyph(int offset) {
      final box = paragraph
          .getBoxesForSelection(
            m.TextSelection(baseOffset: offset, extentOffset: offset + 1),
          )
          .single;
      return [box.left, box.right];
    }

    // Each glyph 10 wide and 4 after it: the box 28 wide, its glyphs 2 in
    // (the test font: a glyph is as wide as its size).
    expect(paragraph.size.width, 28);
    expect(
      [glyph(0), glyph(1), glyph(3)],
      [
        [2, 16],
        [16, 30],
        [2, 16],
      ],
    );
  });
}
