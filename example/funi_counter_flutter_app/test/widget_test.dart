import 'package:flutter_test/flutter_test.dart';
import 'package:funi_counter/funi_counter.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Counter increments', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(const CounterApp()));

    expect(find.text('Funi Counter Home Page'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
