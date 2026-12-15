// Where a widget is (`findRenderObject`, `RenderBox`) and the call after
// the frame (`WidgetsBinding.addPostFrameCallback`) in a real page (`dart
// test -p chrome`): the values funi_ui_flutter's rendering_test.dart
// expects of Flutter, the same scene.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_web.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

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

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 60));

void main() {
  testClient('the boxes of widgets, after their first frame', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    await _settle();
    // Asked in initState, called at the end of that frame, the box there.
    for (final key in [_scene, _a, _b]) {
      expect(key.currentState!.frames, 1);
    }
    expect(_wh(_a.currentState!.firstSize!), [100, 50]);
    expect(_wh(_scene.currentState!.firstSize!), [300, 200]);
    _expectBoxes(1);
  });

  testClient('a scaled scene: its own pixels inside, the screen outside', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app(scale: 0.5)));
    await _settle();
    _expectBoxes(0.5);
  });

  testClient('a widget in a fragment (a button): the box of its element', (
    tester,
  ) async {
    final key = funi.GlobalKey<_ProbeState>();
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Align(
            alignment: funi.Alignment.topLeft,
            child: _Probe(
              key: key,
              child: funi.FilledButton(
                onPressed: () {},
                child: const funi.Text('Share'),
              ),
            ),
          ),
        ),
      ),
    );
    await _settle();
    final button = web.document.querySelector('button')!;
    final rect = button.getBoundingClientRect();
    final box = key.currentState!.box!;
    expect(rect.width, greaterThan(40));
    expect(_wh(box.size), [rect.width, rect.height]);
    expect(_xy(box.localToGlobal(funi.Offset.zero)), [rect.left, rect.top]);
  });

  testClient('a widget under a DocumentHead: the box of its child', (
    tester,
  ) async {
    final key = funi.GlobalKey<_ProbeState>();
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Align(
            alignment: funi.Alignment.topLeft,
            child: _Probe(
              key: key,
              // Its <title> and <meta> go to the <head>, first.
              child: const funi.DocumentHead(
                title: 'A page',
                description: 'Its description',
                child: funi.SizedBox(width: 120, height: 30),
              ),
            ),
          ),
        ),
      ),
    );
    await _settle();
    final box = key.currentState!.box!;
    expect(_wh(box.size), [120, 30]);
  });

  testClient('text: each line as high as Flutter, in whole pixels', (
    tester,
  ) async {
    final keys = List.generate(6, (_) => funi.GlobalKey<_ProbeState>());
    funi.Widget probe(int index, funi.Widget child) =>
        _Probe(key: keys[index], child: child);
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              // 15.95: 16.
              probe(
                0,
                const funi.Text(
                  'Ab',
                  style: funi.TextStyle(fontSize: 11, height: 1.45),
                ),
              ),
              // 3 lines of 16, not 47.85.
              probe(
                1,
                const funi.Text(
                  'Ab\nAb\nAb',
                  style: funi.TextStyle(fontSize: 11, height: 1.45),
                ),
              ),
              // 12.5: 13, half up.
              probe(
                2,
                const funi.Text(
                  'Ab',
                  style: funi.TextStyle(fontSize: 10, height: 1.25),
                ),
              ),
              // The height of the text around, its own font size: 29.
              probe(
                3,
                const funi.DefaultTextStyle.merge(
                  style: funi.TextStyle(fontSize: 11, height: 1.45),
                  child: funi.Text('Ab', style: funi.TextStyle(fontSize: 20)),
                ),
              ),
              // A span of a larger size: its line 29 high.
              probe(
                4,
                const funi.Text.rich(
                  funi.TextSpan(
                    text: 'Ab',
                    style: funi.TextStyle(fontSize: 20),
                  ),
                  style: funi.TextStyle(fontSize: 11, height: 1.45),
                ),
              ),
              // Material's bodyMedium (14 at 1.43): 20.
              probe(5, const funi.Material(child: funi.Text('Ab'))),
            ],
          ),
        ),
      ),
    );
    await _settle();
    expect(
      [for (final key in keys) key.currentState!.box!.size.height],
      [16, 48, 13, 29, 29, 20],
    );
  });

  testClient('a letter spacing: after each glyph, each line half of it '
      'to the right', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.Text(
                'Ab\nAb',
                style: funi.TextStyle(fontSize: 10, letterSpacing: 4),
              ),
            ],
          ),
        ),
      ),
    );
    await _settle();
    final element = web.document.querySelector('.funi-text')!;
    final box = element.getBoundingClientRect();
    // Its text, however deep.
    var node = element.firstChild!;
    while (node.firstChild != null) {
      node = node.firstChild!;
    }
    web.DOMRect glyph(int offset) {
      final range = web.document.createRange()
        ..setStart(node, offset)
        ..setEnd(node, offset + 1);
      return range.getBoundingClientRect();
    }

    // The first glyph of each line 2 in; the box as wide as a line with
    // its spacing (Flutter's 28 with its test font), its last glyph and
    // spacing 2 beyond (the same characters on both lines: as wide in any
    // font of the browser).
    expect(glyph(0).left - box.left, 2);
    expect(glyph(3).left - box.left, 2);
    expect(glyph(1).right - box.left, box.width + 2);
  });

  testClient('a callback waits for a frame', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    await _settle();
    var calls = 0;
    funi.WidgetsBinding.instance.addPostFrameCallback((_) => calls++);
    // It asks for no frame itself.
    await _settle();
    expect(calls, 0);
    // A setState does.
    // ignore: invalid_use_of_protected_member
    _a.currentState!.setState(() {});
    await _settle();
    expect(calls, 1);
  });
}
