# funi-ui-jaspr-test: more examples

Examples of the [funi-ui-jaspr-test](../SKILL.md) skill, each a complete file.

## Attributes, links and a router app on the VM

```dart
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/link.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

/// The element of an `aria-label` (a tooltip, a Semantics label).
Finder byLabel(String label) => find.byComponentPredicate(
  (component) =>
      component is DomComponent &&
      component.attributes?['aria-label'] == label,
);

/// The tappable element around a text (an InkWell, a ListTile).
Finder tappable(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byComponentPredicate(
    (component) =>
        component is DomComponent &&
        component.attributes?['role'] == 'button',
  ),
);

String? attribute(Finder finder, String name) =>
    (finder.evaluate().single.component as DomComponent).attributes?[name];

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
  Future<bool> popRoute() => funi.SynchronousFuture(false);

  @override
  funi.Widget build(funi.BuildContext context) => funi.Column(
    children: [
      funi.Text('screen $_location'),
      funi.Link(
        uri: Uri(path: '/b'),
        builder: (context, followLink) => const funi.Text('to b'),
      ),
      funi.InkWell(
        onTap: () {
          _location = Uri(path: '/c');
          notifyListeners();
        },
        child: const funi.Text('to c'),
      ),
      funi.IconButton(
        tooltip: 'Home',
        icon: const funi.Icon(funi.Icons.home_outlined),
        onPressed: () {
          _location = Uri(path: '/');
          notifyListeners();
        },
      ),
    ],
  );
}

void main() {
  testComponents('a router app, started at a url', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp.router(
          routerDelegate: PathDelegate(),
          routeInformationParser: const PathParser(),
        ),
        location: Uri.parse('/a?x=1'),
        urlStrategy: FuniUrlStrategy.path,
      ),
    );
    await tester.pump();
    expect(find.text('screen /a?x=1'), findsOneComponent);

    // A link to a route: an anchor, its href in the url strategy.
    final link = find.ancestor(of: find.text('to b'), matching: find.tag('a'));
    expect(attribute(link, 'href'), '/b');
    await tester.click(link);
    expect(find.text('screen /b'), findsOneComponent);

    // An ink well: the click goes to its role=button element.
    await tester.click(tappable('to c'));
    expect(find.text('screen /c'), findsOneComponent);

    // An icon button, by its tooltip.
    expect(attribute(byLabel('Home'), 'title'), 'Home');
    await tester.click(byLabel('Home'));
    expect(find.text('screen /'), findsOneComponent);
  });
}
```
