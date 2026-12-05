// jaspr_test's component tester: the VM only (run_ci also runs chrome).
@TestOn('vm')
library;

import 'package:funi_counter/funi_counter.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

void main() {
  testComponents('Counter increments', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(const CounterApp()));

    expect(find.text('Funi Counter Home Page'), findsOneComponent);
    expect(find.text('0'), findsOneComponent);
    expect(find.text('1'), findsNothing);

    await tester.click(find.tag('button'));

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneComponent);
  });
}
