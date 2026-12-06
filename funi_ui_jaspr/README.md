# funi_ui_jaspr

The [jaspr](https://jaspr.site) renderer of [funi_ui](../funi_ui): it runs
an app written against funi_ui as html in the browser (jaspr client
mode), and renders its pages to html on a server or in a build tool, for
search engines and a first paint before any script.

One of the packages of [funi](https://github.com/tekaly/funi): the README
of the repository has the examples and the live demos. Experimental, not
on pub.dev.

## Setup

In the jaspr app (`jaspr: mode: client`), next to the shared package of
the funi app:

```yaml
dependencies:
  # A caret: `jaspr build` refuses a constraint allowing the next minor.
  jaspr: ^0.24.0-beta.0
  my_app:
    path: ../my_app
  funi_ui_jaspr:
    git:
      url: https://github.com/tekaly/funi
      path: funi_ui_jaspr
```

## Usage

`lib/main.client.dart`, the script of `web/index.html`:

```dart
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:my_app/my_app.dart';

void main() => funiUiJaspr.runApp(const MyApp());
```

- `package:funi_ui_jaspr/server.dart` (the VM): `renderFuniPage(app,
  location:, base:, scripts:)`, the html of a page of the app, which the
  client script then hydrates. It needs the folder of its project: a
  compiled executable, or a `pubspec.yaml` from the script or the current
  folder up (else compile with `-Djaspr.dev.web=<a folder>`).
- `package:funi_ui_jaspr/build.dart` (`dart:io`, for tools):
  `pruneFuniJasprBuild` removes the Dart sources from `build/jaspr` and
  keeps the assets listed under `funi: assets:` in the pubspec.

## Agent skills

`skills/` holds [package skills](https://dart.dev/ai/package-skills) for a
coding agent working on an app that depends on this package (`dart run
skills@ get` installs them): `funi-ui-jaspr-app` (the runner app, serve
and build, assets), `funi-ui-jaspr-server` (pages rendered on a server, a
static site), `funi-ui-jaspr-test` (tests on the VM and in a browser).
