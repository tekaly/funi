import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/link.dart' as funi;

/// A router app whose configuration is its location: a screen saying it
/// (`screen /b?x=1`), with a link to `/` and one to `/b`.
funi.Widget testRouterApp() => funi.MaterialApp.router(
  routerDelegate: TestRouterDelegate(),
  routeInformationParser: const TestRouteParser(),
);

/// The location as the configuration.
class TestRouteParser extends funi.RouteInformationParser<Uri> {
  const TestRouteParser();

  @override
  Future<Uri> parseRouteInformation(funi.RouteInformation routeInformation) =>
      funi.SynchronousFuture(routeInformation.uri);

  @override
  funi.RouteInformation restoreRouteInformation(Uri configuration) =>
      funi.RouteInformation(uri: configuration);
}

/// Shows its location.
class TestRouterDelegate extends funi.RouterDelegate<Uri>
    with funi.ChangeNotifier {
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
      for (final (label, path) in [('to a', '/'), ('to b', '/b')])
        funi.Link(
          uri: Uri.parse(path),
          builder: (context, followLink) => funi.Text(label),
        ),
    ],
  );
}
