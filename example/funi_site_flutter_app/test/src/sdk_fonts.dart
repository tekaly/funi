import 'dart:io';

import 'package:flutter/services.dart' show ByteData, FontLoader;

var _loaded = false;

/// Loads Roboto, the font Flutter draws a Material app in on a device, from
/// the Flutter SDK running the test (`bin/cache/artifacts/material_fonts`):
/// a test then lays the texts out as a device does, not in the square
/// glyphs of the test font. Call it in `tester.runAsync` (it reads files).
Future<void> loadSdkRoboto() async {
  if (_loaded) {
    return;
  }
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) {
    throw StateError('FLUTTER_ROOT is not set: run with flutter test');
  }
  final loader = FontLoader('Roboto');
  for (final name in const ['Regular', 'Italic', 'Medium', 'Bold', 'Black']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$name.ttf',
    );
    loader.addFont(
      file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
    );
  }
  await loader.load();
  _loaded = true;
}
