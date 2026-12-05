# funi-ui-flutter-test: more examples

Examples of the [funi-ui-flutter-test](../SKILL.md) skill, each a complete file.

## A router app: the back button, a url opened, a link followed

```dart
import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/link.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

class PathParser extends funi.RouteInformationParser<Uri> {
  const PathParser();

  @override
  Future<Uri> parseRouteInformation(funi.RouteInformation routeInformation) =>
      funi.SynchronousFuture(routeInformation.uri);

  @override
  funi.RouteInformation restoreRouteInformation(Uri configuration) =>
      funi.RouteInformation(uri: configuration);
}

class PathDelegate extends funi.RouterDelegate<Uri> with funi.ChangeNotifier {
  Uri _location = Uri(path: '/');

  @override
  Uri get currentConfiguration => _location;

  @override
  Future<void> setNewRoutePath(Uri configuration) {
    _location = configuration;
    return funi.SynchronousFuture<void>(null);
  }

  @override
  Future<bool> popRoute() {
    if (_location.path == '/') {
      return funi.SynchronousFuture(false);
    }
    _location = Uri(path: '/');
    notifyListeners();
    return funi.SynchronousFuture(true);
  }

  @override
  funi.Widget build(funi.BuildContext context) => funi.Column(
    children: [
      funi.Text('screen $_location'),
      funi.Link(
        uri: Uri(path: '/b'),
        builder: (context, followLink) => funi.TextButton(
          onPressed: followLink,
          child: const funi.Text('to b'),
        ),
      ),
    ],
  );
}

/// A navigation message of the platform.
Future<void> platform(WidgetTester tester, MethodCall call) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    SystemChannels.navigation.codec.encodeMethodCall(call),
    (_) {},
  );
  await tester.pump();
}

void main() {
  testWidgets('routes', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp.router(
          routerDelegate: PathDelegate(),
          routeInformationParser: const PathParser(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('screen /'), findsOneWidget);

    // A url opened by the platform (a deep link, a browser forward).
    await platform(
      tester,
      const MethodCall('pushRouteInformation', {
        'location': '/a',
        'state': null,
      }),
    );
    expect(find.text('screen /a'), findsOneWidget);

    // The system back button.
    await platform(tester, const MethodCall('popRoute'));
    expect(find.text('screen /'), findsOneWidget);

    // A link to a route: delivered out of the fake async zone.
    await tester.tap(find.text('to b'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('screen /b'), findsOneWidget);
  });
}
```
