import 'package:funi_site/funi_site.dart';
import 'package:funi_ui/funi_ui.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

void main() => funiUiFlutter.runApp(const FuniSiteFlutterApp());

/// The landing page painted by Flutter: in the language of `?lang=` on the
/// web (English otherwise), switched in place by the language link.
class FuniSiteFlutterApp extends StatefulWidget {
  /// Creates the app, in [lang] at first (the url's otherwise).
  const FuniSiteFlutterApp({super.key, this.lang});

  /// The first language.
  final SiteLang? lang;

  @override
  State<FuniSiteFlutterApp> createState() => _FuniSiteFlutterAppState();
}

class _FuniSiteFlutterAppState extends State<FuniSiteFlutterApp> {
  late var _lang = widget.lang ?? SiteLang.of(Uri.base.queryParameters['lang']);

  @override
  Widget build(BuildContext context) => FuniSiteApp(
    lang: _lang,
    config: siteConfigDev,
    renderer: SiteRenderer.flutter,
    onLanguage: (lang) => setState(() => _lang = lang),
  );
}
