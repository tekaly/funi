// Opacity, Transform, IgnorePointer and the implicit animations
// (AnimatedOpacity, AnimatedPositioned) with Flutter: what
// funi_ui_jaspr's effects_browser_test.dart expects of css, the same
// scenarios.
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:funi_ui_flutter/src/values.dart' show flutterCurve;
import 'package:material_ui/material_ui.dart' as m;

const _duration = Duration(milliseconds: 200);
const _half = Duration(milliseconds: 100);

/// The Flutter key of the funi key of [id].
m.Key _key(String id) => m.ValueKey<funi.Key>(funi.ValueKey(id));

funi.Widget _box(String id, {double width = 40, double height = 20}) =>
    funi.Container(
      key: funi.ValueKey(id),
      width: width,
      height: height,
      color: const funi.Color(0xFF3157D5),
    );

/// A stack of 300 by 200 at the top left of the screen.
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
  // The fade of the box: the nearest one above it (the route of the app
  // has its own).
  double opacityOf(WidgetTester tester) => tester
      .widget<m.FadeTransition>(
        find
            .ancestor(
              of: find.byKey(_key('a')),
              matching: find.byType(m.FadeTransition),
            )
            .first,
      )
      .opacity
      .value;
  double leftOf(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_key('a'))).dx;

  Future<_SceneState> pumpScene(
    WidgetTester tester, {
    funi.Curve curve = funi.Curves.linear,
  }) async {
    final key = funi.GlobalKey<_SceneState>();
    await tester.pumpWidget(
      funiUiFlutter.widget(_Scene(key: key, curve: curve)),
    );
    return key.currentState!;
  }

  test('the curves are Flutter\'s', () {
    expect(flutterCurve(funi.Curves.linear), m.Curves.linear);
    for (final (curve, flutter) in [
      (funi.Curves.linear, m.Curves.linear),
      (funi.Curves.ease, m.Curves.ease),
      (funi.Curves.easeIn, m.Curves.easeIn),
      (funi.Curves.easeOut, m.Curves.easeOut),
      (funi.Curves.easeInOut, m.Curves.easeInOut),
    ]) {
      for (var i = 0; i <= 20; i++) {
        final t = i / 20;
        // funi's own value, and the Flutter curve the renderer runs.
        expect(curve.transform(t), closeTo(flutter.transform(t), 1e-9));
        expect(
          flutterCurve(curve).transform(t),
          closeTo(flutter.transform(t), 1e-9),
        );
      }
    }
  });

  testWidgets('Opacity, Transform, IgnorePointer: the Flutter widgets', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      funiUiFlutter.widget(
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
          funi.Positioned.fill(
            child: funi.GestureDetector(
              key: const funi.ValueKey('under'),
              onTap: () => taps++,
              child: const funi.SizedBox(width: 300, height: 200),
            ),
          ),
          funi.Positioned.fill(
            child: funi.IgnorePointer(
              child: funi.GestureDetector(
                onTap: () => taps += 100,
                child: _box('i', width: 300, height: 200),
              ),
            ),
          ),
        ]),
      ),
    );
    expect(tester.widget<m.Opacity>(find.byType(m.Opacity)).opacity, 0.25);
    // What is painted (the layout places are 100,50 and 200,100).
    expect(
      tester.getRect(find.byKey(_key('t'))),
      const m.Rect.fromLTWH(110, 45, 40, 20),
    );
    expect(
      tester.getRect(find.byKey(_key('s'))),
      const m.Rect.fromLTWH(200, 100, 80, 40),
    );
    // Scaled around its center: 40 wide becomes 20, in the middle.
    expect(
      tester.getRect(find.byKey(_key('x'))),
      const m.Rect.fromLTWH(10, 150, 20, 20),
    );
    // The pointer goes through the ignored box to the one under it.
    await tester.tapAt(const m.Offset(150, 190));
    expect(taps, 1);
  });

  testWidgets('a first build is in place at once', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.Builder(
          builder: (context) => _app([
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
      ),
    );
    expect(opacityOf(tester), closeTo(0.8, 1e-9));
    expect(leftOf(tester), 120);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('halfway, a linear change is halfway', (tester) async {
    final scene = await pumpScene(tester);
    expect([opacityOf(tester), leftOf(tester)], [0.0, 0.0]);
    scene.change(opacity: 1, left: 200);
    await tester.pump();
    await tester.pump(_half);
    expect(opacityOf(tester), closeTo(0.5, 1e-9));
    expect(leftOf(tester), closeTo(100, 1e-9));
    await tester.pump(_half);
    expect([opacityOf(tester), leftOf(tester)], [1.0, 200.0]);
    // The controller stops on the frame after its last value.
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('less motion asked by the system: a twentieth of the time', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final scene = await pumpScene(tester);
    scene.change(opacity: 1, left: 200);
    await tester.pump();
    // Flutter runs it in 10 ms instead of 200 (the css of funi_ui_jaspr
    // stops the transition): over long before the half of its time.
    await tester.pump(const Duration(milliseconds: 10));
    expect([opacityOf(tester), leftOf(tester)], [1.0, 200.0]);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('halfway, an eased change is where its curve says', (
    tester,
  ) async {
    for (final curve in [
      funi.Curves.ease,
      funi.Curves.easeIn,
      funi.Curves.easeOut,
      funi.Curves.easeInOut,
    ]) {
      final scene = await pumpScene(tester, curve: curve);
      scene.change(opacity: 1, left: 200);
      await tester.pump();
      for (final percent in [25, 50, 75]) {
        await tester.pump(_duration * 0.25);
        final value = curve.transform(percent / 100);
        expect(opacityOf(tester), closeTo(value, 1e-6), reason: '$curve');
        expect(leftOf(tester), closeTo(200 * value, 1e-4), reason: '$curve');
      }
      await tester.pumpAndSettle();
      // A new scene for the next curve.
      await tester.pumpWidget(const m.SizedBox());
    }
  });

  testWidgets('a change during a change starts from where it is', (
    tester,
  ) async {
    final scene = await pumpScene(tester);
    scene.change(opacity: 1, left: 200);
    await tester.pump();
    await tester.pump(_half);
    // At 0.5 and 100: now to a third value.
    scene.change(opacity: 0.25, left: 20);
    await tester.pump();
    expect(opacityOf(tester), closeTo(0.5, 1e-9));
    expect(leftOf(tester), closeTo(100, 1e-9));
    // The whole duration again, from there.
    await tester.pump(_half);
    expect(opacityOf(tester), closeTo(0.375, 1e-9));
    expect(leftOf(tester), closeTo(60, 1e-9));
    await tester.pump(_half);
    expect([opacityOf(tester), leftOf(tester)], [0.25, 20.0]);
    // The controller stops on the frame after its last value.
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('two changes before a frame are one move to the last', (
    tester,
  ) async {
    final scene = await pumpScene(tester);
    scene.change(opacity: 0.3, left: 150);
    scene.change(opacity: 1, left: 200);
    await tester.pump();
    await tester.pump(_half);
    expect(opacityOf(tester), closeTo(0.5, 1e-9));
    expect(leftOf(tester), closeTo(100, 1e-9));
    await tester.pump(_half);
    expect([opacityOf(tester), leftOf(tester)], [1.0, 200.0]);
  });

  testWidgets('a distance from or to null jumps', (tester) async {
    final key = funi.GlobalKey<_SidesState>();
    await tester.pumpWidget(funiUiFlutter.widget(_Sides(key: key)));
    expect(leftOf(tester), 10);
    key.currentState!.toRight();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    // 300 wide, 40 wide box, 10 from the right.
    expect(leftOf(tester), 250);
  });

  testWidgets('AnimatedScale: at once first, then where the curve says', (
    tester,
  ) async {
    final key = funi.GlobalKey<_GrowState>();
    await tester.pumpWidget(
      funiUiFlutter.widget(
        _Grow(key: key, scale: 0.5, curve: funi.Curves.easeOut),
      ),
    );
    m.Rect rect() => tester.getRect(find.byKey(_key('a')));
    // The first build: scaled at once, around its top left corner.
    expect(rect(), const m.Rect.fromLTWH(100, 50, 20, 10));
    key.currentState!.change(scale: 1.5);
    await tester.pump();
    await tester.pump(_half);
    final scale = 0.5 + funi.Curves.easeOut.transform(0.5);
    expect(rect().topLeft, const m.Offset(100, 50));
    expect(rect().width, closeTo(40 * scale, 1e-6));
    expect(rect().height, closeTo(20 * scale, 1e-6));
    await tester.pump(_half);
    expect(rect(), const m.Rect.fromLTWH(100, 50, 60, 30));
  });

  testWidgets('AnimatedSlide: in sizes of its child', (tester) async {
    final key = funi.GlobalKey<_GrowState>();
    await tester.pumpWidget(funiUiFlutter.widget(_Grow(key: key)));
    m.Rect rect() => tester.getRect(find.byKey(_key('a')));
    expect(rect(), const m.Rect.fromLTWH(100, 50, 40, 20));
    // One width to the right, half a height down.
    key.currentState!.change(offset: const funi.Offset(1, 0.5));
    await tester.pump();
    await tester.pump(_half);
    expect(rect(), const m.Rect.fromLTWH(120, 55, 40, 20));
    await tester.pump(_half);
    expect(rect(), const m.Rect.fromLTWH(140, 60, 40, 20));
    // Back while it has not moved: from where it is.
    key.currentState!.change(offset: const funi.Offset(0, 0.5));
    await tester.pump();
    await tester.pump(_half);
    expect(rect(), const m.Rect.fromLTWH(120, 60, 40, 20));
  });

  testWidgets('DefaultTextStyle.merge: the texts below, field by field', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(_texts()));
    // The style a text is painted with: the default one, then its own.
    m.TextStyle styleOf(String text) {
      final rich = tester.widget<m.RichText>(
        find.descendant(of: find.text(text), matching: find.byType(m.RichText)),
      );
      final span = rich.text as m.TextSpan;
      final inner = span.children?.firstOrNull?.style;
      return inner == null ? span.style! : span.style!.merge(inner);
    }

    List<Object?> fields(String text) {
      final style = styleOf(text);
      return [
        style.fontSize,
        style.color!.toARGB32() & 0xffffff,
        style.fontWeight!.value,
      ];
    }

    expect(fields('plain'), [20.0, 0x112233, 700]);
    expect(fields('own'), [20.0, 0x445566, 700]);
    expect(fields('nested'), [12.0, 0x112233, 700]);
  });
}
