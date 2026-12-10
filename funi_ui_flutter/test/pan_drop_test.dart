// Drags, cursors and drop targets of funi on Flutter: Flutter's
// GestureDetector pan, MouseRegion and desktop_drop's DropTarget, as
// funi_ui_jaspr's pan_drop_browser_test checks them in html.
import 'package:desktop_drop/desktop_drop.dart' as dd;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/desktop_drop.dart' as funi;
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

void main() {
  testWidgets('a drag reports its start, moves and end', (tester) async {
    final events = <String>[];
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Align(
            alignment: funi.Alignment.topLeft,
            child: funi.GestureDetector(
              onPanStart: (_) => events.add('start'),
              onPanUpdate: (details) => events.add(
                'update ${details.delta.dx.round()},'
                '${details.delta.dy.round()}',
              ),
              onPanEnd: (_) => events.add('end'),
              child: const funi.SizedBox(width: 200, height: 100),
            ),
          ),
        ),
      ),
    );
    final detector = find.byWidgetPredicate(
      (widget) => widget is m.GestureDetector && widget.onPanStart != null,
    );
    expect(detector, findsOneWidget);
    await tester.drag(detector, const m.Offset(60, 30));
    expect(events.first, 'start');
    expect(events.last, 'end');
    // The moves add up to the drag (past the slop with the start
    // behavior of Flutter).
    var dx = 0;
    var dy = 0;
    for (final event in events.where((event) => event.startsWith('update'))) {
      final parts = event.split(' ').last.split(',');
      dx += int.parse(parts[0]);
      dy += int.parse(parts[1]);
    }
    expect(dx, greaterThan(0));
    expect(dy, greaterThan(0));
  });

  testWidgets('no pan recognizer without a pan callback', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.GestureDetector(
            onTap: () {},
            child: const funi.SizedBox(width: 20, height: 20),
          ),
        ),
      ),
    );
    final detectors = tester.widgetList<m.GestureDetector>(
      find.byType(m.GestureDetector),
    );
    expect(detectors.any((detector) => detector.onPanStart != null), isFalse);
  });

  testWidgets('a mouse region sets the cursor', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const funi.MaterialApp(
          home: funi.MouseRegion(
            cursor: funi.SystemMouseCursors.resizeUpLeftDownRight,
            child: funi.SizedBox(width: 20, height: 20),
          ),
        ),
      ),
    );
    final regions = tester.widgetList<m.MouseRegion>(
      find.byType(m.MouseRegion),
    );
    expect(
      regions.map((region) => region.cursor),
      contains(m.SystemMouseCursors.resizeUpLeftDownRight),
    );
  });

  testWidgets('a drop target is desktop_drop\'s', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.DropTarget(
            enable: false,
            onDragDone: (_) {},
            child: const funi.SizedBox(width: 20, height: 20),
          ),
        ),
      ),
    );
    final target = tester.widget<dd.DropTarget>(find.byType(dd.DropTarget));
    expect(target.enable, isFalse);
    expect(target.onDragDone, isNotNull);
    expect(target.onDragEntered, isNull);
  });
}
