/// Renders funi apps to html on the server (the VM, dart:io): a page per
/// url of a static site, or the answer of a Dart function, read by search
/// engines and shown before any script runs.
///
/// The page holds the whole app as html. Its title, its language and its
/// head come from the app (`MaterialApp.title` and `locale`, a
/// `DocumentHead` of `package:funi_ui/funi_ui_web.dart`). A client script,
/// the jaspr build of the same app (`funiUiJaspr.runApp`), then hydrates
/// it: jaspr reuses the nodes of the page.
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
  final response = await j.renderComponent(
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
  return utf8.decode(response.body);
}
