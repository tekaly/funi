/// The configuration of a build of the site: `tool/build_site.dart` renders
/// the pages with it and passes it to the client build as defines, so the
/// hydrated app is the one of the page (its head included).
library;

import 'package:funi_site/funi_site.dart';

/// The define of the url of the site.
const siteUrlDefine = 'FUNI_SITE_URL';

/// The define of the url of the Flutter page.
const siteFlutterUrlDefine = 'FUNI_SITE_FLUTTER_URL';

/// The define of whether search engines may index the site.
const siteIndexDefine = 'FUNI_SITE_INDEX';

/// The define of the `<base href>` of the pages.
const siteBaseDefine = 'FUNI_SITE_BASE';

/// The defines of [config], for the client build.
Map<String, String> siteConfigDefines(SiteConfig config) => {
  siteUrlDefine: '${config.siteUrl}',
  siteFlutterUrlDefine: '${config.flutterUrl}',
  siteIndexDefine: '${config.indexable}',
  siteBaseDefine: config.basePath,
};

/// The configuration of this build (the dev site by default).
SiteConfig get buildSiteConfig {
  const url = String.fromEnvironment(siteUrlDefine);
  const flutterUrl = String.fromEnvironment(siteFlutterUrlDefine);
  const indexable = bool.fromEnvironment(siteIndexDefine);
  const basePath = String.fromEnvironment(siteBaseDefine);
  if (url.isEmpty) {
    return siteConfigDev;
  }
  return SiteConfig(
    siteUrl: Uri.parse(url),
    flutterUrl: flutterUrl.isEmpty
        ? siteConfigDev.flutterUrl
        : Uri.parse(flutterUrl),
    indexable: indexable,
    basePath: basePath.isEmpty ? null : basePath,
  );
}
