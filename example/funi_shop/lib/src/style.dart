import 'package:funi_demo_fonts/funi_demo_fonts.dart';
import 'package:funi_ui/funi_ui_material.dart';

/// The russet red of the orchard's apples: the seed of the colors.
const shopSeedColor = Color(0xFF9C3D2E);

/// The cream of the pages.
const shopCream = Color(0xFFFBF6EE);

/// The ink of the titles and of the labels drawn on the products.
const shopInk = Color(0xFF3B2A20);

/// The line around the cards.
const shopLine = Color(0xFFE8DCCB);

/// The green of the leaf of the logo.
const shopLeaf = Color(0xFF5E8C3A);

/// The lids and caps of the drawings.
const shopLid = Color(0xFF4A3B30);

/// The fonts of the shop (`MaterialApp.fonts`): Poppins.
const shopFonts = poppinsFonts;

/// The theme of the shop: Material 3 colors from [shopSeedColor], cream
/// pages, flat cards with a line, outlined fields, in Poppins.
final shopTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: shopSeedColor),
  fontFamily: poppinsFontFamily,
  scaffoldBackgroundColor: shopCream,
  appBarTheme: const AppBarThemeData(
    backgroundColor: shopCream,
    foregroundColor: shopInk,
    centerTitle: false,
    toolbarHeight: 68,
    scrolledUnderElevation: 0,
  ),
  cardTheme: const CardThemeData(
    color: Color(0xFFFFFFFF),
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: shopLine),
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  ),
  inputDecorationTheme: const InputDecorationThemeData(
    border: OutlineInputBorder(),
  ),
);
