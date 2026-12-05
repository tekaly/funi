import 'package:funi_ui/funi_ui_material.dart';

import 'site_config.dart';
import 'site_copy.dart';
import 'site_fonts.dart';
import 'site_head.dart';
import 'site_style.dart';
import 'site_theme.dart';
import 'site_widgets.dart';

/// The share image of [lang] (link previews, `og:image`): the wordmark,
/// the heading of the page, the two renderers. Captured at
/// [siteShareImageWidth] x [siteShareImageHeight] by funi_site_flutter_app's
/// `tool/share_images_test.dart`.
class SiteShareApp extends StatelessWidget {
  /// Creates the image of [lang].
  const SiteShareApp(this.lang, {super.key});

  /// Its language.
  final SiteLang lang;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: siteTheme,
    themeMode: ThemeMode.light,
    fonts: siteFonts,
    home: _ShareCard(SiteCopy.of(lang)),
  );
}

class _ShareCard extends StatelessWidget {
  const _ShareCard(this.copy);

  final SiteCopy copy;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    Widget renderer(Color color, String name) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RendererDot(color, size: 18),
        const SizedBox(width: 12),
        Text(name, style: style.label.copyWith(fontSize: 28)),
      ],
    );
    // A Scaffold: the Material of the texts.
    return Scaffold(
      backgroundColor: style.paper,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(80, 64, 80, 64),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Wordmark(size: 150),
            const Spacer(),
            Text(
              copy.heroTitle,
              style: style.h1.copyWith(fontSize: 64, letterSpacing: -1.5),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                renderer(style.flutterBlue, 'Flutter'),
                const SizedBox(width: 40),
                renderer(style.htmlOrange, 'html'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
