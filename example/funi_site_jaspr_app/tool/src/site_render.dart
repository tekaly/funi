/// The pages of the html site, rendered on the VM.
library;

import 'dart:io';

import 'package:funi_site/funi_site.dart';
import 'package:funi_ui/funi_ui.dart' show Color, FontStyle;
import 'package:funi_ui_jaspr/server.dart';
import 'package:jaspr/dom.dart' as d;
import 'package:jaspr/jaspr.dart' show Component;
import 'package:path/path.dart' as p;

/// The client script, hydrating the pages.
const siteClientScript = 'main.client.dart.js';

/// `#rrggbb`.
String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// The fonts of the first screen, loaded with the page: the latin woff2
/// subsets of Poppins 400 (the text), 600 (the links) and 700 (the
/// headings, the wordmark), 8 KB each.
final _preloadedFonts = [
  for (final font in sitePoppinsFonts)
    if (font.style == FontStyle.normal &&
        const [400, 600, 700].contains(font.weight.value))
      font.web.first.asset,
];

/// More of the head of every page: the icon (and its PNG for a home
/// screen), the color of the browser bar, the fonts of the first screen.
List<Component> get _headExtras => [
  const d.link(rel: 'icon', href: 'favicon.svg', type: 'image/svg+xml'),
  const d.link(rel: 'apple-touch-icon', href: 'apple-touch-icon.png'),
  d.meta(name: 'theme-color', content: _hex(siteTheme.scaffoldBackgroundColor)),
  for (final font in _preloadedFonts)
    d.link(
      rel: 'preload',
      href: font,
      attributes: const {'as': 'font', 'type': 'font/woff2', 'crossorigin': ''},
    ),
];

/// The files of the site rendered for [config], by path in the build: a
/// page per language (`index.html`, `fr/index.html`), the 404 page (no
/// script: nothing to do there), the sitemap and robots.txt.
Future<Map<String, String>> renderSiteFiles(SiteConfig config) async {
  final files = <String, String>{};
  for (final lang in SiteLang.values) {
    files['${lang.path}index.html'] = siteBaseTagFixed(
      await renderFuniPage(
        FuniSiteApp(lang: lang, config: config, renderer: SiteRenderer.jaspr),
        base: config.basePath,
        scripts: const [siteClientScript],
        head: _headExtras,
      ),
      config.basePath,
    );
  }
  files['404.html'] = siteBaseTagFixed(
    await renderFuniPage(
      FuniSiteApp(
        lang: SiteLang.en,
        config: config,
        renderer: SiteRenderer.jaspr,
        notFound: true,
      ),
      base: config.basePath,
      head: _headExtras,
    ),
    config.basePath,
  );
  files['sitemap.xml'] = siteSitemapXml(config);
  files['robots.txt'] = siteRobotsTxt(config);
  return files;
}

/// [html] with its `<base href="...">` written without the closing slash
/// jaspr gives it: a host serving a site at the root of an address of
/// its own may rewrite exactly `<base href="/<site>/">` to `/`.
String siteBaseTagFixed(String html, String basePath) =>
    html.replaceFirst('<base href="$basePath"/>', '<base href="$basePath">');

/// Writes [files] in the folder [buildPath].
void writeSiteFiles(String buildPath, Map<String, String> files) {
  for (final MapEntry(key: path, value: content) in files.entries) {
    File(p.joinAll([buildPath, ...p.posix.split(path)]))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }
}
