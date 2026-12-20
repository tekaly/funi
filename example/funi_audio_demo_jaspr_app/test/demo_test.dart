// The demo run as the app does (the default backend: the memory one on the
// VM), the feed on the jaspr renderer.
@TestOn('vm')
library;

import 'package:funi_audio_demo/funi_audio_demo.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

void main() {
  testComponents('the feed shows four rows', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(const AudioDemoApp()));
    await tester.pump();
    final labels = [
      for (final element
          in find
              .byComponentPredicate(
                (component) =>
                    component is DomComponent &&
                    (component.classes ?? '').contains('funi-icon-button'),
              )
              .evaluate())
        (element.component as DomComponent).attributes?['aria-label'],
    ];
    expect(labels, [
      'Play Short song',
      'Play Example 1',
      'Play Free test data',
      'Play SoundHelix song',
    ]);
    expect(find.text('Pause the others'), findsOneComponent);
  });
}
