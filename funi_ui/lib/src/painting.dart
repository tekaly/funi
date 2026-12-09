import 'dart:math' as math;
import 'dart:typed_data';

import 'package:meta/meta.dart';

/// A 32 bit ARGB color, as a Flutter `Color` (`Color(0xFF6750A4)`).
@immutable
class Color {
  /// Creates a color from the lower 32 bits of [value], `0xAARRGGBB`.
  const Color(int value) : _value = value & 0xFFFFFFFF;

  /// Creates a color from its alpha, red, green and blue channels (0-255).
  const Color.fromARGB(int a, int r, int g, int b)
    : _value =
          (((a & 0xff) << 24) |
              ((r & 0xff) << 16) |
              ((g & 0xff) << 8) |
              (b & 0xff)) &
          0xFFFFFFFF;

  final int _value;

  /// The color as `0xAARRGGBB`.
  int toARGB32() => _value;

  /// The alpha channel, 0 (transparent) to 255 (opaque).
  int get alpha => (_value >> 24) & 0xff;

  /// The red channel, 0-255.
  int get red => (_value >> 16) & 0xff;

  /// The green channel, 0-255.
  int get green => (_value >> 8) & 0xff;

  /// The blue channel, 0-255.
  int get blue => _value & 0xff;

  /// A copy of this color with the given [alpha] (0-255).
  Color withAlpha(int alpha) => Color.fromARGB(alpha, red, green, blue);

  /// A copy of this color with the given channels, each from 0 to 1, as
  /// Flutter's `Color.withValues` (sRGB only): `color.withValues(alpha: .12)`.
  Color withValues({double? alpha, double? red, double? green, double? blue}) {
    int channel(double? value, int current) =>
        value == null ? current : (value.clamp(0, 1) * 255).round();
    return Color.fromARGB(
      channel(alpha, this.alpha),
      channel(red, this.red),
      channel(green, this.green),
      channel(blue, this.blue),
    );
  }

  /// The relative luminance of this color, from 0 (black) to 1 (white), as
  /// Flutter's `Color.computeLuminance` (WCAG).
  double computeLuminance() {
    double linear(int channel) {
      final value = channel / 255;
      return value <= 0.03928
          ? value / 12.92
          : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * linear(red) +
        0.7152 * linear(green) +
        0.0722 * linear(blue);
  }

  /// [foreground] painted over [background], as Flutter's
  /// `Color.alphaBlend`.
  static Color alphaBlend(Color foreground, Color background) {
    final alpha = foreground.alpha / 255;
    if (alpha == 0) {
      return background;
    }
    final invAlpha = 1 - alpha;
    var backAlpha = background.alpha / 255;
    int round(double value) => (value * 255).round().clamp(0, 255);
    if (backAlpha == 1) {
      int channel(int fore, int back) =>
          round((alpha * fore + invAlpha * back) / 255);
      return Color.fromARGB(
        255,
        channel(foreground.red, background.red),
        channel(foreground.green, background.green),
        channel(foreground.blue, background.blue),
      );
    }
    backAlpha = backAlpha * invAlpha;
    final outAlpha = alpha + backAlpha;
    int channel(int fore, int back) =>
        round((fore * alpha + back * backAlpha) / 255 / outAlpha);
    return Color.fromARGB(
      round(outAlpha),
      channel(foreground.red, background.red),
      channel(foreground.green, background.green),
      channel(foreground.blue, background.blue),
    );
  }

  /// The color between [a] and [b] at [t] (0 is [a], 1 is [b]), as
  /// Flutter's `Color.lerp`: a null color is its other one, transparent.
  static Color? lerp(Color? a, Color? b, double t) {
    if (a == null && b == null) {
      return null;
    }
    a ??= b!.withAlpha(0);
    b ??= a.withAlpha(0);
    int channel(int from, int to) =>
        (from + (to - from) * t).round().clamp(0, 255);
    return Color.fromARGB(
      channel(a.alpha, b.alpha),
      channel(a.red, b.red),
      channel(a.green, b.green),
      channel(a.blue, b.blue),
    );
  }

  @override
  bool operator ==(Object other) => other is Color && other._value == _value;

  @override
  int get hashCode => _value.hashCode;

  @override
  String toString() =>
      'Color(0x${_value.toRadixString(16).padLeft(8, '0').toUpperCase()})';
}

/// Whether a theme is light or dark.
enum Brightness {
  /// Dark text on a light background.
  light,

  /// Light text on a dark background.
  dark,
}

/// The thickness of the glyphs of a font, 100 to 900.
@immutable
class FontWeight {
  const FontWeight._(this.value);

  /// The weight, 100 (thin) to 900 (black).
  final int value;

  /// Thin.
  static const w100 = FontWeight._(100);

  /// Extra-light.
  static const w200 = FontWeight._(200);

  /// Light.
  static const w300 = FontWeight._(300);

  /// Normal / regular / plain.
  static const w400 = FontWeight._(400);

  /// Medium.
  static const w500 = FontWeight._(500);

  /// Semi-bold.
  static const w600 = FontWeight._(600);

  /// Bold.
  static const w700 = FontWeight._(700);

  /// Extra-bold.
  static const w800 = FontWeight._(800);

  /// Black, the most thick.
  static const w900 = FontWeight._(900);

  /// The default font weight, [w400].
  static const normal = w400;

  /// A commonly used font weight that is heavier than normal, [w700].
  static const bold = w700;

  @override
  bool operator ==(Object other) => other is FontWeight && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'FontWeight.w$value';
}

/// Whether the glyphs are upright or slanted, as a Flutter `FontStyle`.
enum FontStyle {
  /// Upright glyphs.
  normal,

  /// Glyphs designed for slanting.
  italic,
}

/// A line drawn on text, as a Flutter `TextDecoration`: none, underline,
/// overline, line through, or a [TextDecoration.combine] of them.
@immutable
class TextDecoration {
  const TextDecoration._(this._mask);

  /// The lines of all the [decorations].
  factory TextDecoration.combine(List<TextDecoration> decorations) {
    var mask = 0;
    for (final decoration in decorations) {
      mask |= decoration._mask;
    }
    return TextDecoration._(mask);
  }

  final int _mask;

  /// No line.
  static const none = TextDecoration._(0);

  /// A line below the text.
  static const underline = TextDecoration._(0x1);

  /// A line above the text.
  static const overline = TextDecoration._(0x2);

  /// A line through the text.
  static const lineThrough = TextDecoration._(0x4);

  /// Whether this decoration draws the lines of [other].
  bool contains(TextDecoration other) => (_mask | other._mask) == _mask;

  @override
  bool operator ==(Object other) =>
      other is TextDecoration && other._mask == _mask;

  @override
  int get hashCode => _mask.hashCode;

  @override
  String toString() {
    if (_mask == 0) {
      return 'TextDecoration.none';
    }
    final names = [
      if (contains(underline)) 'underline',
      if (contains(overline)) 'overline',
      if (contains(lineThrough)) 'lineThrough',
    ];
    return names.length == 1
        ? 'TextDecoration.${names.single}'
        : 'TextDecoration.combine([${names.join(', ')}])';
  }
}

/// How to paint text, as a Flutter `TextStyle`: null fields are inherited
/// from the enclosing style (the enclosing span of a rich text too).
@immutable
class TextStyle {
  /// Creates a text style.
  const TextStyle({
    this.color,
    this.backgroundColor,
    this.fontSize,
    this.fontWeight,
    this.fontStyle,
    this.fontFamily,
    this.letterSpacing,
    this.height,
    this.decoration,
    this.decorationColor,
  });

  /// The color of the text.
  final Color? color;

  /// The color behind the text.
  final Color? backgroundColor;

  /// The size of the glyphs, in logical pixels.
  final double? fontSize;

  /// The thickness of the glyphs.
  final FontWeight? fontWeight;

  /// Upright or italic glyphs.
  final FontStyle? fontStyle;

  /// The name of the font.
  final String? fontFamily;

  /// The space between letters, in logical pixels.
  final double? letterSpacing;

  /// The height of a line, as a multiple of [fontSize].
  final double? height;

  /// The lines drawn on the text (an underline...).
  final TextDecoration? decoration;

  /// The color of the [decoration] lines (the text color by default).
  final Color? decorationColor;

  /// A copy of this style with the given fields replaced.
  TextStyle copyWith({
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    String? fontFamily,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
  }) => TextStyle(
    color: color ?? this.color,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    fontSize: fontSize ?? this.fontSize,
    fontWeight: fontWeight ?? this.fontWeight,
    fontStyle: fontStyle ?? this.fontStyle,
    fontFamily: fontFamily ?? this.fontFamily,
    letterSpacing: letterSpacing ?? this.letterSpacing,
    height: height ?? this.height,
    decoration: decoration ?? this.decoration,
    decorationColor: decorationColor ?? this.decorationColor,
  );

  /// This style with the non null fields of [other] on top.
  TextStyle merge(TextStyle? other) {
    if (other == null) {
      return this;
    }
    return copyWith(
      color: other.color,
      backgroundColor: other.backgroundColor,
      fontSize: other.fontSize,
      fontWeight: other.fontWeight,
      fontStyle: other.fontStyle,
      fontFamily: other.fontFamily,
      letterSpacing: other.letterSpacing,
      height: other.height,
      decoration: other.decoration,
      decorationColor: other.decorationColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TextStyle &&
      other.color == color &&
      other.backgroundColor == backgroundColor &&
      other.fontSize == fontSize &&
      other.fontWeight == fontWeight &&
      other.fontStyle == fontStyle &&
      other.decoration == decoration &&
      other.decorationColor == decorationColor &&
      other.fontFamily == fontFamily &&
      other.letterSpacing == letterSpacing &&
      other.height == height;

  @override
  int get hashCode => Object.hash(
    color,
    backgroundColor,
    fontSize,
    fontWeight,
    fontStyle,
    fontFamily,
    letterSpacing,
    height,
    decoration,
    decorationColor,
  );

  @override
  String toString() => 'TextStyle($fontSize, $fontWeight, $color)';
}

/// How the lines of a text are aligned, as a Flutter `TextAlign`.
enum TextAlign {
  /// On the left edge.
  left,

  /// On the right edge.
  right,

  /// In the center.
  center,

  /// Stretched to both edges (except the last line).
  justify,

  /// On the leading edge (left in left-to-right text).
  start,

  /// On the trailing edge (right in left-to-right text).
  end,
}

/// How a text cut by its max lines ends, as a Flutter `TextOverflow`.
enum TextOverflow {
  /// Cut.
  clip,

  /// Faded out.
  fade,

  /// With an ellipsis (…).
  ellipsis,

  /// Drawn outside its box.
  visible,
}

/// Where an image comes from, as a Flutter `ImageProvider`: the network
/// ([NetworkImage]) or the assets of the app ([AssetImage]).
@immutable
sealed class ImageProvider {
  /// Const constructor for subclasses.
  const ImageProvider();
}

/// An image loaded from [url], as a Flutter `NetworkImage`. Any host:
/// the html renderer shows it in an `<img>`, the Flutter renderer on the
/// web fetches its bytes and falls back to an `<img>` when it cannot (a
/// host of another origin without a CORS header).
class NetworkImage extends ImageProvider {
  /// Creates a network image.
  const NetworkImage(this.url);

  /// The url of the image.
  final String url;

  @override
  bool operator ==(Object other) => other is NetworkImage && other.url == url;

  @override
  int get hashCode => url.hashCode;

  @override
  String toString() => 'NetworkImage($url)';
}

/// An image from bytes in memory, as a Flutter `MemoryImage`: a file kept
/// on the device (a photo cached offline), drawn without the network. The
/// html renderer shows it as a `data:` url of [mimeType] (sniffed from the
/// bytes when null: JPEG, PNG, GIF, WebP).
///
/// Two memory images are equal when their bytes are the same object (as
/// Flutter's), so keep the list once read.
class MemoryImage extends ImageProvider {
  /// Creates an image from [bytes].
  const MemoryImage(this.bytes, {this.mimeType});

  /// The encoded image.
  final Uint8List bytes;

  /// Its type (`image/webp`...), sniffed from [bytes] when null.
  final String? mimeType;

  @override
  bool operator ==(Object other) =>
      other is MemoryImage && identical(other.bytes, bytes);

  @override
  int get hashCode => identityHashCode(bytes);

  @override
  String toString() => 'MemoryImage(${bytes.length} bytes)';
}

/// An image bundled with the app, as a Flutter `AssetImage`: [assetName] in
/// the assets of [package], a file of its `lib/` folder (`lib/` implied:
/// `AssetImage('assets/logo.webp', package: 'funi_sylvora')` is
/// `lib/assets/logo.webp` of funi_sylvora), or of the app without one.
///
/// A funi app is a package, its assets are package assets: the Flutter app
/// declares them in its pubspec (`flutter: assets: -
/// packages/funi_sylvora/assets/`), the jaspr app serves them at the same
/// path (`packages/funi_sylvora/assets/logo.webp`, written by `jaspr build`)
/// and keeps them in its site (`pruneFuniJasprBuild` of
/// `package:funi_ui_jaspr/build.dart`).
class AssetImage extends ImageProvider {
  /// Creates an asset image.
  const AssetImage(this.assetName, {this.package});

  /// The path of the asset, in the `lib/` folder of [package].
  final String assetName;

  /// The package of the asset, the app when null.
  final String? package;

  /// The key of the asset: `packages/<package>/<assetName>`, or [assetName]
  /// (Flutter's asset key, the url of the jaspr build).
  String get keyName =>
      package == null ? assetName : 'packages/$package/$assetName';

  @override
  bool operator ==(Object other) =>
      other is AssetImage && other.keyName == keyName;

  @override
  int get hashCode => keyName.hashCode;

  @override
  String toString() => 'AssetImage($keyName)';
}

/// A font file of the app, registered under [family] (funi only: a Flutter
/// app declares its fonts in its pubspec, funi apps in their
/// `MaterialApp.fonts`, the same list for both renderers).
///
/// [asset] is the key of the file, as for `Image.asset`: a file of a
/// package is `packages/<package>/<path in its lib folder>`, declared in the
/// assets of the Flutter app and the `funi: assets:` of the jaspr app.
/// Flutter registers the files of a family at runtime (the text drawn
/// before uses the platform font); jaspr writes an `@font-face` rule for
/// each, the browser downloading a file the first time a text needs it.
@immutable
class FontAsset {
  /// Declares a font file.
  const FontAsset(
    this.family,
    this.asset, {
    this.weight = FontWeight.w400,
    this.style = FontStyle.normal,
    this.web = const [],
  });

  /// The family name the text styles ask for (`Poppins`).
  final String family;

  /// The key of the file (`packages/my_theme/fonts/Poppins-Bold.ttf`).
  final String asset;

  /// The weight of the file (for the css rule; Flutter reads it from the
  /// file).
  final FontWeight weight;

  /// Normal or italic.
  final FontStyle style;

  /// The files of the web for the same font (woff2 subsets, each with its
  /// `unicode-range`): the html renderer declares them in place of
  /// [asset], the browser downloads only the subsets a page uses. Flutter
  /// ignores them: it reads TTF or OTF files only. For a character in the
  /// ranges of several of them, the browser takes the first of the list
  /// (latin before latin-ext: Google's ranges overlap).
  final List<WebFontAsset> web;

  @override
  bool operator ==(Object other) =>
      other is FontAsset &&
      other.family == family &&
      other.asset == asset &&
      other.weight == weight &&
      other.style == style &&
      _sameList(other.web, web);

  @override
  int get hashCode =>
      Object.hash(family, asset, weight, style, Object.hashAll(web));

  @override
  String toString() => 'FontAsset($family, $asset)';
}

/// A font file of the web (woff2 by its extension, woff, ttf, otf), the
/// part of a [FontAsset] holding the characters of [unicodeRange].
@immutable
class WebFontAsset {
  /// Declares a web font file.
  const WebFontAsset(this.asset, {this.unicodeRange});

  /// The key of the file (`packages/my_theme/fonts/web/Poppins-Bold.latin.woff2`).
  final String asset;

  /// The characters of the file, as the css `unicode-range` descriptor
  /// (`U+0000-00FF, U+0131`): the browser downloads it for a text using
  /// one of them. All of the font's when null.
  final String? unicodeRange;

  @override
  bool operator ==(Object other) =>
      other is WebFontAsset &&
      other.asset == asset &&
      other.unicodeRange == unicodeRange;

  @override
  int get hashCode => Object.hash(asset, unicodeRange);

  @override
  String toString() => 'WebFontAsset($asset)';
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
