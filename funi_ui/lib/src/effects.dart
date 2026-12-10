part of 'primitives.dart';

// Effects (opacity, transform, pointer, the text style of a subtree) and
// the motion between two builds (the implicit animations).

/// Makes its child partly transparent, as a Flutter `Opacity`: [opacity] 0
/// shows nothing, 1 shows it as it is. An invisible child keeps its place
/// and still takes the pointer, on both renderers: wrap it in an
/// [IgnorePointer] to let the pointer through.
class Opacity extends PrimitiveWidget {
  /// Creates a box of the given [opacity], between 0 and 1.
  const Opacity({super.key, required this.opacity, this.child})
    : assert(opacity >= 0 && opacity <= 1, 'opacity: 0 to 1');

  /// How opaque the child is: 0 invisible, 1 as it is.
  final double opacity;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// Paints its child moved or scaled, as a Flutter `Transform.translate` or
/// `Transform.scale`: the layout does not change (the child keeps the place
/// and the size it has without the transform), what is painted and where
/// the pointer hits it do.
class Transform extends PrimitiveWidget {
  /// Paints [child] moved by [offset], in logical pixels.
  const Transform.translate({
    super.key,
    required Offset this.offset,
    this.child,
  }) : scaleX = null,
       scaleY = null,
       alignment = Alignment.center;

  /// Paints [child] scaled around the point of its box at [alignment]:
  /// by [scale] on both axes, or by [scaleX] and [scaleY] (1 for the one
  /// not given).
  const Transform.scale({
    super.key,
    double? scale,
    double? scaleX,
    double? scaleY,
    this.alignment = Alignment.center,
    this.child,
  }) : assert(
         scale != null || scaleX != null || scaleY != null,
         'scale, or scaleX and scaleY',
       ),
       assert(
         scale == null || (scaleX == null && scaleY == null),
         'scale, or scaleX and scaleY, not both',
       ),
       offset = null,
       scaleX = scale ?? scaleX ?? 1,
       scaleY = scale ?? scaleY ?? 1;

  /// The move of a [Transform.translate], null for a scale.
  final Offset? offset;

  /// The horizontal factor of a [Transform.scale], null for a move.
  final double? scaleX;

  /// The vertical factor of a [Transform.scale], null for a move.
  final double? scaleY;

  /// The point of the box that does not move when it is scaled.
  final Alignment alignment;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// Hides its child from the pointer, as a Flutter `IgnorePointer`: taps and
/// hovers go to what is under it (in a [Stack]).
///
/// In a [Stack], make it the child of the [Positioned] (or the child of
/// the stack) itself: on html a box between the two (a [Padding], an
/// [Opacity]) stays in the way of the pointer where it paints nothing,
/// which a Flutter one is not.
class IgnorePointer extends PrimitiveWidget {
  /// Creates a box the pointer goes through when [ignoring].
  const IgnorePointer({super.key, this.ignoring = true, this.child});

  /// Whether the child is hidden from the pointer.
  final bool ignoring;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// An [Opacity] that fades to its new [opacity] when it changes, as a
/// Flutter `AnimatedOpacity`: over [duration], eased by [curve].
///
/// The first build shows [opacity] at once: a fade needs a build before
/// the change, so a widget that fades in is in the tree first, at 0.
///
/// Flutter runs it with an animation controller, html with a css
/// `transition`. They agree on a change made at rest. A change made while
/// a fade runs starts from the opacity shown on both; back to the value it
/// was leaving, css is done sooner (it takes the time already spent, not
/// the whole [duration]).
class AnimatedOpacity extends PrimitiveWidget {
  /// Creates a box fading to [opacity], between 0 and 1.
  const AnimatedOpacity({
    super.key,
    required this.opacity,
    required this.duration,
    this.curve = Curves.linear,
    this.child,
  }) : assert(opacity >= 0 && opacity <= 1, 'opacity: 0 to 1');

  /// How opaque the child is, once the fade is over.
  final double opacity;

  /// How long a fade takes.
  final Duration duration;

  /// The easing of a fade.
  final Curve curve;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// A [Positioned] that moves to its new place when it changes, as a
/// Flutter `AnimatedPositioned`: over [duration], eased by [curve]. It must
/// be a child of a [Stack], as a [Positioned].
///
/// Only a distance or a size given before and after the change moves: one
/// that was null or becomes null jumps. The first build is in place at
/// once. See [AnimatedOpacity] for how the two renderers run it.
class AnimatedPositioned extends PrimitiveWidget {
  /// Creates a positioned child that moves: at most two of [left], [right]
  /// and [width], at most two of [top], [bottom] and [height].
  const AnimatedPositioned({
    super.key,
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.width,
    this.height,
    required this.duration,
    this.curve = Curves.linear,
    required this.child,
  }) : assert(left == null || right == null || width == null),
       assert(top == null || bottom == null || height == null);

  /// The distance from the left edge of the stack.
  final double? left;

  /// The distance from the top edge of the stack.
  final double? top;

  /// The distance from the right edge of the stack.
  final double? right;

  /// The distance from the bottom edge of the stack.
  final double? bottom;

  /// The width of the child.
  final double? width;

  /// The height of the child.
  final double? height;

  /// How long a move takes.
  final Duration duration;

  /// The easing of a move.
  final Curve curve;

  /// The widget below this widget in the tree.
  final Widget child;
}

/// A [Transform.scale] that grows or shrinks to its new [scale] when it
/// changes, as a Flutter `AnimatedScale`: over [duration], eased by
/// [curve], around the point of its box at [alignment]. The layout does
/// not change.
///
/// The first build shows [scale] at once: what grows in is in the tree
/// first. See [AnimatedOpacity] for how the two renderers run it.
class AnimatedScale extends PrimitiveWidget {
  /// Creates a box scaling to [scale] (1 is its size).
  const AnimatedScale({
    super.key,
    required this.scale,
    this.alignment = Alignment.center,
    required this.duration,
    this.curve = Curves.linear,
    this.child,
  });

  /// The factor, on both axes, once the change is over.
  final double scale;

  /// The point of the box that does not move when it is scaled.
  final Alignment alignment;

  /// How long a change takes.
  final Duration duration;

  /// The easing of a change.
  final Curve curve;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// Paints its child moved by [offset], and slides to its new offset when
/// it changes, as a Flutter `AnimatedSlide`: over [duration], eased by
/// [curve]. The offset is in sizes of the child, not in pixels:
/// `Offset(0, 1)` is one height of the child lower, `Offset(-0.5, 0)` half
/// its width to the left. The layout does not change.
///
/// The first build is in place at once. See [AnimatedOpacity] for how the
/// two renderers run it.
class AnimatedSlide extends PrimitiveWidget {
  /// Creates a box sliding to [offset], in sizes of its child.
  const AnimatedSlide({
    super.key,
    required this.offset,
    required this.duration,
    this.curve = Curves.linear,
    this.child,
  });

  /// The move, once the slide is over: [Offset.dx] in widths of the
  /// child, [Offset.dy] in heights.
  final Offset offset;

  /// How long a slide takes.
  final Duration duration;

  /// The easing of a slide.
  final Curve curve;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// Gives the texts below it a style, as a Flutter `DefaultTextStyle.merge`:
/// the fields [style] sets replace those of the style the texts would have
/// had (the one of a `Material`, of a `DefaultTextStyle` above), the
/// others stay. A [Text] with a style of its own merges it over this one.
///
/// Only the merging form exists: html inherits a text style field by
/// field, which is what a merge is.
class DefaultTextStyle extends PrimitiveWidget {
  /// Merges [style] into the style of the texts of [child].
  const DefaultTextStyle.merge({super.key, this.style, required this.child});

  /// The fields to set; null changes nothing.
  final TextStyle? style;

  /// The widget below this widget in the tree.
  final Widget child;
}
