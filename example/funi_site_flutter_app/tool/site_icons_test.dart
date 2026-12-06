// Draws the icons of the site from the funi SiteIconApp, painted by
// Flutter: web_icons/ (copied over the web/ of this app by tool/build.dart:
// the favicon and the icons of its manifest, which the home screen of iOS
// uses too) and ../funi_site_jaspr_app/web/apple-touch-icon.png (the html
// site's favicon is its web/favicon.svg, the same drawing).
//
// `flutter test tool/site_icons_test.dart`
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart' show GlobalKey, RepaintBoundary, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_site/funi_site.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// Each icon file: its path, its size, whether its tile is rounded.
const _icons = [
  ('web_icons/favicon.png', 32, true),
  ('web_icons/icons/Icon-192.png', 192, false),
  ('web_icons/icons/Icon-512.png', 512, false),
  ('web_icons/icons/Icon-maskable-192.png', 192, false),
  ('web_icons/icons/Icon-maskable-512.png', 512, false),
  ('../funi_site_jaspr_app/web/apple-touch-icon.png', 180, false),
];

void main() {
  for (final (path, size, rounded) in _icons) {
    testWidgets(path, (tester) async {
      tester.view.physicalSize = Size(size.toDouble(), size.toDouble());
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: funiUiFlutter.widget(
            SiteIconApp(size: size.toDouble(), rounded: rounded),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        expect((image.width, image.height), (size, size));
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        return data!.buffer.asUint8List();
      });
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!);
    });
  }
}
