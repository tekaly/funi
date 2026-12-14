// `Scrollable.ensureVisible` and `Semantics.identifier` in a real page
// (`dart test -p chrome`): what funi_ui_flutter's scrollable_test.dart
// expects of Flutter, the same scene.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// A box whose context the test scrolls to.
class _Target extends funi.StatefulWidget {
  const _Target({super.key});

  @override
  funi.State<_Target> createState() => _TargetState();
}

class _TargetState extends funi.State<_Target> {
  @override
  funi.Widget build(funi.BuildContext context) => const funi.Semantics(
    identifier: 'part-ragu',
    child: funi.SizedBox(height: 50, child: funi.Text('Ragù')),
  );
}

/// A list of 200 by 200 at the corner of the window: 300 above the target
/// (50 high), 600 below.
funi.Widget _app(funi.GlobalKey<_TargetState> target) => funi.MaterialApp(
  home: funi.Align(
    alignment: funi.Alignment.topLeft,
    child: funi.SizedBox(
      width: 200,
      height: 200,
      child: funi.ListView(
        children: [
          const funi.SizedBox(height: 300),
          _Target(key: target),
          const funi.SizedBox(height: 600),
        ],
      ),
    ),
  ),
);

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 60));

/// The top of the target in its list.
double _top() {
  final part = web.document.getElementById('part-ragu')!;
  final list = part.parentElement!;
  var scroller = list;
  while (scroller.scrollHeight <= scroller.clientHeight) {
    scroller = scroller.parentElement!;
  }
  return part.getBoundingClientRect().top -
      scroller.getBoundingClientRect().top;
}

void main() {
  testClient('ensureVisible: its top at the top of the list', (tester) async {
    final target = funi.GlobalKey<_TargetState>();
    tester.pumpComponent(funiUiJaspr.component(_app(target)));
    await _settle();
    expect(_top(), closeTo(300, 0.5));
    await funi.Scrollable.ensureVisible(target.currentContext!);
    await _settle();
    expect(_top(), closeTo(0, 0.5));
  });

  testClient('ensureVisible: centered', (tester) async {
    final target = funi.GlobalKey<_TargetState>();
    tester.pumpComponent(funiUiJaspr.component(_app(target)));
    await _settle();
    // No duration: a jump, measured at once.
    await funi.Scrollable.ensureVisible(target.currentContext!, alignment: 0.5);
    await _settle();
    // 200 high, 50 for the target: 75 above it.
    expect(_top(), closeTo(75, 0.5));
  });
}
