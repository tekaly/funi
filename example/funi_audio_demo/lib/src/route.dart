import 'package:funi_ui/funi_ui_material.dart';

import 'tracks.dart';

/// Where the demo is: the feed (`/`) or a track page (`/t/<id>`).
class AudioDemoRoute {
  /// The feed.
  const AudioDemoRoute.feed() : trackId = null;

  /// The page of the track [trackId].
  const AudioDemoRoute.track(String this.trackId);

  /// The route of a url path, null when unknown (an unknown track
  /// included).
  static AudioDemoRoute? fromPath(String path) {
    final segments = Uri(
      path: path,
    ).pathSegments.where((segment) => segment.isNotEmpty).toList();
    switch (segments) {
      case []:
        return const AudioDemoRoute.feed();
      case ['t', final id] when demoTrackOf(id) != null:
        return AudioDemoRoute.track(id);
    }
    return null;
  }

  /// The id of the track of the page, null for the feed.
  final String? trackId;

  /// Its url path.
  String get path => trackId == null ? '/' : '/t/$trackId';

  /// Its url, relative to the app.
  Uri get uri => Uri(path: path);

  @override
  bool operator ==(Object other) =>
      other is AudioDemoRoute && other.path == path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'AudioDemoRoute($path)';
}

/// The url of each route: its path (`/t/example1_8s`); an unknown url
/// opens the feed.
class AudioDemoRouteParser extends RouteInformationParser<AudioDemoRoute> {
  /// Creates the parser.
  const AudioDemoRouteParser();

  @override
  Future<AudioDemoRoute> parseRouteInformation(
    RouteInformation routeInformation,
  ) => SynchronousFuture(
    AudioDemoRoute.fromPath(routeInformation.uri.path) ??
        const AudioDemoRoute.feed(),
  );

  @override
  RouteInformation restoreRouteInformation(AudioDemoRoute configuration) =>
      RouteInformation(uri: configuration.uri);
}

/// Opens a page.
abstract interface class AudioDemoNavigator {
  /// Shows [route].
  void open(AudioDemoRoute route);
}

/// The router of the demo: one page at a time, its url in the address bar.
class AudioDemoRouterDelegate extends RouterDelegate<AudioDemoRoute>
    with ChangeNotifier
    implements AudioDemoNavigator {
  /// Creates the delegate, on the feed.
  AudioDemoRouterDelegate(this.builder);

  /// Builds the pages of a route.
  final Widget Function(AudioDemoRoute route, AudioDemoNavigator navigator)
  builder;

  var _route = const AudioDemoRoute.feed();

  @override
  AudioDemoRoute get currentConfiguration => _route;

  @override
  Future<void> setNewRoutePath(AudioDemoRoute configuration) {
    _route = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  void open(AudioDemoRoute route) {
    if (route != _route) {
      _route = route;
      notifyListeners();
    }
  }

  /// The system back button: from a track page to the feed, out of the app
  /// from the feed.
  @override
  Future<bool> popRoute() {
    if (_route == const AudioDemoRoute.feed()) {
      return SynchronousFuture(false);
    }
    open(const AudioDemoRoute.feed());
    return SynchronousFuture(true);
  }

  @override
  Widget build(BuildContext context) => builder(_route, this);
}
