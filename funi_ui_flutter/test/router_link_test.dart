// A link of a router app to one of its routes: url_launcher's Link pushes
// the route to the router (no page loaded), as the html renderer does.
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/link.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

class _Parser extends funi.RouteInformationParser<Uri> {
  const _Parser();

  @override
  Future<Uri> parseRouteInformation(funi.RouteInformation routeInformation) =>
      funi.SynchronousFuture(routeInformation.uri);

  @override
  funi.RouteInformation restoreRouteInformation(Uri configuration) =>
      funi.RouteInformation(uri: configuration);
}

class _Delegate extends funi.RouterDelegate<Uri> with funi.ChangeNotifier {
  Uri _location = Uri(path: '/');

  @override
  Uri get currentConfiguration => _location;

  @override
  Future<void> setNewRoutePath(Uri configuration) {
    _location = configuration;
    notifyListeners();
    return funi.SynchronousFuture<void>(null);
  }

  @override
  Future<bool> popRoute() => funi.SynchronousFuture(false);

  @override
  funi.Widget build(funi.BuildContext context) => funi.Column(
    children: [
      funi.Text('screen $_location'),
      for (final (label, path) in [('to a', '/'), ('to b', '/b?x=1')])
        funi.Link(
          uri: Uri.parse(path),
          builder: (context, followLink) =>
              funi.TextButton(onPressed: followLink, child: funi.Text(label)),
        ),
    ],
  );
}

/// Taps the link [label]: url_launcher hands the route to the engine's
/// navigation channel, delivered out of the fake async zone of the test.
Future<void> follow(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a link to a route of the app: the router shows it', (
    tester,
  ) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp.router(
          routerDelegate: _Delegate(),
          routeInformationParser: const _Parser(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('screen /'), findsOneWidget);
    await follow(tester, 'to b');
    expect(find.text('screen /b?x=1'), findsOneWidget);
    await follow(tester, 'to a');
    expect(find.text('screen /'), findsOneWidget);
  });
}
