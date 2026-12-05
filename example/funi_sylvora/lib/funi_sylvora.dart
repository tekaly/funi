/// The home and news screens of Sylvora, a fictional nature and culture
/// place (a garden, workshops, residencies), written once against funi_ui: `funiUiFlutter.runApp(const SylvoraApp())` or
/// `funiUiJaspr.runApp(const SylvoraApp())`.
library;

export 'src/app.dart'
    show
        SylvoraApp,
        SylvoraLanguageStore,
        SylvoraThemeStore,
        SylvoraRouterDelegate;
export 'src/article.dart';
export 'src/demo.dart';
export 'src/format.dart';
export 'src/l10n.dart' show SylvoraLocalizations, sylvoraLanguages;
export 'src/model.dart';
export 'src/navigation.dart'
    show
        SylvoraPage,
        SylvoraRoute,
        SylvoraRouteParser,
        SylvoraTab,
        sylvoraRouteOfLink;
export 'src/repository.dart';
export 'src/style.dart'
    show SylvoraPalette, sylvoraDarkTheme, sylvoraFonts, sylvoraTheme;
