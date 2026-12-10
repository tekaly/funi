import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Offsets for each of the four sides of a box, as a Flutter `EdgeInsets`.
@immutable
class EdgeInsets {
  /// Creates insets from offsets from the left, top, right, and bottom.
  const EdgeInsets.fromLTRB(this.left, this.top, this.right, this.bottom);

  /// Creates insets where all the offsets are [value].
  const EdgeInsets.all(double value)
    : left = value,
      top = value,
      right = value,
      bottom = value;

  /// Creates insets with only the given values non-zero.
  const EdgeInsets.only({
    this.left = 0,
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
  });

  /// Creates insets with symmetrical vertical and horizontal offsets.
  const EdgeInsets.symmetric({double vertical = 0, double horizontal = 0})
    : left = horizontal,
      top = vertical,
      right = horizontal,
      bottom = vertical;

  /// No insets.
  static const zero = EdgeInsets.only();

  /// The offset from the left.
  final double left;

  /// The offset from the top.
  final double top;

  /// The offset from the right.
  final double right;

  /// The offset from the bottom.
  final double bottom;

  /// The total offset in the horizontal direction.
  double get horizontal => left + right;

  /// The total offset in the vertical direction.
  double get vertical => top + bottom;

  @override
  bool operator ==(Object other) =>
      other is EdgeInsets &&
      other.left == left &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);

  @override
  String toString() => 'EdgeInsets($left, $top, $right, $bottom)';
}

/// A circular radius, as a Flutter `Radius` (elliptical radii are not
/// supported).
@immutable
class Radius {
  /// A circular radius of [x].
  const Radius.circular(this.x);

  /// A radius of zero.
  static const zero = Radius.circular(0);

  /// The radius.
  final double x;

  @override
  bool operator ==(Object other) => other is Radius && other.x == x;

  @override
  int get hashCode => x.hashCode;

  @override
  String toString() => 'Radius.circular($x)';
}

/// The radii of the four corners of a box, as a Flutter `BorderRadius`.
@immutable
class BorderRadius {
  /// The same [radius] for every corner.
  const BorderRadius.all(Radius radius)
    : topLeft = radius,
      topRight = radius,
      bottomLeft = radius,
      bottomRight = radius;

  /// The same circular [radius] for every corner.
  BorderRadius.circular(double radius) : this.all(Radius.circular(radius));

  /// The given corners rounded, the others square.
  const BorderRadius.only({
    this.topLeft = Radius.zero,
    this.topRight = Radius.zero,
    this.bottomLeft = Radius.zero,
    this.bottomRight = Radius.zero,
  });

  /// Square corners.
  static const zero = BorderRadius.all(Radius.zero);

  /// The top left corner.
  final Radius topLeft;

  /// The top right corner.
  final Radius topRight;

  /// The bottom left corner.
  final Radius bottomLeft;

  /// The bottom right corner.
  final Radius bottomRight;

  @override
  bool operator ==(Object other) =>
      other is BorderRadius &&
      other.topLeft == topLeft &&
      other.topRight == topRight &&
      other.bottomLeft == bottomLeft &&
      other.bottomRight == bottomRight;

  @override
  int get hashCode => Object.hash(topLeft, topRight, bottomLeft, bottomRight);

  @override
  String toString() =>
      'BorderRadius(${topLeft.x}, ${topRight.x}, ${bottomRight.x}, '
      '${bottomLeft.x})';
}

/// A 2D offset, as a Flutter `Offset`.
@immutable
class Offset {
  /// Creates an offset.
  const Offset(this.dx, this.dy);

  /// No offset.
  static const zero = Offset(0, 0);

  /// The horizontal offset.
  final double dx;

  /// The vertical offset.
  final double dy;

  /// The length of the offset.
  double get distance => math.sqrt(dx * dx + dy * dy);

  /// The sum of two offsets.
  Offset operator +(Offset other) => Offset(dx + other.dx, dy + other.dy);

  /// The difference of two offsets.
  Offset operator -(Offset other) => Offset(dx - other.dx, dy - other.dy);

  /// The offset pointing the other way.
  Offset operator -() => Offset(-dx, -dy);

  /// The offset multiplied by [operand].
  Offset operator *(double operand) => Offset(dx * operand, dy * operand);

  /// The offset divided by [operand].
  Offset operator /(double operand) => Offset(dx / operand, dy / operand);

  @override
  bool operator ==(Object other) =>
      other is Offset && other.dx == dx && other.dy == dy;

  @override
  int get hashCode => Object.hash(dx, dy);

  @override
  String toString() => 'Offset($dx, $dy)';
}

/// A point within a rectangle, as a Flutter `Alignment`: (-1, -1) is the
/// top left corner, (1, 1) the bottom right one.
@immutable
class Alignment {
  /// Creates an alignment.
  const Alignment(this.x, this.y);

  /// The horizontal position, -1 (left) to 1 (right).
  final double x;

  /// The vertical position, -1 (top) to 1 (bottom).
  final double y;

  /// The top left corner.
  static const topLeft = Alignment(-1, -1);

  /// The center of the top edge.
  static const topCenter = Alignment(0, -1);

  /// The top right corner.
  static const topRight = Alignment(1, -1);

  /// The center of the left edge.
  static const centerLeft = Alignment(-1, 0);

  /// The center.
  static const center = Alignment(0, 0);

  /// The center of the right edge.
  static const centerRight = Alignment(1, 0);

  /// The bottom left corner.
  static const bottomLeft = Alignment(-1, 1);

  /// The center of the bottom edge.
  static const bottomCenter = Alignment(0, 1);

  /// The bottom right corner.
  static const bottomRight = Alignment(1, 1);

  @override
  bool operator ==(Object other) =>
      other is Alignment && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Alignment($x, $y)';
}

/// Size limits of a box, as a Flutter `BoxConstraints`.
@immutable
class BoxConstraints {
  /// Creates box constraints.
  const BoxConstraints({
    this.minWidth = 0,
    this.maxWidth = double.infinity,
    this.minHeight = 0,
    this.maxHeight = double.infinity,
  });

  /// The minimum width.
  final double minWidth;

  /// The maximum width ([double.infinity]: none).
  final double maxWidth;

  /// The minimum height.
  final double minHeight;

  /// The maximum height ([double.infinity]: none).
  final double maxHeight;

  /// Whether [maxWidth] is finite, as Flutter's.
  bool get hasBoundedWidth => maxWidth < double.infinity;

  /// Whether [maxHeight] is finite, as Flutter's. Always false in a
  /// `LayoutBuilder` of the html renderer (the width only).
  bool get hasBoundedHeight => maxHeight < double.infinity;

  @override
  bool operator ==(Object other) =>
      other is BoxConstraints &&
      other.minWidth == minWidth &&
      other.maxWidth == maxWidth &&
      other.minHeight == minHeight &&
      other.maxHeight == maxHeight;

  @override
  int get hashCode => Object.hash(minWidth, maxWidth, minHeight, maxHeight);

  @override
  String toString() =>
      'BoxConstraints($minWidth<=w<=$maxWidth, $minHeight<=h<=$maxHeight)';
}

/// A width and a height, as Flutter's `Size`: the size of the screen
/// ([MediaQueryData.size]).
@immutable
class Size {
  /// Creates a size.
  const Size(this.width, this.height);

  /// No size.
  static const zero = Size(0, 0);

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// The smaller of the two sides.
  double get shortestSide => width < height ? width : height;

  /// The larger of the two sides.
  double get longestSide => width < height ? height : width;

  @override
  bool operator ==(Object other) =>
      other is Size && other.width == width && other.height == height;

  @override
  int get hashCode => Object.hash(width, height);

  @override
  String toString() => 'Size($width, $height)';
}
