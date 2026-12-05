# funi-ui-jaspr-server: more examples

Examples of the [funi-ui-jaspr-server](../SKILL.md) skill, each a complete file.

## A page of a router app, checked as a search engine reads it

```dart
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_web.dart';
import 'package:funi_ui/link.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:funi_ui_jaspr/server.dart';
import 'package:test/test.dart';

class PathParser extends RouteInformationParser<Uri> {
  const PathParser();

  @override
  Future<Uri> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(routeInformation.uri);

  @override
  RouteInformation restoreRouteInformation(Uri configuration) =>
      RouteInformation(uri: configuration);
}

class PathDelegate extends RouterDelegate<Uri> with ChangeNotifier {
  Uri _location = Uri(path: '/');

  @override
  Uri get currentConfiguration => _location;

  @override
  Future<void> setNewRoutePath(Uri configuration) {
    _location = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  Future<bool> popRoute() => SynchronousFuture(false);

  @override
  Widget build(BuildContext context) => DocumentHead(
    title: 'News ${_location.path}',
    canonical: Uri.parse('https://example.com${_location.path}'),
    child: Column(
      children: [
        Semantics(headingLevel: 1, child: Text('screen ${_location.path}')),
        Link(
          uri: Uri(path: '/news'),
          builder: (context, followLink) => const Text('All the news'),
        ),
      ],
    ),
  );
}

void main() {
  test('the page of a route', () async {
    final html = await renderFuniPage(
      MaterialApp.router(
        title: 'My site',
        routerDelegate: PathDelegate(),
        routeInformationParser: const PathParser(),
      ),
      location: Uri(path: '/news/42'),
      base: '/site/',
      urlStrategy: FuniUrlStrategy.path,
      scripts: const ['main.client.dart.js'],
    );
    final head = html.substring(0, html.indexOf('</head>'));
    expect(head, contains('<base href="/site/"/>'));
    expect(head, contains('<title>News /news/42</title>'));
    expect(
      head,
      contains('<link rel="canonical" href="https://example.com/news/42"/>'),
    );
    expect(head, contains('<script src="main.client.dart.js" defer></script>'));
    // The screen of the route, its heading, its link in the path strategy.
    expect(html, contains('screen /news/42'));
    expect(html, contains('<h1'));
    expect(html, contains('href="/site/news"'));
  });
}
```
