import 'package:funi_ui/funi_ui_material.dart';

import 'catalog.dart';

/// The tabs of the bottom bar.
enum PlaygroundTab {
  /// The widget gallery (the home).
  widgets,

  /// The color scheme of the theme.
  colors,

  /// The text styles of the theme.
  typography,

  /// The theme preset, the brightness, the language.
  settings,
}

/// A screen of the playground: a tab, or the page of a widget (its tab is
/// [PlaygroundTab.widgets]).
class PlaygroundRoute {
  /// The screen of [tab].
  const PlaygroundRoute.tab(this.tab) : demo = null;

  /// The page of the demo [demo] (an id of [playgroundDemos]).
  const PlaygroundRoute.demo(String this.demo) : tab = PlaygroundTab.widgets;

  /// The home: the widget gallery.
  static const home = PlaygroundRoute.tab(PlaygroundTab.widgets);

  /// The tab highlighted in the bottom bar.
  final PlaygroundTab tab;

  /// The id of the demo shown, null on a tab.
  final String? demo;

  /// The url path: `/`, `/colors`, `/widgets/list-tile`...
  String get path {
    final demo = this.demo;
    if (demo != null) {
      return Uri(pathSegments: ['', 'widgets', demo]).path;
    }
    return switch (tab) {
      PlaygroundTab.widgets => '/',
      PlaygroundTab.colors => '/colors',
      PlaygroundTab.typography => '/typography',
      PlaygroundTab.settings => '/settings',
    };
  }

  /// The route of [path], null when unknown.
  static PlaygroundRoute? fromPath(String path) {
    final segments = [
      for (final segment in Uri(path: path).pathSegments)
        if (segment.isNotEmpty) segment,
    ];
    return switch (segments) {
      [] || ['widgets'] => home,
      ['colors'] => const PlaygroundRoute.tab(PlaygroundTab.colors),
      ['typography'] => const PlaygroundRoute.tab(PlaygroundTab.typography),
      ['settings'] => const PlaygroundRoute.tab(PlaygroundTab.settings),
      ['widgets', final id] when playgroundDemo(id) != null =>
        PlaygroundRoute.demo(id),
      _ => null,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PlaygroundRoute && other.tab == tab && other.demo == demo;

  @override
  int get hashCode => Object.hash(tab, demo);

  @override
  String toString() => 'PlaygroundRoute($path)';
}

/// Reads the route of an url (the hash on the web), the home when unknown.
class PlaygroundRouteParser extends RouteInformationParser<PlaygroundRoute> {
  /// Creates the parser.
  const PlaygroundRouteParser();

  @override
  Future<PlaygroundRoute> parseRouteInformation(
    RouteInformation routeInformation,
  ) => SynchronousFuture(
    PlaygroundRoute.fromPath(routeInformation.uri.path) ?? PlaygroundRoute.home,
  );

  @override
  RouteInformation restoreRouteInformation(PlaygroundRoute configuration) =>
      RouteInformation(uri: Uri(path: configuration.path));
}

/// Opens a screen.
abstract interface class PlaygroundNavigator {
  /// Shows [route].
  void open(PlaygroundRoute route);
}

/// Holds the screen shown and builds the app for it: the url follows it,
/// an url opened sets it.
class PlaygroundRouterDelegate extends RouterDelegate<PlaygroundRoute>
    with ChangeNotifier
    implements PlaygroundNavigator {
  /// Creates the delegate, at home.
  PlaygroundRouterDelegate(this.builder);

  /// Builds the app on a route.
  final Widget Function(PlaygroundRoute route, PlaygroundNavigator navigator)
  builder;

  var _route = PlaygroundRoute.home;

  @override
  PlaygroundRoute get currentConfiguration => _route;

  @override
  Future<void> setNewRoutePath(PlaygroundRoute configuration) {
    _route = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  void open(PlaygroundRoute route) {
    if (route != _route) {
      _route = route;
      notifyListeners();
    }
  }

  /// The system back button: from a widget page or a tab to the home, out
  /// of the app from the home.
  @override
  Future<bool> popRoute() {
    if (_route == PlaygroundRoute.home) {
      return SynchronousFuture(false);
    }
    open(PlaygroundRoute.home);
    return SynchronousFuture(true);
  }

  @override
  Widget build(BuildContext context) => builder(_route, this);
}
