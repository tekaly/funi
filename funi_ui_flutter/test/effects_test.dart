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
}
