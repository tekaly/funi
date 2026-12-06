import 'package:funi_ui/funi_ui_material.dart';

import 'site_style.dart';
import 'site_theme.dart';
import 'site_widgets.dart';

/// The icon of the site, [size] pixels square: the two dots of the
/// wordmark, the blue of Flutter and the orange of html, on the paper. The
/// drawing of funi_site_jaspr_app's `web/favicon.svg` (in a 64 unit square:
/// the tile rounded 16, two dots 22 wide and 2 apart). Captured by
/// funi_site_flutter_app's `tool/site_icons_test.dart`.
///
/// [rounded]: the tile of the favicon, its corners transparent; otherwise
/// the whole square, as a home screen wants it (iOS rounds it, Android
/// crops a maskable icon: the dots stay in its safe circle).
class SiteIconApp extends StatelessWidget {
  /// Creates the icon, [size] pixels square.
  const SiteIconApp({super.key, required this.size, this.rounded = true});

  /// Its width and height.
  final double size;

  /// Whether the tile has rounded corners.
  final bool rounded;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: siteTheme,
    themeMode: ThemeMode.light,
    home: _SiteIcon(size: size, rounded: rounded),
  );
}

class _SiteIcon extends StatelessWidget {
  const _SiteIcon({required this.size, required this.rounded});

  final double size;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    final unit = size / 64;
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: style.paper,
          borderRadius: BorderRadius.circular(rounded ? 16 * unit : 0),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RendererDot(style.flutterBlue, size: 22 * unit),
              SizedBox(width: 2 * unit),
              RendererDot(style.htmlOrange, size: 22 * unit),
            ],
          ),
        ),
      ),
    );
  }
}
