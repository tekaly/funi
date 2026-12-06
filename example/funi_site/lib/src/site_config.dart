import 'package:funi_ui/funi_ui.dart';

/// A language of the site: English at the root, French under `fr/`.
enum SiteLang {
  /// English, the default (`x-default`).
  en('en', 'en_US', ''),

  /// French.
  fr('fr', 'fr_FR', 'fr/');

  const SiteLang(this.code, this.ogLocale, this.path);

  /// The language tag (`<html lang>`, `hreflang`).
  final String code;

  /// The Open Graph locale.
  final String ogLocale;

  /// The path of its page, relative to the site url.
  final String path;

  /// Its locale.
  Locale get locale => Locale(code);

  /// The other language.
  SiteLang get other => this == en ? fr : en;

  /// The language of a tag (`fr-FR`, `fr`), English when unknown.
  static SiteLang of(String? tag) {
    final code = tag?.split(RegExp('[-_]')).first.toLowerCase();
    return values.firstWhere((lang) => lang.code == code, orElse: () => en);
  }
}

/// The renderer showing the page: the html one says so, and links to the
/// Flutter one, and back.
enum SiteRenderer {
  /// jaspr: html, prerendered then hydrated.
  jaspr,

  /// Flutter: painted.
  flutter,
}

/// Where the site is served and whether search engines may index it.
class SiteConfig {
  /// Creates a configuration.
  const SiteConfig({
    required this.siteUrl,
    required this.flutterUrl,
    this.indexable = false,
    this._basePath,
  });

  /// The url of the html site, with its trailing slash: the canonical url
  /// of the English page; the French one is under `fr/`.
  final Uri siteUrl;

  /// The url of the same page painted by Flutter.
  final Uri flutterUrl;

  /// Whether search engines may index the pages (`noindex` otherwise: the
  /// dev site, until the site has its own address).
  final bool indexable;

  /// The url of the page of [lang].
  Uri pageUrl(SiteLang lang) => siteUrl.resolve(lang.path);

  /// The url of the Flutter page in [lang].
  Uri flutterPageUrl(SiteLang lang) => lang == SiteLang.en
      ? flutterUrl
      : flutterUrl.replace(queryParameters: {'lang': lang.code});

  /// The url of the share image of [lang] (1200 x 630).
  Uri shareImageUrl(SiteLang lang) => siteUrl.resolve('og/${lang.code}.png');

  final String? _basePath;

  /// The `<base href>` of its pages: the path of [siteUrl]
  /// (`/exp/funi_site/`), or the path the files are stored under when the
  /// site is served at the root of an address of its own (`/funi/`,
  /// served as `/` at `funi.wannahub.net`).
  String get basePath => _basePath ?? siteUrl.path;
}

/// Where the demos and the dev site are hosted.
const _devHost = 'https://tkhostelio-dev.web.app/exp/';

/// The dev site (not indexed).
final siteConfigDev = SiteConfig(
  siteUrl: Uri.parse('${_devHost}funi_site/'),
  flutterUrl: Uri.parse('${_devHost}funi_site_flutter/'),
);

/// The path the files of [siteConfigProd] are stored under on its host.
const siteProdBasePath = '/funi/';

/// The site at its own address: indexed. The pages are stored under
/// [siteProdBasePath] (their `<base href>`), which its host serves as
/// `/`. The Flutter page and the demos stay on the dev host, but the
/// playground ([SiteDemo.playground]).
final siteConfigProd = SiteConfig(
  siteUrl: Uri.parse('https://funi.wannahub.net/'),
  flutterUrl: siteConfigDev.flutterUrl,
  indexable: true,
  basePath: siteProdBasePath,
);

/// A demo app of funi: its jaspr and its Flutter sites.
enum SiteDemo {
  /// Flutter's counter app.
  counter('counter'),

  /// The app of a fictional nature and culture place.
  sylvora('sylvora'),

  /// Brumaverger, a fictional orchard shop.
  shop('shop'),

  /// Every widget, on prod at its own addresses.
  playground(
    'playground',
    prodHtmlUrl: 'https://funi-playground.wannahub.net/',
    prodFlutterUrl: 'https://funi-playground-flutter.wannahub.net/',
  );

  const SiteDemo(this.id, {this.prodHtmlUrl, this.prodFlutterUrl});

  /// The id of its sites (`funi_ui_jaspr_<id>`, `funi_ui_flutter_<id>`).
  final String id;

  /// The address of its html version on prod, null when it is on the dev
  /// host only.
  final String? prodHtmlUrl;

  /// The address of its Flutter version on prod, null when it is on the
  /// dev host only.
  final String? prodFlutterUrl;

  /// Its html version (jaspr): on prod when it is there, the dev host
  /// otherwise.
  Uri get htmlUrl => Uri.parse(prodHtmlUrl ?? '${_devHost}funi_ui_jaspr_$id/');

  /// Its Flutter version: on prod when it is there, the dev host
  /// otherwise.
  Uri get flutterUrl =>
      Uri.parse(prodFlutterUrl ?? '${_devHost}funi_ui_flutter_$id/');
}

/// Tekartik, who makes funi.
final tekartikUrl = Uri.parse('https://tekartik.com/');

/// The legal notice of Tekartik in [lang].
Uri legalNoticeUrl(SiteLang lang) => tekartikUrl.resolve(
  lang == SiteLang.en ? 'legal/' : 'fr/mentions-legales/',
);

/// The year of the copyright line.
const siteYear = 2026;
