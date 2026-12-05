import 'package:funi_demo_fonts/funi_demo_fonts.dart';
import 'package:funi_ui/funi_ui.dart';

/// The family of the site: Poppins.
const sitePoppinsFontFamily = poppinsFontFamily;

/// The family of the code: JetBrains Mono, its "NL" cut (no ligatures).
const siteMonoFontFamily = jetBrainsMonoFontFamily;

/// The Poppins files of the site: regular, medium (500), semi bold (600)
/// and bold (700).
const sitePoppinsFonts = poppinsFonts;

/// The JetBrains Mono NL file of the code.
const siteMonoFonts = jetBrainsMonoFonts;

/// The fonts of the site, for `MaterialApp.fonts`: the ones of the demos
/// (funi_demo_fonts: TTF files for Flutter, woff2 subsets for the html),
/// served with the page (no font host). The app of a renderer declares
/// their folders as assets, the TTF ones in the Flutter app
/// (`flutter: assets:`):
///
/// ```yaml
/// - packages/funi_demo_fonts/fonts/poppins/
/// - packages/funi_demo_fonts/fonts/jetbrains_mono/
/// ```
///
/// the woff2 ones in the jaspr app (`funi: assets:`):
///
/// ```yaml
/// - packages/funi_demo_fonts/fonts/poppins/web/
/// - packages/funi_demo_fonts/fonts/jetbrains_mono/web/
/// ```
const siteFonts = <FontAsset>[...sitePoppinsFonts, ...siteMonoFonts];
