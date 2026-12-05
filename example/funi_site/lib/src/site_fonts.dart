import 'package:funi_ui/funi_ui.dart';

part 'site_web_fonts.g.dart';

/// The family of the site: Poppins.
const sitePoppinsFontFamily = 'Poppins';

/// The family of the code: JetBrains Mono, its "NL" cut (no ligatures).
const siteMonoFontFamily = 'JetBrains Mono';

const _fonts = 'packages/funi_site/fonts';

/// The Poppins files of the site: regular, medium (500), semi bold (600)
/// and bold (700).
const sitePoppinsFonts = <FontAsset>[
  FontAsset(
    sitePoppinsFontFamily,
    '$_fonts/poppins/Poppins-Regular.ttf',
    web: _poppinsRegularWeb,
  ),
  FontAsset(
    sitePoppinsFontFamily,
    '$_fonts/poppins/Poppins-Medium.ttf',
    weight: FontWeight.w500,
    web: _poppinsMediumWeb,
  ),
  FontAsset(
    sitePoppinsFontFamily,
    '$_fonts/poppins/Poppins-SemiBold.ttf',
    weight: FontWeight.w600,
    web: _poppinsSemiBoldWeb,
  ),
  FontAsset(
    sitePoppinsFontFamily,
    '$_fonts/poppins/Poppins-Bold.ttf',
    weight: FontWeight.w700,
    web: _poppinsBoldWeb,
  ),
];

/// The JetBrains Mono NL file of the code.
const siteMonoFonts = <FontAsset>[
  FontAsset(
    siteMonoFontFamily,
    '$_fonts/jetbrains_mono/JetBrainsMonoNL-Regular.ttf',
    web: _jetBrainsMonoNLRegularWeb,
  ),
];

/// The fonts of the site, for `MaterialApp.fonts`: TTF files for Flutter,
/// woff2 subsets for the html (latin, latin-ext, the rest of the font: the
/// browser downloads the subsets a page uses; cut by tool/web_fonts.dart),
/// served with the page (no font host). The app of a renderer declares
/// its folders as assets, the TTF ones in the Flutter app
/// (`flutter: assets:`):
///
/// ```yaml
/// - packages/funi_site/fonts/poppins/
/// - packages/funi_site/fonts/jetbrains_mono/
/// ```
///
/// the woff2 ones in the jaspr app (`funi: assets:`):
///
/// ```yaml
/// - packages/funi_site/fonts/poppins/web/
/// - packages/funi_site/fonts/jetbrains_mono/web/
/// ```
const siteFonts = <FontAsset>[...sitePoppinsFonts, ...siteMonoFonts];
