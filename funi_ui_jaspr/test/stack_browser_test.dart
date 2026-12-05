// Stack, Positioned, Align and GestureDetector in a real page (`dart test -p
// chrome`): the places funi_ui_flutter's test expects (funi_ui_flutter_test,
// the same scenario), the gestures of the pointer.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

const _ids = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];

/// The color of the box [id]: found by it in the page.
funi.Color _color(String id) => funi.Color(0xFF0000A1 + _ids.indexOf(id));

funi.Widget _box(String id, {double? width, double? height}) =>
    funi.Container(width: width, height: height, color: _color(id));

funi.Widget _app(funi.Alignment alignment) => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      funi.SizedBox(
        width: 300,
        height: 200,
        child: funi.Stack(
          alignment: alignment,
          children: [
            _box('a', width: 100, height: 60),
            funi.Positioned(
              left: 10,
              top: 20,
              child: _box('b', width: 50, height: 30),
            ),
            funi.Positioned(
              left: 150,
              right: 0,
              bottom: 0,
              child: _box('c', height: 40),
            ),
            funi.Positioned.fill(left: 280, child: _box('d')),
          ],
        ),
      ),
      funi.Stack(
        children: [
          _box('e', width: 120, height: 50),
          _box('f', width: 80, height: 90),
          funi.Positioned(
            left: 100,
            top: 70,
            child: _box('g', width: 40, height: 40),
          ),
        ],
      ),
      funi.SizedBox(
        width: 200,
        height: 100,
        child: funi.Align(
          alignment: const funi.Alignment(0.5, 1),
          child: _box('h', width: 50, height: 20),
        ),
      ),
    ],
  ),
);

web.Element _byColor(String id) {
  final hex = (_color(id).toARGB32() & 0xffffff).toRadixString(16);
  return web.document.querySelector('[style*="#${hex.padLeft(6, '0')}"]')!;
}

/// The rectangles of the boxes relative to their stack (or align box),
/// rounded to 0.1px.
Map<String, List<double>> _rects() {
  final stacks = web.document.querySelectorAll('.funi-stack');
  final s1 = (stacks.item(0)! as web.Element).getBoundingClientRect();
  final s2 = (stacks.item(1)! as web.Element).getBoundingClientRect();
  // The last align box (a stack child at a fraction has one too).
  final aligns = web.document.querySelectorAll('.funi-align');
  final s3 = (aligns.item(aligns.length - 1)! as web.Element)
      .getBoundingClientRect();
  double round(num value) => (value * 10).round() / 10;
  List<double> relative(web.DOMRect rect, web.DOMRect origin) => [
    round(rect.left - origin.left),
    round(rect.top - origin.top),
    round(rect.width),
    round(rect.height),
  ];
  List<double> box(String id, web.DOMRect origin) =>
      relative(_byColor(id).getBoundingClientRect(), origin);
  return {
    for (final id in ['a', 'b', 'c', 'd']) id: box(id, s1),
    for (final id in ['e', 'f', 'g']) id: box(id, s2),
    's2': relative(s2, s2),
    'h': box('h', s3),
  };
}

const _fixed = {
  'b': [10.0, 20, 50, 30],
  'c': [150.0, 160, 150, 40],
  'd': [280.0, 0, 20, 200],
  'e': [0.0, 0, 120, 50],
  'f': [0.0, 0, 80, 90],
  'g': [100.0, 70, 40, 40],
  's2': [0.0, 0, 120, 90],
  'h': [112.5, 80, 50, 20],
};

/// A pointer event of [type] at (10, 10), the main button.
web.PointerEvent _pointer(String type) => web.PointerEvent(
  type,
  web.PointerEventInit(bubbles: true, clientX: 10, clientY: 10, button: 0),
);

void main() {
  for (final (alignment, a) in [
    (funi.Alignment.bottomRight, [200.0, 140, 100, 60]),
    (funi.Alignment.center, [100.0, 70, 100, 60]),
    (const funi.Alignment(0.5, -0.5), [150.0, 35, 100, 60]),
  ]) {
    testClient('the places of a stack at $alignment', (tester) async {
      tester.pumpComponent(funiUiJaspr.component(_app(alignment)));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(_rects(), {'a': a, ..._fixed});
    });
  }

  testClient('GestureDetector: tap, double tap, long press', (tester) async {
    final calls = <String>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.GestureDetector(
                onTap: () => calls.add('tap'),
                onLongPress: () => calls.add('long'),
                child: _box('a', width: 100, height: 40),
              ),
              funi.GestureDetector(
                onTap: () => calls.add('tap2'),
                onDoubleTap: () => calls.add('double'),
                child: _box('b', width: 100, height: 40),
              ),
            ],
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final single = _byColor('a');
    final double = _byColor('b');
    void click(web.Element element) =>
        element.dispatchEvent(web.MouseEvent('click', _bubbles));

    click(single);
    expect(calls, ['tap']);
    // Held 500ms: a long press, and the click that ends it is no tap.
    single.dispatchEvent(_pointer('pointerdown'));
    await Future<void>.delayed(const Duration(milliseconds: 600));
    single.dispatchEvent(_pointer('pointerup'));
    click(single);
    expect(calls, ['tap', 'long']);
    // Released before: a tap.
    single.dispatchEvent(_pointer('pointerdown'));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    single.dispatchEvent(_pointer('pointerup'));
    click(single);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(calls, ['tap', 'long', 'tap']);
    calls.clear();

    // A tap waits for the double tap time.
    click(double);
    expect(calls, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(calls, ['tap2']);
    click(double);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    click(double);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(calls, ['tap2', 'double']);
  });
}

final _bubbles = web.MouseEventInit(bubbles: true);
