/// Renders funi apps to html on the server (the VM, dart:io): a page per
/// url of a static site, or the answer of a Dart function, read by search
/// engines and shown before any script runs.
///
/// The page holds the whole app as html. Its title, its language and its
/// head come from the app (`MaterialApp.title` and `locale`, a
/// `DocumentHead` of `package:funi_ui/funi_ui_web.dart`). A client script,
/// the jaspr build of the same app (`funiUiJaspr.runApp`), then hydrates
/// it: jaspr reuses the nodes of the page.
///
/// Where it runs: jaspr looks for the folder of its project before it
/// renders, the folder of a compiled executable (`dart compile exe`,
/// `dart build cli`: a deployed server), else the first folder holding a
/// `pubspec.yaml` from the script up, then from the current folder up (a
/// tool or a test of a package). A script, a kernel file or an aot
/// snapshot run where there is none is compiled with
/// `-Djaspr.dev.web=<a folder>` (it need not exist), or [renderFuniPage]
/// throws a [StateError].
library;

import 'dart:convert';

import 'package:funi_ui/funi_ui.dart' as funi;
import 'package:jaspr/dom.dart' as d;
import 'package:jaspr/server.dart' as j;

import 'funi_ui_jaspr.dart';

/// The html page of [app] at [location] (the url of its router).
///
/// [base]: the `<base href>` of the page, the path of the site (none when
/// null): the urls of the page (its links, its fonts, its scripts) are
/// relative to it. [urlStrategy]: that of the client script (the links of
/// a router app to its routes: `/site/news` in the path strategy, its
/// [location] being `/news`). [scripts]: the client scripts, deferred.
/// [head]: more of the head (the icons, a preload).
///
/// Throws a [StateError] when jaspr finds no project folder (see the
/// library: a script run out of any package).
Future<String> renderFuniPage(
  funi.Widget app, {
  Uri? location,
  String? base,
  FuniUrlStrategy urlStrategy = FuniUrlStrategy.hash,
  List<String> scripts = const [],
  List<j.Component> head = const [],
}) async {
  if (!j.Jaspr.isInitialized) {
    j.Jaspr.initializeApp();
  }
  final j.ResponseLike response;
  try {
    response = await j.renderComponent(
      j.Document(
        base: base,
        head: [
          ...head,
          for (final src in scripts) d.script(src: src, defer: true),
        ],
        body: funiUiJaspr.component(
          app,
          location: location,
          urlStrategy: urlStrategy,
          basePath: base ?? '/',
        ),
      ),
    );
  } on Exception catch (e) {
    // jaspr looks for the `web` folder of its project (the templates of
    // a page), which this page does not read.
    if ('$e'.contains('Could not resolve project directory')) {
      throw StateError(
        'renderFuniPage: jaspr found no project folder (a pubspec.yaml '
        'from the script or the current folder up). Run it from a '
        'package, as a compiled executable, or compile it with '
        '-Djaspr.dev.web=<a folder>.',
      );
    }
    rethrow;
  }
  return utf8.decode(response.body);
}
