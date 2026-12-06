/// Build tools of a funi Flutter app (dart:io: tools, not the app).
///
/// The platform folders of the funi Flutter apps (android, ios, linux,
/// macos, web, windows) are not kept in git: a build tool creates the
/// one it builds, `web/`, with [ensureFuniFlutterWeb].
library;

import 'dart:convert';
import 'dart:io';

/// A `robots.txt` letting every crawler in: [FuniFlutterWebHead.robotsTxt]
/// of an app meant to be found.
const funiRobotsTxtAllowAll = 'User-agent: *\nAllow: /\n';

/// The head of the web page of a funi Flutter app: what its
/// `web/index.html` and `web/manifest.json` say of it.
class FuniFlutterWebHead {
  /// Creates a head.
  const FuniFlutterWebHead({
    required this.title,
    required this.description,
    this._name,
    this.noIndex = false,
    this.themeColor,
    this.robotsTxt,
  });

  /// The `<title>` of the page, until the app sets its own.
  final String title;

  /// The `description` of the page and of the manifest.
  final String description;

  final String? _name;

  /// The name of the installed app (manifest, home screen); [title] by
  /// default.
  String get name => _name ?? title;

  /// Whether search engines must stay away (`<meta name="robots"
  /// content="noindex">`): a page whose html twin is the indexed one.
  final bool noIndex;

  /// The background and theme colors of the manifest (`#1F7A4D`); the
  /// template's otherwise.
  final String? themeColor;

  /// The `web/robots.txt` of the app ([funiRobotsTxtAllowAll]), written
  /// each time; none written when null (the template has none). A host
  /// whose fallback serves the app page for every missing path (the
  /// usual `** → /index.html` rewrite of Firebase Hosting) answers a
  /// missing `robots.txt` with the page: crawlers and PageSpeed read an
  /// invalid robots.txt. Served at the root of an address only.
  final String? robotsTxt;
}

/// Creates `web/` in [appPath] when it is missing, from a throwaway Flutter
/// project that [create] makes in the folder it is given (the tool runs
/// `flutter create --no-pub --platforms web ...` there: only its `web/` is
/// copied, nothing else of it reaches the app), then writes [head] in
/// `web/index.html` and `web/manifest.json` (and its `web/robots.txt`),
/// each time (the folder is not kept: its head is the tool's).
///
/// [iconsPath]: a folder of icons laid out as `web/` (`favicon.png`,
/// `icons/Icon-192.png`, `icons/Icon-512.png`, `icons/Icon-maskable-192.png`,
/// `icons/Icon-maskable-512.png`), its files copied over those of the
/// template each time; relative to the current folder, as [appPath].
Future<void> ensureFuniFlutterWeb({
  required FuniFlutterWebHead head,
  required Future<void> Function(String projectPath) create,
  String appPath = '.',
  String? iconsPath,
}) async {
  final web = Directory(_join(appPath, 'web'));
  if (!web.existsSync()) {
    final temp = await Directory.systemTemp.createTemp('funi_flutter_web_');
    try {
      final project = _join(temp.path, 'project');
      await create(project);
      final created = Directory(_join(project, 'web'));
      if (!created.existsSync()) {
        throw StateError('no web folder created in $project');
      }
      _copyDirectory(created, web);
    } finally {
      await temp.delete(recursive: true);
    }
  }
  if (iconsPath != null) {
    final icons = Directory(iconsPath);
    if (!icons.existsSync()) {
      throw StateError('no icons folder at $iconsPath');
    }
    _copyDirectory(icons, web);
  }
  final index = File(_join(web.path, 'index.html'));
  index.writeAsStringSync(
    funiFlutterWebIndexHtml(index.readAsStringSync(), head),
  );
  final manifest = File(_join(web.path, 'manifest.json'));
  manifest.writeAsStringSync(
    funiFlutterWebManifest(manifest.readAsStringSync(), head),
  );
  final robotsTxt = head.robotsTxt;
  if (robotsTxt != null) {
    File(_join(web.path, 'robots.txt')).writeAsStringSync(robotsTxt);
  }
}

/// [html] (a Flutter `web/index.html`) with the title, the description,
/// the home screen title and the robots of [head].
String funiFlutterWebIndexHtml(String html, FuniFlutterWebHead head) {
  String replaceMeta(String text, String name, String content) =>
      text.replaceFirst(
        RegExp('<meta name="$name" content="[^"]*">'),
        '<meta name="$name" content="${_attribute(content)}">',
      );
  var result = html.replaceFirst(
    RegExp('<title>[^<]*</title>'),
    '<title>${_text(head.title)}</title>',
  );
  result = replaceMeta(result, 'description', head.description);
  result = replaceMeta(result, 'apple-mobile-web-app-title', head.name);
  final robots = RegExp(r'\n *<meta name="robots" content="[^"]*">');
  result = result.replaceAll(robots, '');
  if (head.noIndex) {
    result = result.replaceFirstMapped(
      RegExp(r'( *)<meta name="description" content="[^"]*">'),
      (match) =>
          '${match[0]}\n${match[1]}<meta name="robots" content="noindex">',
    );
  }
  return result;
}

/// [json] (a Flutter `web/manifest.json`) with the name, the description
/// and the colors of [head].
String funiFlutterWebManifest(String json, FuniFlutterWebHead head) {
  final manifest = (jsonDecode(json) as Map).cast<String, Object?>();
  manifest['name'] = head.name;
  manifest['short_name'] = head.name;
  manifest['description'] = head.description;
  final color = head.themeColor;
  if (color != null) {
    manifest['background_color'] = color;
    manifest['theme_color'] = color;
  }
  return '${const JsonEncoder.withIndent('    ').convert(manifest)}\n';
}

String _text(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

String _attribute(String text) => _text(text).replaceAll('"', '&quot;');

String _join(String a, String b) => '$a${Platform.pathSeparator}$b';

void _copyDirectory(Directory from, Directory to) {
  to.createSync(recursive: true);
  for (final entity in from.listSync()) {
    final name = entity.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    final target = _join(to.path, name);
    if (entity is Directory) {
      _copyDirectory(entity, Directory(target));
    } else if (entity is File) {
      entity.copySync(target);
    }
  }
}
