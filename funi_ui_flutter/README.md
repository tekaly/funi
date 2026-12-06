# funi_ui_flutter

The Flutter renderer of [funi_ui](../funi_ui): it runs an app written
against funi_ui with Flutter, on every platform, with the Flutter tools
(hot reload, DevTools, the debugger). The funi widgets are hosted by
Flutter's own (material_ui's Material).

One of the packages of [funi](https://github.com/tekaly/funi): the README
of the repository has the examples and the live demos. Experimental, not
on pub.dev.

## Setup

In the Flutter app, next to the shared package of the funi app:

```yaml
dependencies:
  flutter:
    sdk: flutter
  my_app:
    path: ../my_app
  funi_ui_flutter:
    git:
      url: https://github.com/tekaly/funi
      path: funi_ui_flutter
```

## Usage

`lib/main.dart`:

```dart
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:my_app/my_app.dart';

void main() => funiUiFlutter.runApp(const MyApp());
```

- `funiUiFlutter.loadFonts(fonts)`: the fonts of the app
  (`MaterialApp.fonts`) loaded before the first frame, or before the
  tests of an app that has some.
- `FuniWidget(const SomeFuniWidget())`: a funi widget in an existing
  Flutter app.
- `flutterThemeData`, `funiThemeData`, `flutterLocale`, `funiLocale`:
  funi values to Flutter's and back.
- `package:funi_ui_flutter/build.dart` (`dart:io`, for tools):
  `ensureFuniFlutterWeb` creates the `web/` folder of the app before a web
  build (`iconsPath:` copies the app's own icons over Flutter's;
  `FuniFlutterWebHead.robotsTxt` writes its `web/robots.txt`).

## Agent skills

`skills/` holds [package skills](https://dart.dev/ai/package-skills) for a
coding agent working on an app that depends on this package (`dart run
skills@ get` installs them): `funi-ui-flutter-app` (the runner app, fonts,
assets, a funi widget in a Flutter app), `funi-ui-flutter-test` (widget
tests of a funi app).
