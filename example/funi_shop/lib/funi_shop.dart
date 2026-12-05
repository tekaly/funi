/// Brumaverger, a fictional orchard shop written once against funi_ui:
/// `funiUiFlutter.runApp(const ShopApp(), urlStrategy: FuniUrlStrategy.path)`
/// or `funiUiJaspr.runApp(...)`, each page at its path. A demo: the
/// checkout asks for no payment, nothing is sent.
library;

export 'src/app.dart' show ShopApp, ShopLanguageStore, ShopShell;
export 'src/cart.dart';
export 'src/catalog.dart';
export 'src/format.dart';
export 'src/l10n.dart' show ShopLocalizations, shopLanguages, ShopL10nLabels;
export 'src/navigation.dart';
export 'src/style.dart' show shopFonts, shopSeedColor, shopTheme;
export 'src/widgets.dart' show ProductPicture, ShopLogo;
