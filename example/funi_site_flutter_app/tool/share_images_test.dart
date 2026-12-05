// Draws the share images of the html site (`og:image`, 1200 x 630): the
// funi SiteShareApp painted by Flutter, in Roboto, into
// ../funi_site_jaspr_app/web/og/<lang>.png.
//
// `flutter test tool/share_images_test.dart`
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart' show GlobalKey, RepaintBoundary, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_site/funi_site.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

import '../test/src/sdk_fonts.dart';

void main() {
  for (final lang in SiteLang.values) {
    testWidgets('the share image in ${lang.code}', (tester) async {
      tester.view.physicalSize = Size(
        siteShareImageWidth.toDouble(),
        siteShareImageHeight.toDouble(),
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(loadSdkRoboto);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: funiUiFlutter.widget(SiteShareApp(lang)),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        return data!.buffer.asUint8List();
      });
      final file = File('../funi_site_jaspr_app/web/og/${lang.code}.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!);
      expect(file.lengthSync(), greaterThan(10000));
    });
  }
}
