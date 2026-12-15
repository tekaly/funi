---
name: funi-ui-router
description: >-
  Use when giving the screens of a funi app their urls or linking to pages
  with package:funi_ui (funi_ui_material.dart, link.dart):
  MaterialApp.router, RouterDelegate, RouteInformationParser,
  RouteInformation, SynchronousFuture, ChangeNotifier, the browser back and
  forward buttons, the system back button (popRoute), FuniUrlStrategy.hash
  and FuniUrlStrategy.path given to runApp, the base href and the
  url-strategy meta of the page, Link, LinkTarget and followLink (an anchor
  in html, url_launcher in Flutter), a screen opened scrolled as the
  previous one (its key). funi has no Navigator, no push and pop: this is
  how an app moves between screens. Not the head of a page for search
  engines: see funi-ui-web-pages.
---

# funi_ui router

funi has no `Navigator`: an app with several screens is a
`MaterialApp.router`. A `RouterDelegate` holds the current route and builds
its screen, a `RouteInformationParser` turns a url into a route and back.
Both are Flutter's classes with Flutter's contract, written once in the
shared package: Flutter runs them on its `Router`, the html renderer on the
history of the browser.

```dart
import 'package:funi_ui/funi_ui_material.dart';

/// Where the app is: `/` or `/news/<id>`.
class AppRoute {
  const AppRoute.home() : id = null;
  const AppRoute.news(String this.id);

  final String? id;

  static AppRoute? fromPath(String path) {
    final segments = Uri(path: path).pathSegments;
    return switch (segments.where((s) => s.isNotEmpty).toList()) {
      [] => const AppRoute.home(),
      ['news', final id] => AppRoute.news(id),
      _ => null,
    };
  }

  String get path => id == null ? '/' : '/news/$id';

  @override
  bool operator ==(Object other) => other is AppRoute && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class AppRouteParser extends RouteInformationParser<AppRoute> {
  const AppRouteParser();

  // An unknown url opens the home screen (its url is then replaced).
  @override
  Future<AppRoute> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(
        AppRoute.fromPath(routeInformation.uri.path) ?? const AppRoute.home(),
      );

  @override
  RouteInformation restoreRouteInformation(AppRoute configuration) =>
      RouteInformation(uri: Uri(path: configuration.path));
}

class AppRouterDelegate extends RouterDelegate<AppRoute> with ChangeNotifier {
  var _route = const AppRoute.home();

  @override
  AppRoute get currentConfiguration => _route;

  /// The app moves to [route]: a new history entry in a browser.
  void open(AppRoute route) {
    if (route != _route) {
      _route = route;
      notifyListeners();
    }
  }

  /// A url typed in, a browser back or forward: the renderer rebuilds.
  @override
  Future<void> setNewRoutePath(AppRoute configuration) {
    _route = configuration;
    return SynchronousFuture<void>(null);
  }

  /// The system back button: false leaves the app.
  @override
  Future<bool> popRoute() {
    if (_route.id == null) {
      return SynchronousFuture(false);
    }
    open(const AppRoute.home());
    return SynchronousFuture(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_route.id ?? 'Home'), centerTitle: false),
    body: Center(
      child: _route.id == null
          ? TextButton(
              onPressed: () => open(const AppRoute.news('42')),
              child: const Text('Open the news 42'),
            )
          : TextButton(
              onPressed: () => open(const AppRoute.home()),
              child: const Text('Back'),
            ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _router = AppRouterDelegate();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'My app',
    routerDelegate: _router,
    routeInformationParser: const AppRouteParser(),
  );
}
```

## Guidelines

### Setup

* The packages are not on pub.dev: the shared app package depends on
  `funi_ui` by git (`url: https://github.com/tekaly/funi`, `path: funi_ui`).
  The router classes come with `package:funi_ui/funi_ui_material.dart` (or
  `funi_ui.dart`), `Link` with `package:funi_ui/link.dart`.

### The route, the parser, the delegate

* Make the route an immutable value with `==`: one per screen, with its
  arguments, a `fromPath` and a `path`. Keep it free of widgets, so
  `dart test` covers the urls in the shared package.
* The parser returns a `SynchronousFuture`: the app is built at once on
  the url it starts with, no empty first frame. `restoreRouteInformation`
  gives the url shown for a route; null (the default) leaves the url as it
  is.
* The delegate is `extends RouterDelegate<T> with ChangeNotifier`, created
  once in a `State` and disposed of there. Override `currentConfiguration`:
  without it the url never changes.
* Move to a screen by changing the route and calling `notifyListeners()`:
  the renderer rebuilds and shows the url of `currentConfiguration`, a new
  history entry in a browser. `setNewRoutePath` (a url typed in, a back or
  a forward) only sets the route: the renderer rebuilds after it and
  replaces the url when the route was redirected. A notification there
  pushes that redirect as one more history entry.
* `popRoute` is the system back button (Android): return true when
  handled, false to leave the app. There is no back button drawn for you
  and no stack: draw the back of a screen yourself and decide where it
  goes.
* Give the screens their way to navigate as a callback, an interface the
  delegate implements, or an `InheritedWidget` holding it. `build` of the
  delegate returns the whole screen (a `Scaffold`), below the theme and the
  localizations of the app.
* Another route rebuilds the same tree, not a new page: a widget of the
  same type at the same place keeps its element and its state, the scroll
  of its `ListView` included (html: the same scrolling box; Flutter: the
  same scroll position). From the bottom of the news 41, the news 42 opens
  at the bottom too, and so does a screen of another kind built of the
  same widgets (a `Scaffold`, a `ListView` body). Key the screen by what
  it shows, `Scaffold(key: ValueKey(_route.id), ...)`: another key is a
  new element, its list at the top (`Widget.canUpdate`, on both
  renderers). Leave out of the key what should keep the place (a filter, a
  count in the query).
* `MaterialApp.router` without `routeInformationParser` works: the delegate
  alone, no url.
* Not in funi: `Navigator`, `MaterialPageRoute`, `onGenerateRoute`,
  `routes:`, `go_router`, state in the history entries, a nested router,
  page transitions.

### The url strategy

* It is chosen by the runner app, in its `main`:
  `funiUiFlutter.runApp(const MyApp(), urlStrategy: FuniUrlStrategy.path)`,
  the same on `funiUiJaspr`. The default is `FuniUrlStrategy.hash`.
* `hash` (`/#/news/42`): any static host, nothing to configure.
* `path` (`/news/42`): the host must serve the page for every path of the
  app, and the page needs a `<base href>` naming the folder of the app
  (`/`, or `/site/`), so its script and assets load from any path. The
  route is the path of the page less that folder, with its query.
* The page wins over the app: `?url-strategy=hash` (or `path`) in its url,
  then `<meta name="url-strategy" content="hash">`. A host can so serve
  the same build with `path` where it rewrites every path and `hash`
  elsewhere.
* The urls are the same on both renderers: a link works in both builds.

### Links

* `Link(uri:, target:, builder: (context, followLink) => ...)` of
  `package:funi_ui/link.dart` is a link the platform knows: an `<a href>`
  around the content in html (followed by the browser, seen by search
  engines, opened in a new tab by a modifier click), url_launcher's `Link`
  in Flutter.
* `followLink` is null in html (the anchor takes the click) and a function
  in Flutter. Build the content for both: `followLink == null ? child :
  InkWell(onTap: followLink, child: child)`. A button of
  `onPressed: followLink` is disabled in html.
* A link to a route of the app: a uri of a path starting with `/`, no
  scheme, no host (`Uri(path: '/news/42')`), inside a `MaterialApp.router`
  with a parser. html writes its `href` in the url strategy (`#/news/42`,
  or `/site/news/42`) and a plain click opens the route without loading
  the page; Flutter gives the route to its `Router`.
* Another uri (`https://...`, `mailto:`, a relative `fr/`) is followed by
  the browser or opened by the platform; `LinkTarget.blank` opens a new
  tab. `uri: null` is no link (`followLink` is null).
* Prefer a `Link` to an `onTap` calling the delegate for what a visitor
  may open in a new tab or a search engine should follow (cards, menus);
  keep `onPressed` for actions.

## Examples

### The url strategy, in each runner app

```dart
// my_app_flutter_app/lib/main.dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

void main() => funiUiFlutter.runApp(
  const MaterialApp(home: Text('the root widget of the shared package')),
  urlStrategy: FuniUrlStrategy.path,
);
```

```dart
// my_app_jaspr_app/lib/main.client.dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';

void main() => funiUiJaspr.runApp(
  const MaterialApp(home: Text('the root widget of the shared package')),
  urlStrategy: FuniUrlStrategy.path,
);
```

The page of a path strategy app (`web/index.html` of the jaspr app):

```html
<head>
  <!-- The folder of the app; a host serving it under a path writes it. -->
  <base href="/">
  <!-- Optional: enforce a strategy whatever the app asks for. -->
  <meta name="url-strategy" content="path">
  <script defer src="main.client.dart.js"></script>
</head>
```

### A link to a route, and one to another site

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/link.dart';

/// [child] as a link to the route at [path] (`/news/42`).
class RouteLink extends StatelessWidget {
  const RouteLink({super.key, required this.path, required this.child});

  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) => Link(
    uri: Uri(path: path),
    // html: an anchor around the child, followLink is null.
    builder: (context, followLink) => followLink == null
        ? child
        : InkWell(onTap: followLink, child: child),
  );
}

Widget menu(BuildContext context) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  children: [
    const Card(
      child: RouteLink(
        path: '/news/42',
        child: Padding(padding: EdgeInsets.all(16), child: Text('News 42')),
      ),
    ),
    Link(
      uri: Uri.parse('https://dart.dev/'),
      target: LinkTarget.blank,
      builder: (context, followLink) => followLink == null
          ? const Text('dart.dev')
          : InkWell(onTap: followLink, child: const Text('dart.dev')),
    ),
  ],
);
```

### More examples

[references/examples.md](references/examples.md):
* navigation for the screens: an inherited scope
* testing the urls without a renderer

## Common mistakes

* The url never changes when the app moves: `currentConfiguration` or
  `restoreRouteInformation` is not overridden (both default to null).
* An unknown url redirected to the home leaves an entry the back button
  returns to: `setNewRoutePath` calls `notifyListeners()`. It only has to
  set the route.
* A reload of `/news/42` is a 404: the path strategy on a host that does
  not serve the page for every path. Use the hash strategy there, or let
  the page enforce it (`<meta name="url-strategy" content="hash">`).
* The script or the fonts are not found on a deep url: no `<base href>` in
  the page of a path strategy app.
* The next item opens scrolled down, where the previous one was left: its
  screen is the same widget at the same place, its list reused. Key it by
  the item (`ValueKey(id)`).
* A link is a disabled button in html: `onPressed: followLink` with a null
  `followLink`. Test `followLink == null`.
* A link reloads the page in html: its uri is not a path starting with `/`
  (`Uri.parse('news/42')` is a relative url the browser follows). A link
  to a route also needs the `routeInformationParser` of the app.
* `Navigator.of(context).push(...)` does not compile: there is none. Add a
  route to the route class and `open` it.

## More

* [funi-ui-app](../funi-ui-app/SKILL.md): the widgets and the state;
  [funi-ui-web-pages](../funi-ui-web-pages/SKILL.md): the head and the
  headings of a page, links for search engines.
* The runner apps (`runApp`, `urlStrategy`, the page, the host) are in the
  skills of `funi_ui_flutter` and `funi_ui_jaspr`.
* `doc/design.md` (routing) of https://github.com/tekaly/funi.
