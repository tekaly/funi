import 'package:funi_ui/funi_ui.dart';

import 'site_config.dart';
import 'site_copy.dart';

/// The language, the configuration and the renderer of the page, for the
/// widgets below.
class SiteScope extends InheritedWidget {
  /// Gives them to [child].
  const SiteScope({
    super.key,
    required this.lang,
    required this.config,
    required this.renderer,
    this.onLanguage,
    required super.child,
  });

  /// The language of the page.
  final SiteLang lang;

  /// Where the site is served.
  final SiteConfig config;

  /// What shows the page.
  final SiteRenderer renderer;

  /// Switches the language in place (Flutter); null: the language link
  /// opens the page of the other language (html, one url per language).
  final void Function(SiteLang lang)? onLanguage;

  /// The text of [lang].
  SiteCopy get copy => SiteCopy.of(lang);

  /// The nearest scope.
  static SiteScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SiteScope>();
    if (scope == null) {
      throw StateError('No SiteScope above ${context.widget}.');
    }
    return scope;
  }

  @override
  bool updateShouldNotify(SiteScope oldWidget) =>
      lang != oldWidget.lang ||
      config != oldWidget.config ||
      renderer != oldWidget.renderer ||
      onLanguage != oldWidget.onLanguage;
}
