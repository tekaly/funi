import 'package:funi_ui/funi_ui.dart';

part 'demo_web_fonts.g.dart';

/// The family of the demos and of the landing site: Poppins. The value of
/// `ThemeData(fontFamily:)` of an app listing [poppinsFonts] in its
/// `MaterialApp.fonts`.
const poppinsFontFamily = 'Poppins';

/// The family of the code: JetBrains Mono, its "NL" cut (no ligatures).
const jetBrainsMonoFontFamily = 'JetBrains Mono';

const _fonts = 'packages/funi_demo_fonts/fonts';

/// The upright Poppins files: regular, medium (500), semi bold (600) and
/// bold (700), the weights of a Material app (a heavier text is drawn in
/// the bold file). For `MaterialApp.fonts`: TTF files for Flutter, woff2
/// subsets for the html (latin, latin-ext, the rest of the font: the
/// browser downloads the subsets a page uses; cut by tool/web_fonts.dart),
/// served with the app (no font host). The app of a renderer declares
/// their folder as assets, the TTF one in the Flutter app
/// (`flutter: assets:`):
///
/// ```yaml
/// - packages/funi_demo_fonts/fonts/poppins/
/// ```
///
/// the woff2 one in the jaspr app (`funi: assets:`):
///
/// ```yaml
/// - packages/funi_demo_fonts/fonts/poppins/web/
/// ```
const poppinsFonts = <FontAsset>[
  FontAsset(
    poppinsFontFamily,
    '$_fonts/poppins/Poppins-Regular.ttf',
    web: _poppinsRegularWeb,
  ),
  FontAsset(
    poppinsFontFamily,
    '$_fonts/poppins/Poppins-Medium.ttf',
    weight: FontWeight.w500,
    web: _poppinsMediumWeb,
  ),
  FontAsset(
    poppinsFontFamily,
    '$_fonts/poppins/Poppins-SemiBold.ttf',
    weight: FontWeight.w600,
    web: _poppinsSemiBoldWeb,
  ),
  FontAsset(
    poppinsFontFamily,
    '$_fonts/poppins/Poppins-Bold.ttf',
    weight: FontWeight.w700,
    web: _poppinsBoldWeb,
  ),
];

/// The italic Poppins file (regular weight), in the same folders: for an
/// app with italic text, next to [poppinsFonts]
/// (`fonts: [...poppinsFonts, poppinsItalicFont]`).
const poppinsItalicFont = FontAsset(
  poppinsFontFamily,
  '$_fonts/poppins/Poppins-Italic.ttf',
  style: FontStyle.italic,
  web: _poppinsItalicWeb,
);

/// The italic Poppins file of weight 600 (SemiBold Italic), in the same
/// folders: for an app with italic text of that weight, next to
/// [poppinsItalicFont]. Without it, the face of such a text is made up
/// from the faces there, and Flutter and a browser make it up differently
/// (Flutter slants the SemiBold face, the browser thickens the Italic one).
const poppinsSemiBoldItalicFont = FontAsset(
  poppinsFontFamily,
  '$_fonts/poppins/Poppins-SemiBoldItalic.ttf',
  weight: FontWeight.w600,
  style: FontStyle.italic,
  web: _poppinsSemiBoldItalicWeb,
);

/// The JetBrains Mono NL file of the code (regular), its folders
/// `packages/funi_demo_fonts/fonts/jetbrains_mono/` (TTF) and
/// `packages/funi_demo_fonts/fonts/jetbrains_mono/web/` (woff2).
const jetBrainsMonoFonts = <FontAsset>[
  FontAsset(
    jetBrainsMonoFontFamily,
    '$_fonts/jetbrains_mono/JetBrainsMonoNL-Regular.ttf',
    web: _jetBrainsMonoNLRegularWeb,
  ),
];

/// Every font of the package: [poppinsFonts], [poppinsItalicFont],
/// [poppinsSemiBoldItalicFont] and [jetBrainsMonoFonts].
const demoFonts = <FontAsset>[
  ...poppinsFonts,
  poppinsItalicFont,
  poppinsSemiBoldItalicFont,
  ...jetBrainsMonoFonts,
];
