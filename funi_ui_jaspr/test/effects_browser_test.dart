// Opacity, Transform, IgnorePointer and the implicit animations
// (AnimatedOpacity, AnimatedPositioned) in a real page (`dart test -p
// chrome`): the values funi_ui_flutter's effects_test.dart expects of
// Flutter, the same scenarios. A css transition is read where it is asked
// (paused, its time set), so no test depends on the speed of the machine.
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// Long enough to be caught running on a slow machine.
const _duration = Duration(milliseconds: 2000);
const _ms = 2000.0;

const _ids = ['a', 'o', 't', 's', 'x', 'i', 'u'];

/// The color of the box [id]: found by it in the page.
funi.Color _color(String id) => funi.Color(0xFF0000B1 + _ids.indexOf(id));

funi.Widget _box(String id, {double width = 40, double height = 20}) =>
    funi.Container(width: width, height: height, color: _color(id));

web.HTMLElement _byColor(String id) {
  final hex = (_color(id).toARGB32() & 0xffffff).toRadixString(16);
  return web.document.querySelector('[style*="#${hex.padLeft(6, '0')}"]')!
      as web.HTMLElement;
}

/// A stack of 300 by 200.
funi.Widget _app(List<funi.Widget> children) => funi.MaterialApp(
  home: funi.Align(
    alignment: funi.Alignment.topLeft,
    child: funi.SizedBox(
      width: 300,
      height: 200,
      child: funi.Stack(children: children),
    ),
  ),
);

/// The opacity and the place of a box, set from outside.
class _Scene extends funi.StatefulWidget {
  const _Scene({super.key, this.curve = funi.Curves.linear});

  final funi.Curve curve;

  @override
  funi.State<_Scene> createState() => _SceneState();
}

class _SceneState extends funi.State<_Scene> {
  var opacity = 0.0;
  var left = 0.0;

  void change({double? opacity, double? left}) => setState(() {
    this.opacity = opacity ?? this.opacity;
    this.left = left ?? this.left;
  });

  @override
  funi.Widget build(funi.BuildContext context) => _app([
    funi.AnimatedPositioned(
      left: left,
      top: 10,
      duration: _duration,
      curve: widget.curve,
      child: funi.AnimatedOpacity(
        opacity: opacity,
        duration: _duration,
        curve: widget.curve,
        child: _box('a'),
      ),
    ),
  ]);
}

/// A box 10 from the left edge, then 10 from the right one.
class _Sides extends funi.StatefulWidget {
  const _Sides({super.key});

  @override
  funi.State<_Sides> createState() => _SidesState();
}

class _SidesState extends funi.State<_Sides> {
  var _right = false;

  void toRight() => setState(() => _right = true);

  @override
  funi.Widget build(funi.BuildContext context) => _app([
    funi.AnimatedPositioned(
      left: _right ? null : 10,
      right: _right ? 10 : null,
      top: 10,
      duration: _duration,
      child: _box('a'),
    ),
  ]);
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 60));

web.Element get _stack => web.document.querySelector('.funi-stack')!;

/// The element of the fade (the parent of the box) and of the move (its
/// parent).
web.HTMLElement get _fade => _byColor('a').parentElement! as web.HTMLElement;
web.HTMLElement get _move => _fade.parentElement! as web.HTMLElement;

double get _opacity => double.parse(web.window.getComputedStyle(_fade).opacity);

/// The left of the box in its stack.
double get _left =>
    _byColor('a').getBoundingClientRect().left -
    _stack.getBoundingClientRect().left;

/// The rectangle of the box [id] in its stack, rounded to 0.1px.
List<double> _rect(String id) {
  final rect = _byColor(id).getBoundingClientRect();
  final origin = _stack.getBoundingClientRect();
  double round(num value) => (value * 10).round() / 10;
  return [
    round(rect.left - origin.left),
    round(rect.top - origin.top),
    round(rect.width),
    round(rect.height),
  ];
}

/// The css transitions running on the fade and the move, paused.
List<web.Animation> _paused() {
  final animations = [
    ..._fade.getAnimations().toDart,
    ..._move.getAnimations().toDart,
  ];
  for (final animation in animations) {
    animation.pause();
  }
  return animations;
}

/// Sets every transition at [ms] of its time.
void _seek(List<web.Animation> animations, double ms) {
  for (final animation in animations) {
    animation.currentTime = ms.toJS;
  }
}

/// How long each transition lasts, in ms.
List<double> _durations(List<web.Animation> animations) => [
  for (final animation in animations)
    (animation.effect!.getComputedTiming().duration as JSNumber).toDartDouble,
];

/// A box at 100, 50, scaled around its top left corner and slid, both set
/// from outside.
class _Grow extends funi.StatefulWidget {
  const _Grow({super.key, this.scale = 1, this.curve = funi.Curves.linear});

  final double scale;
  final funi.Curve curve;

  @override
  funi.State<_Grow> createState() => _GrowState();
}

class _GrowState extends funi.State<_Grow> {
  late var scale = widget.scale;
  var offset = funi.Offset.zero;

  void change({double? scale, funi.Offset? offset}) => setState(() {
    this.scale = scale ?? this.scale;
    this.offset = offset ?? this.offset;
  });

  @override
  funi.Widget build(funi.BuildContext context) => _app([
    funi.Positioned(
      left: 100,
      top: 50,
      child: funi.AnimatedScale(
        scale: scale,
        alignment: funi.Alignment.topLeft,
        duration: _duration,
        curve: widget.curve,
        child: funi.AnimatedSlide(
          offset: offset,
          duration: _duration,
          curve: widget.curve,
          child: _box('a'),
        ),
      ),
    ),
  ]);
}

/// Three texts under a default style: one plain, one with a color of its
/// own, one under a second default style.
funi.Widget _texts() => const funi.MaterialApp(
  home: funi.Scaffold(
    body: funi.DefaultTextStyle.merge(
      style: funi.TextStyle(
        fontSize: 20,
        color: funi.Color(0xFF112233),
        fontWeight: funi.FontWeight.w700,
      ),
      child: funi.Column(
        children: [
          funi.Text('plain'),
          funi.Text(
            'own',
            style: funi.TextStyle(color: funi.Color(0xFF445566)),
          ),
          funi.DefaultTextStyle.merge(
            style: funi.TextStyle(fontSize: 12),
            child: funi.Text('nested'),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  testClient('Opacity, Transform, IgnorePointer: as Flutter', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.Positioned(
            left: 0,
            top: 0,
            child: funi.Opacity(opacity: 0.25, child: _box('o')),
          ),
          funi.Positioned(
            left: 100,
            top: 50,
            child: funi.Transform.translate(
              offset: const funi.Offset(10, -5),
              child: _box('t'),
            ),
          ),
          funi.Positioned(
            left: 200,
            top: 100,
            child: funi.Transform.scale(
              scale: 2,
              alignment: funi.Alignment.topLeft,
              child: _box('s'),
            ),
          ),
          funi.Positioned(
            left: 0,
            top: 150,
            child: funi.Transform.scale(scaleX: 0.5, child: _box('x')),
          ),
          funi.Positioned.fill(child: _box('u', width: 300, height: 200)),
          funi.Positioned.fill(
            child: funi.IgnorePointer(
              child: _box('i', width: 300, height: 200),
            ),
          ),
        ]),
      ),
    );
    await _settle();
    expect(
      web.window.getComputedStyle(_byColor('o').parentElement!).opacity,
      '0.25',
    );
    // What is painted (the layout places are 100,50 and 200,100).
    expect(_rect('t'), [110, 45, 40, 20]);
    expect(_rect('s'), [200, 100, 80, 40]);
    // Scaled around its center: 40 wide becomes 20, in the middle.
    expect(_rect('x'), [10, 150, 20, 20]);
    // The pointer goes through the ignored box to the one under it.
    final origin = _stack.getBoundingClientRect();
    final hit = web.document.elementFromPoint(
      origin.left + 150,
      origin.top + 190,
    );
    expect(hit, _byColor('u'));
  });

  testClient('a first build is in place at once', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.AnimatedPositioned(
            left: 120,
            top: 10,
            duration: _duration,
            child: funi.AnimatedOpacity(
              opacity: 0.8,
              duration: _duration,
              child: _box('a'),
            ),
          ),
        ]),
      ),
    );
    await _settle();
    expect(_opacity, closeTo(0.8, 1e-6));
    expect(_left, 120);
    expect(_paused(), isEmpty);
  });

  testClient('halfway, a linear change is halfway', (tester) async {
    final key = funi.GlobalKey<_SceneState>();
    tester.pumpComponent(funiUiJaspr.component(_Scene(key: key)));
    await _settle();
    expect([_opacity, _left], [0.0, 0.0]);
    expect(_paused(), isEmpty);
    key.currentState!.change(opacity: 1, left: 200);
    await _settle();
    final animations = _paused();
    // One for the opacity, one for the left.
    expect(animations, hasLength(2));
    expect(_durations(animations), [_ms, _ms]);
    _seek(animations, _ms / 2);
    expect(_opacity, closeTo(0.5, 1e-6));
    expect(_left, closeTo(100, 1e-3));
    _seek(animations, _ms);
    expect([_opacity, _left], [1.0, 200.0]);
  });

  for (final curve in [
    funi.Curves.ease,
    funi.Curves.easeIn,
    funi.Curves.easeOut,
    funi.Curves.easeInOut,
  ]) {
    testClient('halfway, an eased change is where $curve says', (tester) async {
      final key = funi.GlobalKey<_SceneState>();
      tester.pumpComponent(
        funiUiJaspr.component(_Scene(key: key, curve: curve)),
      );
      await _settle();
      key.currentState!.change(opacity: 1, left: 200);
      await _settle();
      final animations = _paused();
      expect(animations, hasLength(2));
      for (final percent in [25, 50, 75]) {
        _seek(animations, _ms * percent / 100);
        // The value of the same curve in Flutter (funi's own computation
        // is Flutter's, within its 0.001 bound).
        final value = curve.transform(percent / 100);
        expect(_opacity, closeTo(value, 0.005), reason: '$percent%');
        expect(_left, closeTo(200 * value, 1), reason: '$percent%');
      }
    });
  }

  testClient('a change during a change starts from where it is', (
    tester,
  ) async {
    final key = funi.GlobalKey<_SceneState>();
    tester.pumpComponent(funiUiJaspr.component(_Scene(key: key)));
    await _settle();
    key.currentState!.change(opacity: 1, left: 200);
    await _settle();
    _seek(_paused(), _ms / 2);
    // At 0.5 and 100: now to a third value.
    key.currentState!.change(opacity: 0.25, left: 20);
    await _settle();
    final animations = _paused();
    expect(animations, hasLength(2));
    _seek(animations, 0);
    expect(_opacity, closeTo(0.5, 1e-6));
    expect(_left, closeTo(100, 1e-3));
    // The whole duration again, from there.
    expect(_durations(animations), [_ms, _ms]);
    _seek(animations, _ms / 2);
    expect(_opacity, closeTo(0.375, 1e-6));
    expect(_left, closeTo(60, 1e-3));
    _seek(animations, _ms);
    expect([_opacity, _left], [0.25, 20.0]);
  });

  testClient('back to the value it was leaving: from where it is, sooner', (
    tester,
  ) async {
    // Where css and Flutter differ: Flutter takes the whole duration
    // again, css the time already spent.
    final key = funi.GlobalKey<_SceneState>();
    tester.pumpComponent(funiUiJaspr.component(_Scene(key: key)));
    await _settle();
    key.currentState!.change(opacity: 1, left: 200);
    await _settle();
    _seek(_paused(), _ms / 4);
    key.currentState!.change(opacity: 0, left: 0);
    await _settle();
    final animations = _paused();
    expect(animations, hasLength(2));
    _seek(animations, 0);
    expect(_opacity, closeTo(0.25, 1e-6));
    expect(_left, closeTo(50, 1e-3));
    expect(_durations(animations), [closeTo(_ms / 4, 1), closeTo(_ms / 4, 1)]);
  });

  testClient('two changes before a frame are one move to the last', (
    tester,
  ) async {
    final key = funi.GlobalKey<_SceneState>();
    tester.pumpComponent(funiUiJaspr.component(_Scene(key: key)));
    await _settle();
    key.currentState!.change(opacity: 0.3, left: 150);
    key.currentState!.change(opacity: 1, left: 200);
    await _settle();
    final animations = _paused();
    expect(animations, hasLength(2));
    _seek(animations, _ms / 2);
    expect(_opacity, closeTo(0.5, 1e-6));
    expect(_left, closeTo(100, 1e-3));
    _seek(animations, _ms);
    expect([_opacity, _left], [1.0, 200.0]);
  });

  testClient('a distance from or to null jumps', (tester) async {
    final key = funi.GlobalKey<_SidesState>();
    tester.pumpComponent(funiUiJaspr.component(_Sides(key: key)));
    await _settle();
    expect(_rect('a'), [10, 10, 40, 20]);
    key.currentState!.toRight();
    await _settle();
    expect(
      (_byColor('a').parentElement! as web.HTMLElement).getAnimations().toDart,
      isEmpty,
    );
    // 300 wide, 40 wide box, 10 from the right.
    expect(_rect('a'), [250, 10, 40, 20]);
  });

  testClient('AnimatedScale: at once first, then where the curve says', (
    tester,
  ) async {
    final key = funi.GlobalKey<_GrowState>();
    tester.pumpComponent(
      funiUiJaspr.component(
        _Grow(key: key, scale: 0.5, curve: funi.Curves.easeOut),
      ),
    );
    await _settle();
    // The first build: scaled at once, around its top left corner.
    expect(_rect('a'), [100, 50, 20, 10]);
    expect(_move.getAnimations().toDart, isEmpty);
    key.currentState!.change(scale: 1.5);
    await _settle();
    final animations = _paused();
    expect(_durations(animations), [_ms]);
    _seek(animations, _ms / 2);
    final scale = 0.5 + funi.Curves.easeOut.transform(0.5);
    expect(_rect('a').sublist(0, 2), [100, 50]);
    expect(_rect('a')[2], closeTo(40 * scale, 0.25));
    expect(_rect('a')[3], closeTo(20 * scale, 0.25));
    _seek(animations, _ms);
    expect(_rect('a'), [100, 50, 60, 30]);
  });

  testClient('AnimatedSlide: in sizes of its child', (tester) async {
    final key = funi.GlobalKey<_GrowState>();
    tester.pumpComponent(funiUiJaspr.component(_Grow(key: key)));
    await _settle();
    expect(_rect('a'), [100, 50, 40, 20]);
    // One width to the right, half a height down.
    key.currentState!.change(offset: const funi.Offset(1, 0.5));
    await _settle();
    final animations = _paused();
    expect(_durations(animations), [_ms]);
    _seek(animations, _ms / 2);
    expect(_rect('a'), [120, 55, 40, 20]);
    _seek(animations, _ms);
    expect(_rect('a'), [140, 60, 40, 20]);
  });

  testClient('DefaultTextStyle.merge: the texts below, field by field', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_texts()));
    await _settle();
    List<String> fields(String text) {
      final spans = web.document.querySelectorAll('span');
      for (var i = 0; i < spans.length; i++) {
        final span = spans.item(i)! as web.Element;
        if (span.textContent == text && span.children.length == 0) {
          final style = web.window.getComputedStyle(span);
          return [style.fontSize, style.color, style.fontWeight];
        }
      }
      throw StateError('No text $text');
    }

    expect(fields('plain'), ['20px', 'rgb(17, 34, 51)', '700']);
    expect(fields('own'), ['20px', 'rgb(68, 85, 102)', '700']);
    expect(fields('nested'), ['12px', 'rgb(17, 34, 51)', '700']);
  });
}
