import 'package:meta/meta.dart';

import 'foundation.dart';
import 'framework.dart';

/// Where the app is, as a Flutter `RouteInformation`: the path (and query)
/// of its url, `/actualites/42` (shown as `#/actualites/42` on the web).
@immutable
class RouteInformation {
  /// Creates a route information.
  const RouteInformation({required this.uri, this.state});

  /// The location: a path, a query, no origin.
  final Uri uri;

  /// The history state (unused by the web renderers so far).
  final Object? state;

  @override
  String toString() => 'RouteInformation($uri)';
}

/// Turns a location into the configuration of the app and back, as a
/// Flutter `RouteInformationParser`: the url of each screen.
abstract class RouteInformationParser<T> {
  /// Const constructor for subclasses.
  const RouteInformationParser();

  /// The configuration of a location (on start, on a browser back or
  /// forward, on a url typed in); return a [SynchronousFuture] to build
  /// it at once.
  Future<T> parseRouteInformation(RouteInformation routeInformation);

  /// The location of a configuration, shown in the url; null to leave the
  /// url as it is.
  RouteInformation? restoreRouteInformation(T configuration) => null;
}

/// Holds the configuration of the app (the current screen) and builds it,
/// as a Flutter `RouterDelegate`: give it to `MaterialApp.router`.
///
/// It notifies its listeners when the app moves to another screen: the
/// renderer then rebuilds it and shows the url of [currentConfiguration]
/// (a new browser history entry on the web).
abstract class RouterDelegate<T> extends Listenable {
  /// The first configuration, parsed from the url the app starts with.
  Future<void> setInitialRoutePath(T configuration) =>
      setNewRoutePath(configuration);

  /// A configuration parsed from a new url (a browser back or forward, a
  /// url typed in): show it.
  Future<void> setNewRoutePath(T configuration);

  /// The system back button (Android): true when handled, false to leave
  /// the app.
  Future<bool> popRoute();

  /// The configuration shown, its url restored by the parser.
  T? get currentConfiguration => null;

  /// The app for the current configuration.
  Widget build(BuildContext context);
}
