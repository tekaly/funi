// Draws the icon of the funi pages (the site and the demos) from the funi
// SiteIconApp, painted by Flutter:
// - ../funi_web_icons: the favicon and the icons of the manifest of the
//   Flutter apps (iOS takes its home screen icon there too), copied over
//   their web/ by their tool/build.dart;
// - the web/apple-touch-icon.png of each html app; its favicon is
//   ../funi_site_jaspr_app/web/favicon.svg (the same drawing), copied to
//   the web/ of the html demos.
//
// `flutter test tool/site_icons_test.dart`
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart' show GlobalKey, RepaintBoundary, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_site/funi_site.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// The html apps.
const _htmlApps = [
  'funi_site_jaspr_app',
  'funi_counter_jaspr_app',
  'funi_sylvora_jaspr_app',
  'funi_shop_jaspr_app',
  'funi_playground_jaspr_app',
];

/// Each icon file: its path, its size, whether its tile is rounded.
final _icons = [
  ('../funi_web_icons/favicon.png', 32, true),
  ('../funi_web_icons/icons/Icon-192.png', 192, false),
  ('../funi_web_icons/icons/Icon-512.png', 512, false),
  ('../funi_web_icons/icons/Icon-maskable-192.png', 192, false),
  ('../funi_web_icons/icons/Icon-maskable-512.png', 512, false),
  for (final app in _htmlApps) ('../$app/web/apple-touch-icon.png', 180, false),
];

void main() {
  test('the favicon of the html demos: the site\'s', () {
    final svg = File('../funi_site_jaspr_app/web/favicon.svg');
    for (final app in _htmlApps.skip(1)) {
      svg.copySync('../$app/web/favicon.svg');
    }
  });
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
