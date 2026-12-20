import 'package:flutter_test/flutter_test.dart';
import 'package:funi_audio_demo/funi_audio_demo.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

void main() {
  // The default backend of the VM: the memory one, no plugin called.
  testWidgets('The feed shows four rows', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(const AudioDemoApp()));
    await tester.pump();

    expect(find.text('Pause the others'), findsOneWidget);
    for (final title in [
      'Short song',
      'Example 1',
      'Free test data',
      'SoundHelix song',
    ]) {
      expect(find.text(title), findsOneWidget);
      expect(find.byTooltip('Play $title'), findsOneWidget);
    }
  });
}
