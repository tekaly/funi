import 'package:funi_site/funi_site.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'site_build_config.dart';

/// Hydrates the page the build rendered: the same app, in the language of
/// the page (`<html lang>`); jaspr reuses its nodes.
void main() => funiUiJaspr.runApp(
  FuniSiteApp(
    lang: SiteLang.of(web.document.documentElement?.getAttribute('lang')),
    config: buildSiteConfig,
    renderer: SiteRenderer.jaspr,
  ),
);
