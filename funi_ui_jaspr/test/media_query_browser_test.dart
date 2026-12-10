// Less motion asked by the system, in a real page (`dart test -p chrome`):
// `prefers-reduced-motion` read by the media query of the app and followed,
// and the css that stops the implicit animations then. What
// funi_ui_flutter's tests expect of Flutter's accessibility features.
//
// A page cannot change what its browser says of the system: the test puts
// its own answer in place of `window.matchMedia` for this one query.
@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

const _query = '(prefers-reduced-motion: reduce)';

/// The answer of the page to [_query], set by a test and restored at its
/// end: an event target with a `matches`, as a media query list.
class _Motion {
  _Motion({bool matches = false}) {
    final window = web.window as JSObject;
    final browser = window.getProperty<JSFunction>('matchMedia'.toJS);
    _list.setProperty('matches'.toJS, matches.toJS);
    window.setProperty(
      'matchMedia'.toJS,
      ((JSString query) => query.toDart == _query
              ? _list
              : browser.callAsFunction(window, query))
          .toJS,
    );
    addTearDown(() => window.setProperty('matchMedia'.toJS, browser));
  }

  final _list = web.EventTarget() as JSObject;

  /// Changes the answer, and tells who listens, as the browser does when
  /// the setting of the system changes.
  set matches(bool value) {
    _list.setProperty('matches'.toJS, value.toJS);
    (_list as web.EventTarget).dispatchEvent(web.Event('change'));
  }
}

/// Whether less motion is asked, as a text.
class _MotionProbe extends funi.StatelessWidget {
  const _MotionProbe();

  @override
  funi.Widget build(funi.BuildContext context) => funi.Text(
    'less motion ${funi.MediaQuery.disableAnimationsOf(context)} '
    '${funi.MediaQuery.maybeDisableAnimationsOf(context)}',
  );
}

const _app = funi.MaterialApp(home: _MotionProbe());

String? _text() => web.document.body!.textContent;

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  testClient('less motion asked by the system: read, followed', (tester) async {
    final motion = _Motion();
    tester.pumpComponent(funiUiJaspr.component(_app));
    await _settle();
    expect(_text(), contains('less motion false false'));
    motion.matches = true;
    await _settle();
    expect(_text(), contains('less motion true true'));
    motion.matches = false;
    await _settle();
    expect(_text(), contains('less motion false false'));
  });

  testClient('asked before the page starts: known at its first build', (
    tester,
  ) async {
    _Motion(matches: true);
    tester.pumpComponent(funiUiJaspr.component(_app));
    expect(_text(), contains('less motion true true'));
  });

  testClient('what this browser says', (tester) async {
    final asked = web.window.matchMedia(_query).matches;
    tester.pumpComponent(funiUiJaspr.component(_app));
    expect(_text(), contains('less motion $asked $asked'));
  });

  testClient('the css of the page stops the implicit animations then', (
    tester,
  ) async {
    const duration = Duration(milliseconds: 300);
    const box = funi.SizedBox(width: 10, height: 10);
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.Stack(
            children: [
              funi.AnimatedPositioned(left: 0, duration: duration, child: box),
              funi.AnimatedOpacity(opacity: 1, duration: duration, child: box),
              funi.AnimatedScale(scale: 1, duration: duration, child: box),
              funi.AnimatedSlide(
                offset: funi.Offset.zero,
                duration: duration,
                child: box,
              ),
              // Not animations: nothing to stop.
              funi.Opacity(opacity: 1, child: box),
              funi.Transform.scale(scale: 1, child: box),
            ],
          ),
        ),
      ),
    );
    final animated = web.document.querySelectorAll('.funi-implicit');
    expect(animated.length, 4);
    for (var index = 0; index < animated.length; index++) {
      final element = animated.item(index)! as web.HTMLElement;
      expect(element.style.getPropertyValue('transition'), contains('300ms'));
    }
    // The rule of the page for these boxes, under the media query.
    final rules = <String>[];
    final sheets = web.document.styleSheets;
    for (var index = 0; index < sheets.length; index++) {
      final list = sheets.item(index)!.cssRules;
      for (var at = 0; at < list.length; at++) {
        final rule = list.item(at)!;
        if (rule.isA<web.CSSMediaRule>() &&
            (rule as web.CSSMediaRule).conditionText == _query) {
          rules.add(rule.cssText.replaceAll(RegExp(r'\s+'), ' '));
        }
      }
    }
    const rule =
        '@media $_query { '
        '.funi-implicit { transition-duration: 0s !important; } }';
    expect(rules, [rule]);
  });
}
