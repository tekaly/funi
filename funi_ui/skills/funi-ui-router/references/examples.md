# funi-ui-router: more examples

Examples of the [funi-ui-router](../SKILL.md) skill, each a complete file.

## Navigation for the screens: an inherited scope

```dart
import 'package:funi_ui/funi_ui_material.dart';

/// What a screen may ask: implemented by the router delegate.
abstract interface class AppNavigator {
  void openPath(String path);
}

class NavigatorScope extends InheritedWidget {
  const NavigatorScope({
    super.key,
    required this.navigator,
    required super.child,
  });

  final AppNavigator navigator;

  static AppNavigator of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<NavigatorScope>()!
      .navigator;

  @override
  bool updateShouldNotify(NavigatorScope oldWidget) =>
      navigator != oldWidget.navigator;
}

class BackToHome extends StatelessWidget {
  const BackToHome({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Home',
    icon: const Icon(Icons.arrow_back),
    onPressed: () => NavigatorScope.of(context).openPath('/'),
  );
}
```

## Testing the urls without a renderer

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:test/test.dart';

class PathParser extends RouteInformationParser<String> {
  const PathParser();

  @override
  Future<String> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(routeInformation.uri.path);

  @override
  RouteInformation restoreRouteInformation(String configuration) =>
      RouteInformation(uri: Uri(path: configuration));
}

void main() {
  test('a url to its route and back', () {
    const parser = PathParser();
    String? route;
    // A SynchronousFuture calls back at once.
    parser
        .parseRouteInformation(RouteInformation(uri: Uri.parse('/news/42?x=1')))
        .then((value) => route = value);
    expect(route, '/news/42');
    expect(parser.restoreRouteInformation('/news/42').uri.path, '/news/42');
  });
}
```
