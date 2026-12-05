import 'site_config.dart';

/// The sitemap of the site: a page per language, each with its
/// alternates (`hreflang`).
String siteSitemapXml(SiteConfig config) {
  final buffer = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
      'xmlns:xhtml="http://www.w3.org/1999/xhtml">',
    );
  final alternates = {
    for (final lang in SiteLang.values) lang.code: config.pageUrl(lang),
    'x-default': config.pageUrl(SiteLang.en),
  };
  for (final lang in SiteLang.values) {
    buffer
      ..writeln('  <url>')
      ..writeln('    <loc>${config.pageUrl(lang)}</loc>');
    for (final MapEntry(key: code, value: url) in alternates.entries) {
      buffer.writeln(
        '    <xhtml:link rel="alternate" hreflang="$code" href="$url"/>',
      );
    }
    buffer.writeln('  </url>');
  }
  buffer.writeln('</urlset>');
  return buffer.toString();
}

/// The robots.txt of the site: everything allowed and the sitemap when
/// indexable, everything disallowed otherwise. Search engines read it at
/// the root of a host only: on a sub path (the dev site), the `noindex` of
/// the pages does the work.
String siteRobotsTxt(SiteConfig config) => config.indexable
    ? 'User-agent: *\nAllow: /\n\nSitemap: ${config.siteUrl.resolve('sitemap.xml')}\n'
    : 'User-agent: *\nDisallow: /\n';
