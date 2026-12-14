// `Scrollable.ensureVisible` and `Semantics.identifier` with Flutter: what
// funi_ui_jaspr's scrollable_browser_test.dart expects of a page, the same
// scene.
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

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

void main() {
  testWidgets('ensureVisible: its top at the top of the list', (tester) async {
    final target = funi.GlobalKey<_TargetState>();
    await tester.pumpWidget(funiUiFlutter.widget(_app(target)));
    expect(find.text('Ragù'), findsNothing);
    await funi.Scrollable.ensureVisible(target.currentContext!);
    await tester.pump();
    expect(tester.getTopLeft(find.text('Ragù')).dy, 0);
  });

  testWidgets('ensureVisible: animated, centered', (tester) async {
    final target = funi.GlobalKey<_TargetState>();
    await tester.pumpWidget(funiUiFlutter.widget(_app(target)));
    final done = funi.Scrollable.ensureVisible(
      target.currentContext!,
      alignment: 0.5,
      duration: const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    await done;
    // 200 high, 50 for the target: 75 above it.
    expect(tester.getTopLeft(find.text('Ragù')).dy, 75);
  });

  testWidgets('Semantics.identifier: the identifier of the node', (
    tester,
  ) async {
    final target = funi.GlobalKey<_TargetState>();
    await tester.pumpWidget(funiUiFlutter.widget(_app(target)));
    await funi.Scrollable.ensureVisible(target.currentContext!);
    await tester.pump();
    final semantics = tester.widget<m.Semantics>(
      find
          .ancestor(of: find.text('Ragù'), matching: find.byType(m.Semantics))
          .first,
    );
    expect(semantics.properties.identifier, 'part-ragu');
  });
}
