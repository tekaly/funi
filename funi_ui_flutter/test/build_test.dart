// The web folder of a funi Flutter app, created by its deploy tool (the
// platform folders are not kept in git): Flutter's template, its head set.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui_flutter/build.dart';

/// The lines of the `web/index.html` of `flutter create` (3.50) the head
/// touches, as it writes them.
const _templateIndex = '''<!DOCTYPE html>
<html>
<head>
  <base href="\$FLUTTER_BASE_HREF">

  <meta charset="UTF-8">
  <meta content="IE=Edge" http-equiv="X-UA-Compatible">
  <meta name="description" content="A new Flutter project.">

  <!-- iOS meta tags & icons -->
  <meta name="mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-status-bar-style" content="black">
  <meta name="apple-mobile-web-app-title" content="some_app">
  <link rel="apple-touch-icon" href="icons/Icon-192.png">

  <title>some_app</title>
  <link rel="manifest" href="manifest.json">
</head>
<body>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
''';

const _templateManifest = '''{
    "name": "some_app",
    "short_name": "some_app",
    "start_url": ".",
    "display": "standalone",
    "background_color": "#0175C2",
    "theme_color": "#0175C2",
    "description": "A new Flutter project.",
    "icons": []
}
''';

void main() {
  const head = FuniFlutterWebHead(
    title: 'funi · painted by Flutter',
    description: 'The "funi" page <painted> by Flutter & co.',
    name: 'funi',
    noIndex: true,
    themeColor: '#1F7A4D',
  );

  test('index.html: title, description, home screen title, noindex', () {
    final html = funiFlutterWebIndexHtml(_templateIndex, head);
    expect(html, contains('<title>funi · painted by Flutter</title>'));
    expect(
      html,
      contains(
        '<meta name="description" content="The &quot;funi&quot; page '
        '&lt;painted&gt; by Flutter &amp; co.">\n'
        '  <meta name="robots" content="noindex">\n',
      ),
    );
    expect(
      html,
      contains('<meta name="apple-mobile-web-app-title" content="funi">'),
    );
    // Again: the same page (one robots meta).
    expect(funiFlutterWebIndexHtml(html, head), html);
    // Indexed: no robots meta.
    final indexed = funiFlutterWebIndexHtml(
      html,
      const FuniFlutterWebHead(title: 'Sylvora', description: 'A demo.'),
    );
    expect(indexed, isNot(contains('robots')));
    expect(indexed, contains('<title>Sylvora</title>'));
    expect(
      indexed,
      contains('<meta name="apple-mobile-web-app-title" content="Sylvora">'),
    );
    expect(indexed, contains(r'<base href="$FLUTTER_BASE_HREF">'));
  });

  test('manifest.json: names, description, colors', () {
    final manifest =
        jsonDecode(funiFlutterWebManifest(_templateManifest, head)) as Map;
    expect(manifest['name'], 'funi');
    expect(manifest['short_name'], 'funi');
    expect(manifest['description'], head.description);
    expect(manifest['theme_color'], '#1F7A4D');
    expect(manifest['background_color'], '#1F7A4D');
    expect(manifest['start_url'], '.');
  });

  test(
    'ensureFuniFlutterWeb: created once, its head written each time',
    () async {
      final app = await Directory.systemTemp.createTemp('funi_web_app_');
      addTearDown(() => app.delete(recursive: true));
      var creates = 0;
      Future<void> create(String project) async {
        creates++;
        // What `flutter create` leaves besides web/: never copied.
        File('$project/.metadata').createSync(recursive: true);
        File('$project/web/icons/Icon-192.png').createSync(recursive: true);
        File('$project/web/index.html').writeAsStringSync(_templateIndex);
        File('$project/web/manifest.json').writeAsStringSync(_templateManifest);
      }

      await ensureFuniFlutterWeb(head: head, create: create, appPath: app.path);
      expect(creates, 1);
      expect(File('${app.path}/web/icons/Icon-192.png').existsSync(), isTrue);
      expect(File('${app.path}/.metadata').existsSync(), isFalse);
      final index = File('${app.path}/web/index.html');
      expect(index.readAsStringSync(), contains('noindex'));
      // Kept, its head written again from the tool's.
      await ensureFuniFlutterWeb(
        head: const FuniFlutterWebHead(title: 'Other', description: 'Other.'),
        create: create,
        appPath: app.path,
      );
      expect(creates, 1);
      expect(index.readAsStringSync(), isNot(contains('noindex')));
      expect(index.readAsStringSync(), contains('<title>Other</title>'));
    },
  );

  test('ensureFuniFlutterWeb: the robots.txt of the head', () async {
    final app = await Directory.systemTemp.createTemp('funi_web_app_');
    addTearDown(() => app.delete(recursive: true));
    Future<void> create(String project) async {
      File('$project/web/index.html')
        ..createSync(recursive: true)
        ..writeAsStringSync(_templateIndex);
      File('$project/web/manifest.json').writeAsStringSync(_templateManifest);
    }

    final robots = File('${app.path}/web/robots.txt');
    await ensureFuniFlutterWeb(head: head, create: create, appPath: app.path);
    expect(robots.existsSync(), isFalse);
    await ensureFuniFlutterWeb(
      head: const FuniFlutterWebHead(
        title: 'App',
        description: 'App.',
        robotsTxt: funiRobotsTxtAllowAll,
      ),
      create: create,
      appPath: app.path,
    );
    expect(robots.readAsStringSync(), 'User-agent: *\nAllow: /\n');
  });

  test(
    'ensureFuniFlutterWeb: the icons of the app over the template\'s',
    () async {
      final app = await Directory.systemTemp.createTemp('funi_web_app_');
      addTearDown(() => app.delete(recursive: true));
      Future<void> create(String project) async {
        File('$project/web/favicon.png')
          ..createSync(recursive: true)
          ..writeAsStringSync('flutter');
        File('$project/web/icons/Icon-192.png')
          ..createSync(recursive: true)
          ..writeAsStringSync('flutter');
        File('$project/web/index.html').writeAsStringSync(_templateIndex);
        File('$project/web/manifest.json').writeAsStringSync(_templateManifest);
      }

      final icons = Directory('${app.path}/icons_src');
      File('${icons.path}/favicon.png')
        ..createSync(recursive: true)
        ..writeAsStringSync('dots');
      File('${icons.path}/icons/Icon-192.png')
        ..createSync(recursive: true)
        ..writeAsStringSync('dots');
      final app1 = '${app.path}/app';
      await ensureFuniFlutterWeb(
        head: head,
        create: create,
        appPath: app1,
        iconsPath: icons.path,
      );
      expect(File('$app1/web/favicon.png').readAsStringSync(), 'dots');
      expect(File('$app1/web/icons/Icon-192.png').readAsStringSync(), 'dots');
      // A missing folder is an error, not a template icon kept silently.
      await expectLater(
        ensureFuniFlutterWeb(
          head: head,
          create: create,
          appPath: app1,
          iconsPath: '${app.path}/none',
        ),
        throwsStateError,
      );
    },
  );
}
