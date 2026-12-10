import 'package:meta/meta.dart';

/// An easing: how far a motion is at each moment of its duration, as a
/// Flutter `Curve`.
///
/// The curves of funi are cubics ([Cubic], [Curves]): the one form that
/// Flutter and css both run (`Cubic(a, b, c, d)` there,
/// `cubic-bezier(a, b, c, d)` here), so a motion eases the same on both
/// renderers.
@immutable
sealed class Curve {
  /// Initializes a curve for subclasses.
  const Curve();

  /// The value of the curve at [t], the share of the duration elapsed (0
  /// at the start, 1 at the end): 0 at 0 and 1 at 1, as every Flutter
  /// curve.
  double transform(double t);
}

/// A cubic Bézier easing from (0, 0) to (1, 1) with the control points
/// ([a], [b]) and ([c], [d]), as a Flutter `Cubic` and a css
/// `cubic-bezier(a, b, c, d)`.
final class Cubic extends Curve {
  /// Creates the cubic of the control points ([a], [b]) and ([c], [d]).
  const Cubic(this.a, this.b, this.c, this.d);

  /// The x of the first control point.
  final double a;

  /// The y of the first control point.
  final double b;

  /// The x of the second control point.
  final double c;

  /// The y of the second control point.
  final double d;

  /// How close the x found must be to the one asked (Flutter's bound).
  static const _errorBound = 0.001;

  /// One coordinate of the curve at the parameter [m], for the control
  /// values [p1] and [p2] (its ends are 0 and 1).
  static double _evaluate(double p1, double p2, double m) =>
      3 * p1 * (1 - m) * (1 - m) * m + 3 * p2 * (1 - m) * m * m + m * m * m;

  @override
  double transform(double t) {
    assert(t >= 0 && t <= 1, 'a curve is asked between 0 and 1, got $t');
    if (t <= 0) {
      return 0;
    }
    if (t >= 1) {
      return 1;
    }
    if (a == b && c == d) {
      // Both control points on the diagonal: x and y are the same
      // polynomial, the curve is the line itself.
      return t;
    }
    // The parameter whose x is t, by bisection: x grows with it.
    var start = 0.0;
    var end = 1.0;
    while (true) {
      final midpoint = (start + end) / 2;
      final estimate = _evaluate(a, c, midpoint);
      if ((t - estimate).abs() < _errorBound) {
        return _evaluate(b, d, midpoint);
      }
      if (estimate < t) {
        start = midpoint;
      } else {
        end = midpoint;
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Cubic &&
      other.a == a &&
      other.b == b &&
      other.c == c &&
      other.d == d;

  @override
  int get hashCode => Object.hash(a, b, c, d);

  @override
  String toString() => 'Cubic($a, $b, $c, $d)';
}

/// The usual curves, as Flutter's `Curves`: each one has Flutter's control
/// points, which are those of the css keyword of the same name.
abstract final class Curves {
  /// A constant speed (css `linear`).
  static const Curve linear = Cubic(0, 0, 1, 1);

  /// Fast, then slowing down (css `ease`).
  static const Cubic ease = Cubic(0.25, 0.1, 0.25, 1);

  /// Slow, then fast (css `ease-in`).
  static const Cubic easeIn = Cubic(0.42, 0, 1, 1);

  /// Fast, then slow (css `ease-out`).
  static const Cubic easeOut = Cubic(0, 0, 0.58, 1);

  /// Slow, fast, then slow (css `ease-in-out`).
  static const Cubic easeInOut = Cubic(0.42, 0, 0.58, 1);
}
