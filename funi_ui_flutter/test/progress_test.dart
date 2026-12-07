// The circular progress indicator of funi on Flutter: Flutter's own, the
// sizes funi_ui_jaspr's progress_browser_test pins (36 x 36 alone, the size
// of its box in a SizedBox); the clipboard through Flutter's, the urls
// through url_launcher.
import 'package:flutter/services.dart'
    show MethodCall, MethodChannel, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/services.dart' as funi;
import 'package:funi_ui/url_launcher.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

void main() {
  testWidgets('Flutter\'s indicator, its size alone and in a box', (
    tester,
  ) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.CircularProgressIndicator(semanticsLabel: 'Loading'),
              funi.SizedBox.square(
                dimension: 18,
                child: funi.CircularProgressIndicator(strokeWidth: 2),
              ),
              funi.CircularProgressIndicator(value: 0.5),
            ],
          ),
        ),
      ),
    );
    final indicators = find.byType(m.CircularProgressIndicator);
    expect(indicators, findsNWidgets(3));
    expect(tester.getSize(indicators.at(0)), const m.Size(36, 36));
    expect(tester.getSize(indicators.at(1)), const m.Size(18, 18));
    final first = tester.widget<m.CircularProgressIndicator>(indicators.at(0));
    expect(first.value, isNull);
    expect(first.semanticsLabel, 'Loading');
    expect(
      tester.widget<m.CircularProgressIndicator>(indicators.at(1)).strokeWidth,
      2,
    );
    expect(
      tester.widget<m.CircularProgressIndicator>(indicators.at(2)).value,
      0.5,
    );
  });

  testWidgets('the clipboard: Flutter\'s', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            copied = (call.arguments as Map)['text'] as String?;
            return null;
          case 'Clipboard.getData':
            return {'text': copied};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      funiUiFlutter.widget(const funi.MaterialApp(home: funi.Text('x'))),
    );
    await funi.Clipboard.setData(const funi.ClipboardData(text: 'a secret'));
    expect(copied, 'a secret');
    expect(
      (await funi.Clipboard.getData(funi.Clipboard.kTextPlain))?.text,
      'a secret',
    );
  });

  testWidgets('launchUrl: url_launcher\'s', (tester) async {
    // The channel of url_launcher when no platform plugin is registered
    // (a test).
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final launched = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'launch') {
        launched.add((call.arguments as Map)['url']);
        return true;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await tester.pumpWidget(
      funiUiFlutter.widget(const funi.MaterialApp(home: funi.Text('x'))),
    );
    expect(await funi.launchUrl(Uri.parse('https://example.com/a')), isTrue);
    expect(await funi.launchUrl(Uri.parse('javascript:alert(1)')), isFalse);
    expect(launched, ['https://example.com/a']);
  });
}
