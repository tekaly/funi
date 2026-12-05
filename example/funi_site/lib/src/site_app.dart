import 'package:funi_ui/funi_ui_material.dart';

import 'site_config.dart';
import 'site_copy.dart';
import 'site_fonts.dart';
import 'site_head.dart';
import 'site_page.dart';
import 'site_scope.dart';
import 'site_theme.dart';

/// The landing page of funi in [lang], the same app for both renderers:
/// its head (SEO, link previews), its theme (light: the html page is
/// rendered before any script, so it cannot know the dark mode of the
/// reader) and its fonts (Poppins, JetBrains Mono).
class FuniSiteApp extends StatelessWidget {
  /// Creates the app.
  const FuniSiteApp({
    super.key,
    required this.lang,
    required this.config,
    required this.renderer,
    this.onLanguage,
    this.notFound = false,
  });

  /// The language of the page.
  final SiteLang lang;

  /// Where the site is served.
  final SiteConfig config;

  /// What shows the page.
  final SiteRenderer renderer;

  /// Switches the language in place (Flutter), see [SiteScope.onLanguage].
  final void Function(SiteLang lang)? onLanguage;

  /// The 404 page instead of the home.
  final bool notFound;

  @override
  Widget build(BuildContext context) {
    final copy = SiteCopy.of(lang);
    final Widget page = notFound
        ? siteNotFoundHead(child: const SiteNotFoundPage())
        : siteHead(lang: lang, config: config, child: const SitePage());
    return MaterialApp(
      title: copy.title,
      debugShowCheckedModeBanner: false,
      locale: lang.locale,
      supportedLocales: [for (final lang in SiteLang.values) lang.locale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: siteTheme,
      themeMode: ThemeMode.light,
      fonts: siteFonts,
      home: SiteScope(
        lang: lang,
        config: config,
        renderer: renderer,
        onLanguage: onLanguage,
        child: page,
      ),
    );
  }
}
