import 'package:funi_ui/funi_ui.dart';
import 'package:funi_ui/vector_shape.dart';

/// The Material play glyph (Apache 2.0), in a space of 24 by 24.
const audioPlayGlyphPath = 'M8 5v14l11-7z';

/// The Material pause glyph (Apache 2.0), in a space of 24 by 24.
const audioPauseGlyphPath = 'M6 19h4V5H6v14zm8-14v14h4V5h-4z';

/// A glyph of [path], [size] wide and high, filled with [color]. funi's
/// icons have no play or pause: they are drawn.
Widget audioGlyph(String path, {required double size, required Color color}) =>
    VectorShape(
      path,
      viewBox: const Size(24, 24),
      width: size,
      height: size,
      color: color,
    );
