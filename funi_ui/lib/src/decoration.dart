import 'package:meta/meta.dart';

import 'geometry.dart';
import 'painting.dart';

/// A side of a border, as a Flutter `BorderSide` (solid only).
@immutable
class BorderSide {
  /// Creates a side of a border.
  const BorderSide({this.color = const Color(0xFF000000), this.width = 1});

  /// No side.
  static const none = BorderSide(width: 0);

  /// The color of the side.
  final Color color;

  /// The width of the side, 0 for none.
  final double width;

  @override
  bool operator ==(Object other) =>
      other is BorderSide && other.color == color && other.width == width;

  @override
  int get hashCode => Object.hash(color, width);

  @override
  String toString() => 'BorderSide($color, $width)';
}

/// The border of a box, as a Flutter `Border`, painted inside the box.
@immutable
class Border {
  /// Creates a border from its sides.
  const Border({
    this.top = BorderSide.none,
    this.right = BorderSide.none,
    this.bottom = BorderSide.none,
    this.left = BorderSide.none,
  });

  /// The same side on the four edges.
  const Border.fromBorderSide(BorderSide side)
    : top = side,
      right = side,
      bottom = side,
      left = side;

  /// A uniform border of [color] and [width].
  factory Border.all({
    Color color = const Color(0xFF000000),
    double width = 1,
  }) => Border.fromBorderSide(BorderSide(color: color, width: width));

  /// The top side.
  final BorderSide top;

  /// The right side.
  final BorderSide right;

  /// The bottom side.
  final BorderSide bottom;

  /// The left side.
  final BorderSide left;

  /// Whether the four sides are the same.
  bool get isUniform => top == right && top == bottom && top == left;

  @override
  bool operator ==(Object other) =>
      other is Border &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom &&
      other.left == left;

  @override
  int get hashCode => Object.hash(top, right, bottom, left);
}

/// A shadow cast by a box, as a Flutter `BoxShadow`.
@immutable
class BoxShadow {
  /// Creates a box shadow.
  const BoxShadow({
    this.color = const Color(0xFF000000),
    this.offset = Offset.zero,
    this.blurRadius = 0,
    this.spreadRadius = 0,
  });

  /// The color of the shadow.
  final Color color;

  /// The displacement of the shadow.
  final Offset offset;

  /// The blur radius (Flutter's: a renderer converts it to its own blur).
  final double blurRadius;

  /// How much the shadow grows before the blur.
  final double spreadRadius;

  @override
  bool operator ==(Object other) =>
      other is BoxShadow &&
      other.color == color &&
      other.offset == offset &&
      other.blurRadius == blurRadius &&
      other.spreadRadius == spreadRadius;

  @override
  int get hashCode => Object.hash(color, offset, blurRadius, spreadRadius);
}

/// A gradient, as a Flutter `Gradient`: only [LinearGradient].
@immutable
sealed class Gradient {
  const Gradient({required this.colors, this.stops});

  /// The colors of the gradient.
  final List<Color> colors;

  /// The positions of the [colors], 0 to 1 (evenly spread when null).
  final List<double>? stops;
}

/// A linear gradient, as a Flutter `LinearGradient`.
class LinearGradient extends Gradient {
  /// Creates a linear gradient from [begin] to [end].
  const LinearGradient({
    this.begin = Alignment.centerLeft,
    this.end = Alignment.centerRight,
    required super.colors,
    super.stops,
  });

  /// Where the gradient starts (the first color).
  final Alignment begin;

  /// Where the gradient ends (the last color).
  final Alignment end;
}

/// How to paint a box, as a Flutter `BoxDecoration`.
@immutable
class BoxDecoration {
  /// Creates a box decoration.
  const BoxDecoration({
    this.color,
    this.border,
    this.borderRadius,
    this.boxShadow,
    this.gradient,
  });

  /// The background color.
  final Color? color;

  /// The border, painted inside the box (it insets the child).
  final Border? border;

  /// The rounded corners.
  final BorderRadius? borderRadius;

  /// The shadows below the box.
  final List<BoxShadow>? boxShadow;

  /// The background gradient, painted over [color].
  final Gradient? gradient;
}

/// The shape of a Material surface, as a Flutter `ShapeBorder` (and
/// `OutlinedBorder`): a [RoundedRectangleBorder] or a [StadiumBorder].
@immutable
sealed class ShapeBorder {
  const ShapeBorder();

  /// The border painted along the shape.
  BorderSide get side;

  /// A copy of this shape with [side] replaced.
  ShapeBorder copyWith({BorderSide? side});
}

/// A box whose short sides are half circles (a pill; a circle when square),
/// as a Flutter `StadiumBorder`: the shape of the Material 3 buttons.
class StadiumBorder extends ShapeBorder {
  /// Creates a stadium shape.
  const StadiumBorder({this.side = BorderSide.none});

  @override
  final BorderSide side;

  @override
  StadiumBorder copyWith({BorderSide? side}) =>
      StadiumBorder(side: side ?? this.side);

  @override
  bool operator ==(Object other) =>
      other is StadiumBorder && other.side == side;

  @override
  int get hashCode => side.hashCode;
}

/// A rectangle with rounded corners and an optional border side, as a
/// Flutter `RoundedRectangleBorder`.
class RoundedRectangleBorder extends ShapeBorder {
  /// Creates a rounded rectangle shape.
  const RoundedRectangleBorder({
    this.side = BorderSide.none,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  final BorderSide side;

  /// The corners.
  final BorderRadius borderRadius;

  @override
  RoundedRectangleBorder copyWith({
    BorderSide? side,
    BorderRadius? borderRadius,
  }) => RoundedRectangleBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  bool operator ==(Object other) =>
      other is RoundedRectangleBorder &&
      other.side == side &&
      other.borderRadius == borderRadius;

  @override
  int get hashCode => Object.hash(side, borderRadius);
}

/// How an image is fitted in its box, as a Flutter `BoxFit`.
enum BoxFit {
  /// Stretched to fill the box, the aspect ratio distorted.
  fill,

  /// As large as possible, entirely in the box.
  contain,

  /// As small as possible, covering the whole box (clipped).
  cover,

  /// Its full width, the height may overflow.
  fitWidth,

  /// Its full height, the width may overflow.
  fitHeight,

  /// Its own size, centered.
  none,

  /// [contain], but never larger than its own size.
  scaleDown,
}
