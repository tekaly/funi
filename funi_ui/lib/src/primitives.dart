import 'dart:math' as math;
import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'animation.dart';
import 'button_style.dart';
import 'decoration.dart';
import 'file.dart';
import 'focus.dart';
import 'foundation.dart';
import 'framework.dart';
import 'geometry.dart';
import 'gestures.dart';
import 'icons.dart';
import 'input_decoration.dart';
import 'keyboard.dart';
import 'localizations.dart';
import 'painting.dart';
import 'router.dart';
import 'text_input.dart';
import 'text_span.dart';
import 'theme.dart';
import 'widget_state.dart';

part 'buttons.dart';
part 'effects.dart';
part 'inputs.dart';
part 'selection.dart';

/// A widget each renderer maps to its native equivalent.
///
/// Sealed: a renderer switches over the primitives with no default case, so
/// adding a primitive is a compile error in every renderer until it maps it.
sealed class PrimitiveWidget extends Widget {
  const PrimitiveWidget({super.key});
}

// ---------------------------------------------------------------------------
// Text and icons.

/// A run of text with a single style, or a rich text ([Text.rich]), as a
/// Flutter `Text`.
class Text extends PrimitiveWidget {
  /// Creates a text widget.
  const Text(
    String this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : textSpan = null;

  /// Creates a rich text: spans of their own styles (bold words, links...),
  /// on top of [style] and the inherited style.
  const Text.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : data = null;

  /// The text to display, null for a rich text.
  final String? data;

  /// The spans to display, null for a plain text.
  final InlineSpan? textSpan;

  /// Overrides the inherited text style (only its non null fields).
  final TextStyle? style;

  /// How the lines are aligned (start by default).
  final TextAlign? textAlign;

  /// The maximum number of lines, unlimited when null.
  final int? maxLines;

  /// How a text cut by [maxLines] ends.
  final TextOverflow? overflow;
}

/// A Material icon, as a Flutter `Icon`.
class Icon extends PrimitiveWidget {
  /// Creates an icon.
  const Icon(this.icon, {super.key, this.size, this.color, this.semanticLabel});

  /// The icon to display.
  final IconData? icon;

  /// The size in logical pixels (24 by default).
  final double? size;

  /// The color (the inherited icon color by default).
  final Color? color;

  /// The label read by screen readers.
  final String? semanticLabel;
}

/// An image, as a Flutter `Image`: loaded from the network
/// ([Image.network]), bundled with the app ([Image.asset]) or from bytes in
/// memory ([Image.memory]).
class Image extends PrimitiveWidget {
  /// An image of [image].
  const Image({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit,
    this.semanticLabel,
  });

  /// An image loaded from the url [src].
  Image.network(
    String src, {
    super.key,
    this.width,
    this.height,
    this.fit,
    this.semanticLabel,
  }) : image = NetworkImage(src);

  /// An image bundled with the app: [name] in the `lib/` folder of
  /// [package] (see [AssetImage]).
  Image.asset(
    String name, {
    super.key,
    String? package,
    this.width,
    this.height,
    this.fit,
    this.semanticLabel,
  }) : image = AssetImage(name, package: package);

  /// An image from [bytes] in memory (see [MemoryImage]).
  Image.memory(
    Uint8List bytes, {
    super.key,
    String? mimeType,
    this.width,
    this.height,
    this.fit,
    this.semanticLabel,
  }) : image = MemoryImage(bytes, mimeType: mimeType);

  /// Where the image comes from.
  final ImageProvider image;

  /// The width, the image's own (scaled to fit) when null.
  final double? width;

  /// The height, the image's own (scaled to fit) when null.
  final double? height;

  /// How the image fits its box ([BoxFit.scaleDown] when null, as Flutter).
  final BoxFit? fit;

  /// The description read by screen readers.
  final String? semanticLabel;
}

/// A shape drawn from the data of an svg path, filled and outlined: what
/// no icon of the set draws (a mouse pointer, a mark of one color, an icon
/// of another set). funi's own, Flutter has no such widget.
///
/// ```dart
/// const VectorShape(
///   'M2 2v16l4-4 3 7 3-1-3-7h5z',
///   viewBox: Size(16, 24),
///   color: Color(0xFF202020),
///   strokeColor: Color(0xFFFFFFFF),
///   strokeWidth: 1.5,
/// )
/// ```
///
/// [pathData] is the `d` of an svg `<path>`, every command of it (the
/// relative ones, the arcs), in the units of [viewBox], which starts at
/// 0, 0. The shape is scaled to its box ([size]) keeping its proportions
/// and centered in it, as svg does by default. Nothing is clipped: an
/// outline may go past the box.
///
/// jaspr: an inline `<svg>` with one `<path>`. Flutter: a `CustomPaint`
/// of the parsed path. Data that is not valid is drawn up to its first
/// error on both.
class VectorShape extends PrimitiveWidget {
  /// Creates the shape of [pathData], drawn in a space of [viewBox].
  const VectorShape(
    this.pathData, {
    super.key,
    required this.viewBox,
    this.width,
    this.height,
    this.color,
    this.strokeColor,
    this.strokeWidth = 1,
    this.semanticLabel,
  }) : assert(strokeWidth >= 0, 'strokeWidth >= 0');

  /// The path, as the `d` of an svg `<path>`: `M2 2L10 10H2Z`.
  final String pathData;

  /// The size of the space [pathData] is written in, from 0, 0: the
  /// `viewBox` of an svg (`Size(24, 24)` for `0 0 24 24`).
  final Size viewBox;

  /// The width of the box. Null: the one that keeps the proportions of
  /// [viewBox] for [height], the width of [viewBox] when both are null.
  final double? width;

  /// The height of the box. Null: the one that keeps the proportions of
  /// [viewBox] for [width], the height of [viewBox] when both are null.
  final double? height;

  /// The color the shape is filled with (the inside of its path, by the
  /// non zero rule); not filled when null.
  final Color? color;

  /// The color of the outline, a line centered on the path; none when
  /// null.
  final Color? strokeColor;

  /// The width of the outline, in the units of [viewBox]: it is scaled
  /// with the shape.
  final double strokeWidth;

  /// The description read by screen readers; hidden from them when null.
  final String? semanticLabel;

  /// The size of the box: [width] and [height], the one that is null
  /// following the proportions of [viewBox].
  Size get size {
    final width = this.width;
    final height = this.height;
    if (width != null && height != null) {
      return Size(width, height);
    }
    if (width != null) {
      return Size(
        width,
        viewBox.width > 0 ? width * viewBox.height / viewBox.width : 0,
      );
    }
    if (height != null) {
      return Size(
        viewBox.height > 0 ? height * viewBox.width / viewBox.height : 0,
        height,
      );
    }
    return viewBox;
  }

  /// How much the shape is scaled from the units of [viewBox] to fit
  /// [size]: the smaller of the two ratios, 0 for an empty [viewBox].
  double get scale {
    if (viewBox.width <= 0 || viewBox.height <= 0) {
      return 0;
    }
    final size = this.size;
    return math.min(size.width / viewBox.width, size.height / viewBox.height);
  }

  /// Where the 0, 0 of [viewBox] is in the box: the shape, once scaled,
  /// is centered in it.
  Offset get origin {
    final size = this.size;
    final scale = this.scale;
    return Offset(
      (size.width - viewBox.width * scale) / 2,
      (size.height - viewBox.height * scale) / 2,
    );
  }
}

// ---------------------------------------------------------------------------
// Layout.

/// Centers its child, as a Flutter `Center`: it takes all the space it can.
class Center extends PrimitiveWidget {
  /// Creates a widget that centers its child.
  const Center({super.key, this.child});

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// How the children of a [Flex] are placed along its main axis.
enum MainAxisAlignment {
  /// At the start.
  start,

  /// At the end.
  end,

  /// In the middle.
  center,

  /// Free space evenly between the children.
  spaceBetween,

  /// Free space evenly between the children, half of it before the first
  /// and after the last.
  spaceAround,

  /// Free space evenly between, before and after the children.
  spaceEvenly,
}

/// How the children of a [Flex] are placed along its cross axis.
enum CrossAxisAlignment {
  /// At the start.
  start,

  /// At the end.
  end,

  /// In the middle.
  center,

  /// Filling the cross axis.
  stretch,
}

/// How much space a [Flex] takes along its main axis.
enum MainAxisSize {
  /// As little as its children need.
  min,

  /// All the space it can.
  max,
}

/// A direction of layout.
enum Axis {
  /// Left to right.
  horizontal,

  /// Top to bottom.
  vertical,
}

/// Lays out its children in a line, as a Flutter `Flex`: a [Row] or a
/// [Column].
sealed class Flex extends PrimitiveWidget {
  const Flex({
    super.key,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
    this.children = const <Widget>[],
  });

  /// The main axis.
  Axis get direction;

  /// How the children are placed along the main axis.
  final MainAxisAlignment mainAxisAlignment;

  /// How the children are placed along the cross axis.
  final CrossAxisAlignment crossAxisAlignment;

  /// How much space the line takes along its main axis.
  final MainAxisSize mainAxisSize;

  /// The widgets below this widget in the tree; an [Expanded] child shares
  /// the free space.
  final List<Widget> children;
}

/// Lays out its children horizontally, as a Flutter `Row`.
class Row extends Flex {
  /// Creates a horizontal array of children.
  const Row({
    super.key,
    super.mainAxisAlignment,
    super.crossAxisAlignment,
    super.mainAxisSize,
    super.children,
  });

  @override
  Axis get direction => Axis.horizontal;
}

/// Lays out its children vertically, as a Flutter `Column`.
class Column extends Flex {
  /// Creates a vertical array of children.
  const Column({
    super.key,
    super.mainAxisAlignment,
    super.crossAxisAlignment,
    super.mainAxisSize,
    super.children,
  });

  @override
  Axis get direction => Axis.vertical;
}

/// How a [Flexible] child uses its share of the free space, as a Flutter
/// `FlexFit`.
enum FlexFit {
  /// It fills its share.
  tight,

  /// It is at most its share (and may shrink to it).
  loose,
}

/// A child of a [Row] or a [Column] that is at most a share of its free
/// space, as a Flutter `Flexible`: a text that wraps or shrinks instead of
/// overflowing. It must be a child of the [Flex] (only stateless and
/// stateful widgets may come between them).
class Flexible extends PrimitiveWidget {
  /// Creates a flexible child.
  const Flexible({
    super.key,
    this.flex = 1,
    this.fit = FlexFit.loose,
    required this.child,
  });

  /// The share of the free space, relative to the other flexible children.
  final int flex;

  /// Whether the child fills its share.
  final FlexFit fit;

  /// The widget below this widget in the tree.
  final Widget child;
}

/// A child of a [Row] or a [Column] that fills a share of its free space,
/// as a Flutter `Expanded` (a tight [Flexible]).
class Expanded extends Flexible {
  /// Creates a child filling a share of the free space.
  const Expanded({super.key, super.flex, required super.child})
    : super(fit: FlexFit.tight);
}

/// A box of a given size, as a Flutter `SizedBox`: a gap without child.
class SizedBox extends PrimitiveWidget {
  /// Creates a box of a fixed size (each null dimension follows the child).
  const SizedBox({super.key, this.width, this.height, this.child});

  /// A box of size zero.
  const SizedBox.shrink({super.key, this.child}) : width = 0, height = 0;

  /// A square box of side [dimension] (null follows the child).
  const SizedBox.square({super.key, this.child, double? dimension})
    : width = dimension,
      height = dimension;

  /// The width.
  final double? width;

  /// The height.
  final double? height;

  /// The widget below this widget in the tree, given the box size.
  final Widget? child;
}

/// Insets its child by [padding], as a Flutter `Padding`.
class Padding extends PrimitiveWidget {
  /// Creates a padding.
  const Padding({super.key, required this.padding, this.child});

  /// The space around the child.
  final EdgeInsets padding;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// A box with a size, constraints, a padding, a margin and a decoration, as
/// a Flutter `Container`.
class Container extends PrimitiveWidget {
  /// Creates a container ([color] and [decoration] are exclusive).
  const Container({
    super.key,
    this.padding,
    this.margin,
    this.color,
    this.decoration,
    this.width,
    this.height,
    this.constraints,
    this.child,
  }) : assert(
         color == null || decoration == null,
         'color is a shorthand of BoxDecoration(color: color)',
       );

  /// The space inside the decoration, around the child.
  final EdgeInsets? padding;

  /// The space outside the decoration.
  final EdgeInsets? margin;

  /// The background color.
  final Color? color;

  /// The background, border, corners and shadows.
  final BoxDecoration? decoration;

  /// The width, margin excluded.
  final double? width;

  /// The height, margin excluded.
  final double? height;

  /// Extra size limits, margin excluded.
  final BoxConstraints? constraints;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// Clips its child to a rounded rectangle, as a Flutter `ClipRRect`.
class ClipRRect extends PrimitiveWidget {
  /// Creates a rounded rectangle clip.
  const ClipRRect({
    super.key,
    this.borderRadius = BorderRadius.zero,
    this.child,
  });

  /// The corners of the clip.
  final BorderRadius borderRadius;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// Sizes its child to its intrinsic height, as a Flutter `IntrinsicHeight`:
/// a [Row] child with [CrossAxisAlignment.stretch] gives its children the
/// height of the tallest.
class IntrinsicHeight extends PrimitiveWidget {
  /// Creates an intrinsic height box.
  const IntrinsicHeight({super.key, this.child});

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// Builds a widget from the constraints of its parent, as a Flutter
/// `LayoutBuilder` [LayoutBuilder.builder].
typedef LayoutWidgetBuilder =
    Widget Function(BuildContext context, BoxConstraints constraints);

/// Builds its child from the room its parent allows, as a Flutter
/// `LayoutBuilder`: [builder] gets the constraints and runs again when they
/// change (a window resized, a panel opened beside it). A component that
/// changes its layout with the room it is given (a card of a narrow column,
/// a side panel by width) rather than with the window
/// (`MediaQuery.sizeOf`).
///
/// Flutter: a `LayoutBuilder`, exact.
///
/// **jaspr (html): an approximation. Read this before using it.** css has
/// no constraints: the page lays the box out, then measures it, and
/// [builder] runs again with the width found.
///
/// - **The width only.** The constraints are `maxWidth`, the width of the
///   box, and nothing else: `minWidth` and `minHeight` are 0, `maxHeight`
///   is always infinite ([BoxConstraints.hasBoundedHeight] false), where
///   Flutter gives the height of a `Scaffold` body, a `SizedBox`... Never
///   choose a layout by the height: the html page always takes the
///   unbounded branch.
/// - **Not for a page rendered on the server** (`renderFuniPage`, a static
///   site, search engines). The server has no page to measure: [builder]
///   gets the width of the window it assumes (`MediaQuery`, 800 by
///   default). The html sent, the one search engines read, is laid out for
///   that width, and the page jumps to another layout when its script
///   starts on a phone. An indexed page lays itself out with css instead:
///   `ResponsiveGrid`, `Wrap`, `Expanded`, max widths.
/// - **One build more.** In the browser [builder] first gets the width of
///   the window, then, before the page is painted, the width measured;
///   then each time the box changes width (a `ResizeObserver`). A builder
///   must be cheap and must not start work (a request, a timer).
/// - **Its box fills the width its parent allows**, as a
///   `SizedBox(width: double.infinity)`; its child is placed in it as the
///   parent places its children (a centered column centers it). The width
///   is Flutter's in a `Column`, a `Center`, an `Align`, an `Expanded`, a
///   `Padding` or a `Container` without a width, a scroll view, a
///   `Scaffold` body. As a child of a `Row` it gets an infinite width, as
///   in Flutter: put it in an `Expanded` there. In a parent as wide as its
///   content (a `Column` in a `Center`, a `Stack`, a `Wrap`, a `Row`
///   through a `Padding`) the width measured is that of the parent, not
///   Flutter's, and can follow what is built: give the parent a width, or
///   stretch it.
///
/// On both renderers, as in Flutter: never in an `IntrinsicHeight`, nor in
/// an item of a `ResponsiveGrid` (Flutter throws: a `LayoutBuilder` has no
/// intrinsic size).
class LayoutBuilder extends PrimitiveWidget {
  /// Creates a widget built from the constraints of its parent.
  const LayoutBuilder({super.key, required this.builder});

  /// Builds the child from the constraints (on html, the width only: see
  /// [LayoutBuilder]).
  final LayoutWidgetBuilder builder;
}

/// How the runs of a [Wrap] and the children of a run are placed along the
/// main axis, as a Flutter `WrapAlignment`.
enum WrapAlignment {
  /// At the start.
  start,

  /// At the end.
  end,

  /// In the middle.
  center,

  /// Free space evenly between the children.
  spaceBetween,

  /// Free space evenly between, half of it at the ends.
  spaceAround,

  /// Free space evenly between and at the ends.
  spaceEvenly,
}

/// How the children of a run of a [Wrap] are placed along the cross axis,
/// as a Flutter `WrapCrossAlignment`.
enum WrapCrossAlignment {
  /// At the start.
  start,

  /// At the end.
  end,

  /// In the middle.
  center,
}

/// Lays out its children in horizontal runs, starting a new run when there
/// is no room left, as a Flutter `Wrap` (horizontal only).
class Wrap extends PrimitiveWidget {
  /// Creates a wrap.
  const Wrap({
    super.key,
    this.alignment = WrapAlignment.start,
    this.spacing = 0,
    this.runSpacing = 0,
    this.crossAxisAlignment = WrapCrossAlignment.start,
    this.children = const <Widget>[],
  });

  /// How the children of a run are placed horizontally.
  final WrapAlignment alignment;

  /// The gap between the children of a run.
  final double spacing;

  /// The gap between the runs.
  final double runSpacing;

  /// How the children of a run are placed vertically.
  final WrapCrossAlignment crossAxisAlignment;

  /// The widgets below this widget in the tree.
  final List<Widget> children;
}

/// Places its child at [alignment] within itself, as a Flutter `Align`: it
/// takes all the space it can ([Center] is an `Align` at the center).
class Align extends PrimitiveWidget {
  /// Creates an alignment box.
  const Align({super.key, this.alignment = Alignment.center, this.child});

  /// Where the child goes.
  final Alignment alignment;

  /// The widget below this widget in the tree, at its own size.
  final Widget? child;
}

/// How a [Stack] sizes its children that are not [Positioned], as a Flutter
/// `StackFit`.
enum StackFit {
  /// At most the size of the stack, their own size within it.
  loose,

  /// The size of the stack.
  expand,
}

/// Whether a widget clips what its children paint outside of it, as a
/// Flutter `Clip`.
enum Clip {
  /// No clip: a child may paint outside.
  none,

  /// Clipped, without anti-aliasing.
  hardEdge,

  /// Clipped, with anti-aliasing.
  antiAlias,
}

/// Puts its children on top of each other, as a Flutter `Stack`: the first
/// child at the bottom; the [Positioned] ones placed from its edges, the
/// others at [alignment]. It is as big as its largest child that is not
/// positioned.
///
/// On the web, a css grid of a single cell holds the children that are not
/// positioned, the positioned ones are `position: absolute`; all of them
/// paint in their order, as Flutter's.
class Stack extends PrimitiveWidget {
  /// Creates a stack.
  const Stack({
    super.key,
    this.alignment = Alignment.topLeft,
    this.fit = StackFit.loose,
    this.clipBehavior = Clip.hardEdge,
    this.children = const <Widget>[],
  });

  /// Where the children that are not positioned go.
  final Alignment alignment;

  /// How the children that are not positioned are sized.
  final StackFit fit;

  /// Whether what the children paint outside of the stack is clipped.
  final Clip clipBehavior;

  /// The widgets below this widget in the tree, bottom first.
  final List<Widget> children;
}

/// Places a child of a [Stack] from the edges of the stack, as a Flutter
/// `Positioned`. It must be a child of the stack (only stateless and
/// stateful widgets may come between them). Without a width nor both a
/// left and a right, the child has its own width (the same for the
/// height).
class Positioned extends PrimitiveWidget {
  /// Creates a positioned child: at most two of [left], [right] and
  /// [width], at most two of [top], [bottom] and [height].
  const Positioned({
    super.key,
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.width,
    this.height,
    required this.child,
  }) : assert(left == null || right == null || width == null),
       assert(top == null || bottom == null || height == null);

  /// A child filling the stack, less the given distances.
  const Positioned.fill({
    super.key,
    double this.left = 0,
    double this.top = 0,
    double this.right = 0,
    double this.bottom = 0,
    required this.child,
  }) : width = null,
       height = null;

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

  /// The widget below this widget in the tree.
  final Widget child;
}

/// Calls its callbacks on the gestures of the pointer on its child, as a
/// Flutter `GestureDetector`: no ink, no cursor, no keyboard (a button is an
/// `InkWell` or a Material button).
///
/// With an [onDoubleTap], a tap is reported once the double tap time is
/// over (300ms, as Flutter's), so a double tap is not two taps first. A long
/// press is a pointer held 500ms without moving away (18px).
///
/// A pan (a drag in any direction: [onPanStart], [onPanUpdate],
/// [onPanEnd], [onPanCancel]) starts once the pointer moved past the slop
/// of Flutter (2px for a mouse, 36px for a finger) and is not a tap; it
/// starts where the pointer went down (Flutter's
/// `DragStartBehavior.down`), its updates add up to the whole move. On
/// html the box keeps the pointer during the drag (pointer capture) and a
/// finger drag on it does not scroll the page (`touch-action: none`).
class GestureDetector extends PrimitiveWidget {
  /// Creates a gesture detector.
  const GestureDetector({
    super.key,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.onPanStart,
    this.onPanUpdate,
    this.onPanEnd,
    this.onPanCancel,
    this.child,
  });

  /// Called on a tap.
  final VoidCallback? onTap;

  /// Called on two taps in a row.
  final VoidCallback? onDoubleTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Called when a drag starts.
  final GestureDragStartCallback? onPanStart;

  /// Called on each move of a drag.
  final GestureDragUpdateCallback? onPanUpdate;

  /// Called when the pointer of a drag is released.
  final GestureDragEndCallback? onPanEnd;

  /// Called when a drag stops without its pointer released.
  final GestureDragCancelCallback? onPanCancel;

  /// Whether a pan callback is set.
  bool get hasPan =>
      onPanStart != null ||
      onPanUpdate != null ||
      onPanEnd != null ||
      onPanCancel != null;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// The look of the mouse pointer over a region, as Flutter's
/// `MouseCursor`: one of [SystemMouseCursors].
@immutable
class MouseCursor {
  const MouseCursor._(this.kind);

  /// The name of the cursor, as Flutter's `SystemMouseCursor.kind`.
  final String kind;

  /// The cursor of the region below (no cursor of its own).
  static const defer = MouseCursor._('defer');

  @override
  bool operator ==(Object other) => other is MouseCursor && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;

  @override
  String toString() => 'SystemMouseCursor($kind)';
}

/// The cursors of the platform, as Flutter's `SystemMouseCursors` (the
/// css cursor on html).
abstract final class SystemMouseCursors {
  /// The default arrow.
  static const basic = MouseCursor._('basic');

  /// A link or a button: a hand.
  static const click = MouseCursor._('click');

  /// Text: a beam.
  static const text = MouseCursor._('text');

  /// Not allowed.
  static const forbidden = MouseCursor._('forbidden');

  /// Moves something: four arrows.
  static const move = MouseCursor._('move');

  /// Something can be grabbed.
  static const grab = MouseCursor._('grab');

  /// Something is grabbed.
  static const grabbing = MouseCursor._('grabbing');

  /// A precise point: a cross.
  static const precise = MouseCursor._('precise');

  /// Resizes from the left or the right edge.
  static const resizeLeftRight = MouseCursor._('resizeLeftRight');

  /// Resizes from the top or the bottom edge.
  static const resizeUpDown = MouseCursor._('resizeUpDown');

  /// Resizes from the top left or the bottom right corner.
  static const resizeUpLeftDownRight = MouseCursor._('resizeUpLeftDownRight');

  /// Resizes from the top right or the bottom left corner.
  static const resizeUpRightDownLeft = MouseCursor._('resizeUpRightDownLeft');
}

/// Gives the mouse pointer a [cursor] over its child, as a Flutter
/// `MouseRegion` (the cursor only).
class MouseRegion extends PrimitiveWidget {
  /// Creates a mouse region.
  const MouseRegion({super.key, this.cursor = MouseCursor.defer, this.child});

  /// The cursor over the region.
  final MouseCursor cursor;

  /// The widget below this widget in the tree.
  final Widget? child;
}

// ---------------------------------------------------------------------------
// Files dropped.

/// Where a drag of files is over a [DropTarget], as desktop_drop's
/// `DropEventDetails`.
class DropEventDetails {
  /// Creates the details of a drag of files.
  const DropEventDetails({
    required this.localPosition,
    required this.globalPosition,
  });

  /// The position in the box of the target.
  final Offset localPosition;

  /// The position in the window.
  final Offset globalPosition;
}

/// Files dropped on a [DropTarget], as desktop_drop's `DropDoneDetails`.
class DropDoneDetails {
  /// Creates the details of a drop.
  const DropDoneDetails({
    required this.files,
    required this.localPosition,
    required this.globalPosition,
  });

  /// The files, in the order of the platform.
  final List<XFile> files;

  /// The position in the box of the target.
  final Offset localPosition;

  /// The position in the window.
  final Offset globalPosition;
}

/// Takes files dropped from the system (a file manager, the desktop), as
/// desktop_drop's `DropTarget`, from `package:funi_ui/desktop_drop.dart`.
///
/// Flutter: desktop_drop's `DropTarget` (Linux, macOS, Windows, the web).
/// html: the drag and drop events of its box; a drop elsewhere in the page
/// is not opened by the browser while a target is shown.
class DropTarget extends PrimitiveWidget {
  /// Creates a drop target.
  const DropTarget({
    super.key,
    this.onDragEntered,
    this.onDragUpdated,
    this.onDragExited,
    this.onDragDone,
    this.enable = true,
    required this.child,
  });

  /// Called when a drag of files enters the box.
  final void Function(DropEventDetails details)? onDragEntered;

  /// Called when a drag of files moves over the box.
  final void Function(DropEventDetails details)? onDragUpdated;

  /// Called when a drag of files leaves the box (dropped or not).
  final void Function(DropEventDetails details)? onDragExited;

  /// Called with the files dropped.
  final void Function(DropDoneDetails details)? onDragDone;

  /// Whether files can be dropped.
  final bool enable;

  /// The widget below this widget in the tree.
  final Widget child;
}

// ---------------------------------------------------------------------------
// Scrolling.

/// A box in which a single widget can be scrolled, vertically by default,
/// as a Flutter `SingleChildScrollView`.
class SingleChildScrollView extends PrimitiveWidget {
  /// Creates a scrolling box.
  const SingleChildScrollView({
    super.key,
    this.scrollDirection = Axis.vertical,
    this.padding,
    this.child,
  });

  /// The direction it scrolls: [Axis.horizontal] for a child wider than the
  /// box (a table), as wide as it needs.
  final Axis scrollDirection;

  /// The space around the child, scrolled with it.
  final EdgeInsets? padding;

  /// The widget below this widget in the tree, as tall as it needs (as wide
  /// when [scrollDirection] is horizontal).
  final Widget? child;
}

/// A vertical scrolling list, as a Flutter `ListView`: of [children] (all
/// built), or of the items of an [itemBuilder] ([ListView.builder],
/// [ListView.separated]), built as they come into view.
class ListView extends PrimitiveWidget {
  /// Creates a scrolling list of [children].
  const ListView({super.key, this.padding, this.children = const <Widget>[]})
    : itemBuilder = null,
      itemCount = null;

  /// Creates a scrolling list whose items are built when they come into
  /// view (Flutter builds what the list shows and 250px more, the web
  /// renderer by batches near the end): [itemCount] items, or until
  /// [itemBuilder] returns null.
  const ListView.builder({
    super.key,
    this.padding,
    required NullableIndexedWidgetBuilder this.itemBuilder,
    this.itemCount,
  }) : children = const <Widget>[];

  /// Creates a scrolling list of [itemCount] items with a separator between
  /// two, both built when they come into view.
  ListView.separated({
    super.key,
    this.padding,
    required IndexedWidgetBuilder itemBuilder,
    required IndexedWidgetBuilder separatorBuilder,
    required int itemCount,
  }) : children = const <Widget>[],
       itemCount = math.max(0, itemCount * 2 - 1),
       itemBuilder = ((context, index) => index.isEven
           ? itemBuilder(context, index ~/ 2)
           : separatorBuilder(context, index ~/ 2));

  /// The space around the children, scrolled with them.
  final EdgeInsets? padding;

  /// The widgets of the list, each as wide as the list (unless built by
  /// [itemBuilder]).
  final List<Widget> children;

  /// Builds the item of an index ([ListView.builder]), null past the end.
  final NullableIndexedWidgetBuilder? itemBuilder;

  /// The number of items of [itemBuilder], unbounded when null.
  final int? itemCount;
}

// ---------------------------------------------------------------------------
// Material.

/// A Material Design app, as a Flutter `MaterialApp`: the root of the app,
/// it applies [theme] to [home], or to the screens of a router
/// ([MaterialApp.router]).
class MaterialApp extends PrimitiveWidget {
  /// Creates a Material app.
  const MaterialApp({
    super.key,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.themeMode = ThemeMode.system,
    this.home,
    this.debugShowCheckedModeBanner = true,
    this.locale,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.localizationsDelegates,
    this.localeResolutionCallback,
    this.fonts = const [],
  }) : routeInformationParser = null,
       routerDelegate = null;

  /// Creates a Material app whose screens follow the url: [routerDelegate]
  /// builds the current one; with a [routeInformationParser], the app
  /// starts at the url it is opened with and shows the url of each screen
  /// (the hash of the page on the web, `#/actualites/42`; the browser back
  /// and forward buttons move in the history).
  const MaterialApp.router({
    super.key,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.themeMode = ThemeMode.system,
    this.routeInformationParser,
    required RouterDelegate<Object> this.routerDelegate,
    this.debugShowCheckedModeBanner = true,
    this.locale,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.localizationsDelegates,
    this.localeResolutionCallback,
    this.fonts = const [],
  }) : home = null;

  /// The title of the app (the window or the browser tab).
  final String title;

  /// The theme of the app ([ThemeData.fallback] by default).
  final ThemeData? theme;

  /// The theme in dark mode ([themeMode]), [theme] when null.
  final ThemeData? darkTheme;

  /// Which theme is used: [darkTheme] when dark, or when [ThemeMode.system]
  /// and the platform is dark (the device's setting, the browser's
  /// `prefers-color-scheme`).
  final ThemeMode themeMode;

  /// The theme used for [platformBrightness], as Flutter's `MaterialApp`
  /// chooses (the renderers call it).
  ThemeData themeFor(Brightness platformBrightness) {
    final darkTheme = this.darkTheme;
    final dark =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            platformBrightness == Brightness.dark);
    if (dark && darkTheme != null) {
      return darkTheme;
    }
    return theme ?? ThemeData.fallback();
  }

  /// The first screen of the app.
  final Widget? home;

  /// The url of each configuration of [routerDelegate] and back.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Holds and builds the current screen ([MaterialApp.router]).
  final RouterDelegate<Object>? routerDelegate;

  /// The locale of the app, the user's (the device, the browser) resolved
  /// against [supportedLocales] when null.
  final Locale? locale;

  /// The locales of the app, the first one the default.
  final Iterable<Locale> supportedLocales;

  /// The delegates of the messages of the app (gen-l10n's
  /// `localizationsDelegates`), read with `Localizations.of` below the app.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Chooses the locale for the user's first preferred one, the basic
  /// resolution when null (or when it returns null).
  final LocaleResolutionCallback? localeResolutionCallback;

  /// Whether Flutter shows its debug banner (ignored by the web renderers).
  final bool debugShowCheckedModeBanner;

  /// The font files of the app, by family (funi only, see [FontAsset]):
  /// the text styles name the families, these files back them on both
  /// renderers.
  final List<FontAsset> fonts;
}

/// The basic Material layout of a screen, as a Flutter `Scaffold`: an app
/// bar on top, the body filling the rest, a bottom navigation bar, a
/// floating action button at the bottom end of the body.
class Scaffold extends PrimitiveWidget {
  /// Creates a scaffold.
  const Scaffold({
    super.key,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  /// The bar on top, usually an [AppBar].
  final Widget? appBar;

  /// The content of the screen, given the space between the bars (it does
  /// not scroll by itself: use a [ListView]).
  final Widget? body;

  /// The button floating above the body, at the bottom end.
  final Widget? floatingActionButton;

  /// The bar at the bottom, as tall as it needs.
  final Widget? bottomNavigationBar;

  /// The background (the theme surface by default).
  final Color? backgroundColor;
}

/// A Material app bar, as a Flutter `AppBar`.
class AppBar extends PrimitiveWidget {
  /// Creates an app bar.
  const AppBar({
    super.key,
    this.leading,
    this.title,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.toolbarHeight,
    this.centerTitle,
  });

  /// The widget before the title, usually an [IconButton] (a back arrow,
  /// a close): in a 56px box, the title 16px after it. None by default:
  /// funi has no navigator, so no back button is implied.
  final Widget? leading;

  /// The main widget of the bar, usually a [Text], on one line.
  final Widget? title;

  /// The widgets after the title, usually icon buttons.
  final List<Widget>? actions;

  /// The background (the theme surface by default).
  final Color? backgroundColor;

  /// The color of the title and the icons (the theme on surface by default).
  final Color? foregroundColor;

  /// The height of the bar (56 by default).
  final double? toolbarHeight;

  /// Whether the title is centered (null: as the platform, so set it for
  /// the same bar everywhere; Flutter centers it on iOS and macOS).
  final bool? centerTitle;
}

/// A Material floating action button, as a Flutter `FloatingActionButton`.
class FloatingActionButton extends PrimitiveWidget {
  /// Creates a floating action button.
  const FloatingActionButton({
    super.key,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.child,
  });

  /// Called when the button is pressed; null disables the button.
  final VoidCallback? onPressed;

  /// The text shown on hover or long press, and read by screen readers.
  final String? tooltip;

  /// The background (the theme primary container by default).
  final Color? backgroundColor;

  /// The color of the child (the theme on primary container by default).
  final Color? foregroundColor;

  /// The content of the button, usually an [Icon].
  final Widget? child;
}

/// A Material surface, as a Flutter `Material`: the ink of an [InkWell]
/// below is painted on it.
class Material extends PrimitiveWidget {
  /// Creates a Material surface.
  const Material({
    super.key,
    this.color,
    this.elevation = 0,
    this.borderRadius,
    this.child,
  });

  /// The color (the theme surface when null).
  final Color? color;

  /// The elevation, the size of the shadow.
  final double elevation;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// A rectangular area that responds to touch with an ink reaction, as a
/// Flutter `InkWell`. Put it in a [Material] (or a [Card]) of the color of
/// the area: Flutter paints the ink on the nearest Material below, a
/// colored [Container] in between hides it.
class InkWell extends PrimitiveWidget {
  /// Creates an ink well.
  const InkWell({
    super.key,
    this.onTap,
    this.borderRadius,
    this.focusNode,
    this.child,
  });

  /// Called on a tap (a click, or Enter and Space on the web); null
  /// disables it.
  final VoidCallback? onTap;

  /// The node of its focus, to give it the focus from code
  /// ([FocusNode.requestFocus]) and to know when it has it.
  final FocusNode? focusNode;

  /// The corners of the ink reaction.
  final BorderRadius? borderRadius;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// A Material card, as a Flutter `Card`: a rounded surface with a shadow.
class Card extends PrimitiveWidget {
  /// Creates a card.
  const Card({
    super.key,
    this.color,
    this.elevation,
    this.shape,
    this.margin,
    this.child,
  });

  /// The color (the theme surface container low by default).
  final Color? color;

  /// The elevation (1 by default).
  final double? elevation;

  /// The shape (12 rounded corners by default).
  final ShapeBorder? shape;

  /// The space around the card (4 by default).
  final EdgeInsets? margin;

  /// The widget below this widget in the tree.
  final Widget? child;
}

/// A thin horizontal line with padding on each side, as a Flutter
/// `Divider`.
class Divider extends PrimitiveWidget {
  /// Creates a divider.
  const Divider({
    super.key,
    this.height,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
  });

  /// The height of the divider, the line in its middle (16 by default).
  final double? height;

  /// The thickness of the line (1 by default).
  final double? thickness;

  /// The space before the line.
  final double? indent;

  /// The space after the line.
  final double? endIndent;

  /// The color of the line (the theme outline variant by default).
  final Color? color;
}

/// A circular progress indicator, as Flutter's (Material 3, its 2023
/// look): a spinning arc while [value] is null, the arc of [value] (0 to 1)
/// otherwise. 36 x 36 by default, the size of its box when it gets one (a
/// `SizedBox.square(dimension: 18)` around it).
class CircularProgressIndicator extends PrimitiveWidget {
  /// Creates a circular progress indicator.
  const CircularProgressIndicator({
    super.key,
    this.value,
    this.backgroundColor,
    this.color,
    this.strokeWidth,
    this.semanticsLabel,
  });

  /// The progress, 0 to 1; null spins (indeterminate).
  final double? value;

  /// The color of the circle under the arc (none by default).
  final Color? backgroundColor;

  /// The color of the arc (the theme primary by default).
  final Color? color;

  /// The width of the arc (4 by default).
  final double? strokeWidth;

  /// What a screen reader says.
  final String? semanticsLabel;
}

/// A row of a list: a title, an optional subtitle, a leading and a trailing
/// widget, as a Flutter `ListTile` (Material 3 sizes: 56 high on one line,
/// 72 on two, 88 on three; 16 before, 24 after).
///
/// Tappable, it paints its ink on the nearest [Material] ancestor, as the
/// [InkWell]: put it in a [Material] (or a [Card]); a colored [Container]
/// in between hides the ink (and Flutter reports it in debug).
class ListTile extends PrimitiveWidget {
  /// Creates a list tile.
  const ListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.isThreeLine,
    this.dense,
    this.shape,
    this.selectedColor,
    this.iconColor,
    this.textColor,
    this.contentPadding,
    this.enabled = true,
    this.onTap,
    this.selected = false,
    this.tileColor,
    this.selectedTileColor,
    this.horizontalTitleGap,
    this.minVerticalPadding,
    this.minLeadingWidth,
    this.minTileHeight,
  });

  /// The widget before the title, usually an [Icon].
  final Widget? leading;

  /// The main content, usually a [Text] (the theme body large style,
  /// on surface).
  final Widget? title;

  /// The content below the title, usually a [Text] (body medium, on
  /// surface variant).
  final Widget? subtitle;

  /// The widget after the title, usually an [Icon].
  final Widget? trailing;

  /// Whether the subtitle takes two lines: an 88 high tile, the leading and
  /// trailing widgets at its top (false by default).
  final bool? isThreeLine;

  /// Whether the tile is smaller (48 high on one line, a 13 title).
  final bool? dense;

  /// The shape of the background and of the ink (a rectangle by default).
  final ShapeBorder? shape;

  /// The color of the texts and the icons of a [selected] tile (the theme
  /// primary by default).
  final Color? selectedColor;

  /// The color of the icons (the theme on surface variant by default).
  final Color? iconColor;

  /// The color of the texts (the colors of the title and subtitle styles by
  /// default).
  final Color? textColor;

  /// The space around the content (16 before, 24 after by default).
  final EdgeInsets? contentPadding;

  /// Whether the tile can be tapped; a disabled tile is grayed out.
  final bool enabled;

  /// Called on a tap; null makes the tile inert (not grayed out).
  final VoidCallback? onTap;

  /// Whether the tile is selected: its texts and icons in [selectedColor].
  final bool selected;

  /// The background (transparent by default).
  final Color? tileColor;

  /// The background of a [selected] tile (transparent by default).
  final Color? selectedTileColor;

  /// The gap between the leading widget, the title and the trailing widget
  /// (16 by default).
  final double? horizontalTitleGap;

  /// The space above and below the texts (8 by default).
  final double? minVerticalPadding;

  /// The minimum width of the leading widget (24 by default).
  final double? minLeadingWidth;

  /// The minimum height, the Material height of its number of lines by
  /// default.
  final double? minTileHeight;
}

// ---------------------------------------------------------------------------
// Links (package:funi_ui/link.dart).

/// Where a [Link] opens its page, as url_launcher's `LinkTarget`.
enum LinkTarget {
  /// The platform's choice: the same tab on the web.
  defaultTarget,

  /// The same tab, the same window.
  self,

  /// A new tab, or the browser.
  blank,
}

/// Opens the page of a [Link].
typedef FollowLink = Future<void> Function();

/// Builds the content of a [Link], given the function that opens its page
/// (null when the platform follows the link by itself).
typedef LinkWidgetBuilder =
    Widget Function(BuildContext context, FollowLink? followLink);

/// A link to a page, as url_launcher's `Link`
/// (`package:url_launcher/link.dart`): its content calls `followLink` on a
/// tap.
///
/// Flutter: url_launcher's `Link` (the browser, or a new tab on the web).
/// jaspr: an `<a href>` around the content (the browser follows it,
/// search engines see it; `followLink` is null, so an `InkWell` inside is
/// not a button of its own).
class Link extends PrimitiveWidget {
  /// Creates a link.
  const Link({
    super.key,
    required this.uri,
    this.target = LinkTarget.defaultTarget,
    required this.builder,
  });

  /// The page, null for no link (`followLink` is null then).
  final Uri? uri;

  /// Where the page opens.
  final LinkTarget target;

  /// Builds the content.
  final LinkWidgetBuilder builder;
}
// ---------------------------------------------------------------------------
// Semantics.

/// What its child means, for screen readers and search engines, as a
/// Flutter `Semantics`: a heading (its level), a label, an image, a text
/// said when it changes.
///
/// Flutter: a `Semantics` (an `<h1>`... in Flutter web's semantics tree).
/// jaspr: a heading element (`<h1>` to `<h6>`, looking as its child: no
/// margin, the font of its child), an `aria-label`, `role="img"`, an
/// `aria-live` region, an `id` ([identifier]).
///
/// A [label] alone is read by Flutter and often not by a browser, which
/// wants a role with it: give [image] (with an [ExcludeSemantics] around
/// what is drawn inside) or a heading.
///
/// Flutter merges what a `Semantics` says into the node around it when it
/// can (two of them side by side in a button, in a box of shortcuts,
/// become one node with both labels): [container] true keeps it apart. An
/// html element is always apart.
class Semantics extends PrimitiveWidget {
  /// Creates the semantics of [child].
  const Semantics({
    super.key,
    this.container = false,
    this.header,
    this.headingLevel,
    this.label,
    this.image,
    this.liveRegion,
    this.identifier,
    this.child,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'headingLevel: 1 to 6',
       );

  /// Whether it is a node of its own for a screen reader, not merged
  /// with what is around it: an image next to a text, a live region. Not
  /// for the name of a button, which is merged with it on purpose.
  final bool container;

  /// A heading (of the level 2 when [headingLevel] is not given).
  final bool? header;

  /// The level of the heading, 1 (the title of the page) to 6.
  final int? headingLevel;

  /// What it is, read instead of its text.
  final String? label;

  /// Whether it is an image: one thing, named by its [label]
  /// (`role="img"` in html, where what is inside is then not read).
  final bool? image;

  /// Whether a screen reader says it again when it changes, without the
  /// focus going there: a status, the caption of what plays
  /// (`aria-live="polite"` and `aria-atomic` in html: said whole, once the
  /// reader is done with what it was saying). It is in the tree before it
  /// changes: a region added with its text is not said. Flutter announces
  /// it on Android and on the web, not on iOS.
  final bool? liveRegion;

  /// A name of the node unique in the page, for the code and the links
  /// rather than the reader: the `id` of the html element (a link to
  /// `#<identifier>` scrolls to it, without a script), the `identifier` of
  /// Flutter's node (what a test or a driver finds it by). Letters,
  /// digits, `-` and `_`.
  final String? identifier;

  /// The widget below this widget in the tree.
  final Widget? child;

  /// The heading level of the semantics, null when not a heading.
  int? get effectiveHeadingLevel => headingLevel ?? (header == true ? 2 : null);
}

/// Hides its child from screen readers, as a Flutter `ExcludeSemantics`:
/// what is drawn for the eye only, or already said by a label above (the
/// parts of a picture made of widgets).
///
/// Flutter: an `ExcludeSemantics`. jaspr: `aria-hidden="true"`. It does
/// not take the focus away: an [ExcludeFocus] does.
class ExcludeSemantics extends PrimitiveWidget {
  /// Creates a box hidden from screen readers when [excluding].
  const ExcludeSemantics({super.key, this.excluding = true, this.child});

  /// Whether the child is hidden from screen readers.
  final bool excluding;

  /// The widget below this widget in the tree.
  final Widget? child;
}

// ---------------------------------------------------------------------------
// Keys.

/// Calls a callback when a key goes down while the focus is in its child,
/// as a Flutter `CallbackShortcuts`: the arrows of a group of controls, the
/// escape of a panel.
///
/// The focus must be below, on a button or a field of [child]: nothing is
/// focused for you. Tab reaches a button; a click gives it the focus in
/// most browsers, never with Flutter (a [FocusNode] gives it from the
/// press, on both). A binding takes its key from what
/// is below: the focused button is not pressed by a space bound here, a
/// text field does not get an arrow bound here. Bind only keys the
/// controls below can do without (the space bar and Enter are how a
/// keyboard presses them). A box of shortcuts in another one comes first.
///
/// The modifiers held are exactly those of the activator. A key held down
/// repeats, unless `includeRepeats` is false.
///
/// Flutter: a `CallbackShortcuts`. jaspr: a `keydown` listener on a box
/// (the event of a focused element bubbles to it; its default is
/// prevented and it goes no further up). A control of funi that listens
/// to the same key itself (the arrows of a group of radios) acts too in
/// html.
class CallbackShortcuts extends PrimitiveWidget {
  /// Creates the shortcuts of [child].
  const CallbackShortcuts({
    super.key,
    required this.bindings,
    required this.child,
  });

  /// What each key (a [SingleActivator]) calls. The first one that matches
  /// is called, in the order of the map.
  final Map<ShortcutActivator, VoidCallback> bindings;

  /// The widget below this widget in the tree.
  final Widget child;
}

/// Takes its child out of the focus of a keyboard, as a Flutter
/// `ExcludeFocus`: Tab passes over what is in it, a control in it cannot
/// be given the focus, and the one that had it loses it. For what is
/// shown and not used: a picture made of widgets, a panel behind another
/// one.
///
/// Flutter: an `ExcludeFocus`, which takes the focus away and nothing
/// else. jaspr: the `inert` attribute on a box, the one tool of html,
/// which cannot be split: there the child is also out of reach of the
/// pointer (no click, no hover, no text selected) and hidden from screen
/// readers. For the same on both, give it an [IgnorePointer] and an
/// [ExcludeSemantics] too; alone, keep it for what is neither clicked nor
/// read.
class ExcludeFocus extends PrimitiveWidget {
  /// Creates a box whose [child] cannot take the focus when [excluding].
  const ExcludeFocus({super.key, this.excluding = true, required this.child});

  /// Whether the child is out of the focus.
  final bool excluding;

  /// The widget below this widget in the tree.
  final Widget child;
}

// ---------------------------------------------------------------------------
// The web only (package:funi_ui/funi_ui_web.dart).

/// The head of the page, for search engines and link previews: its title,
/// its description, its canonical url, the same page in other languages,
/// its Open Graph tags and its structured data. The deepest one wins (its
/// title, its description and each named meta; the links and the scripts
/// add up).
///
/// jaspr: the `<head>` of the document, rendered on the server too.
/// Flutter: a mock, a `Title` (the tab of the browser, the task switcher)
/// when [title] is given, the rest ignored.
class DocumentHead extends PrimitiveWidget {
  /// Creates the head of the page around [child].
  const DocumentHead({
    super.key,
    this.title,
    this.description,
    this.canonical,
    this.alternates = const {},
    this.robots,
    this.meta = const {},
    this.properties = const {},
    this.jsonLd = const [],
    required this.child,
  });

  /// The title of the page (`<title>`).
  final String? title;

  /// What the page is about, as search results show it
  /// (`<meta name="description">`).
  final String? description;

  /// The url of the page (`<link rel="canonical">`).
  final Uri? canonical;

  /// The same page in other languages (`<link rel="alternate" hreflang>`):
  /// a language tag, or `x-default`, to its url.
  final Map<String, Uri> alternates;

  /// Whether search engines index it (`<meta name="robots">`: `noindex`...).
  final String? robots;

  /// Other named metas (`<meta name>`: `twitter:card`...).
  final Map<String, String> meta;

  /// Metas by property (`<meta property>`): Open Graph (`og:title`,
  /// `og:image`...).
  final Map<String, String> properties;

  /// Structured data (schema.org objects encodable in json), each in a
  /// `<script type="application/ld+json">`.
  final List<Map<String, Object?>> jsonLd;

  /// The page.
  final Widget child;
}
// ---------------------------------------------------------------------------
// funi's own layouts (package:funi_ui/responsive.dart): no Flutter
// equivalent, a css layout both renderers give.

/// Items in as many columns as fit, each at least [minItemWidth] wide (a
/// single column when narrower), sharing the width of their row; the items
/// of a row as tall as its tallest.
///
/// The responsive layout of a page rendered on the server: css grid's
/// `repeat(auto-fill, minmax(min(100%, minItemWidth), 1fr))` lays it out
/// before any script, so nothing moves once the page is hydrated (a layout
/// of `MediaQuery.sizeOf` moves: the server does not know the width).
///
/// jaspr: that css grid. Flutter: a `LayoutBuilder`, the same number of
/// columns ([responsiveGridColumns]), each row the `Expanded` items of a
/// stretched `Row` in an `IntrinsicHeight` (so an item cannot hold a
/// `LayoutBuilder`; an item moving to another row loses its state, as a
/// Flutter widget moving to another parent).
class ResponsiveGrid extends PrimitiveWidget {
  /// Creates the grid of [children].
  const ResponsiveGrid({
    super.key,
    required this.minItemWidth,
    this.spacing = 0,
    this.runSpacing = 0,
    this.children = const [],
  }) : assert(minItemWidth > 0, 'minItemWidth > 0');

  /// The narrowest an item gets, but in a single column narrower.
  final double minItemWidth;

  /// The space between the columns.
  final double spacing;

  /// The space between the rows.
  final double runSpacing;

  /// The items, row by row.
  final List<Widget> children;
}

/// The number of columns of a [ResponsiveGrid] [width] wide, as css grid's
/// `auto-fill`: as many as fit, at least one.
int responsiveGridColumns(
  double width, {
  required double minItemWidth,
  double spacing = 0,
}) {
  if (!width.isFinite) {
    return 1 << 20;
  }
  // A css layout unit is 1/64 px: a width just at a column boundary fits it.
  final columns = ((width + spacing) / (minItemWidth + spacing) + 1e-6).floor();
  return math.max(1, columns);
}

/// A child of a [ResponsiveRow]: [child], at least [minWidth] wide (but
/// alone on a narrower run), its share of the width left in its run
/// [flex].
class ResponsiveRowChild {
  /// Creates a child of a [ResponsiveRow].
  const ResponsiveRowChild({
    required this.minWidth,
    this.flex = 1,
    required this.child,
  }) : assert(minWidth > 0, 'minWidth > 0'),
       assert(flex > 0, 'flex > 0');

  /// The narrowest it gets beside another child; a run as wide as it can
  /// hold, narrower when alone on a narrower run.
  final double minWidth;

  /// Its share of the width left in its run, beside the others'.
  final int flex;

  /// The widget it lays out.
  final Widget child;
}

/// Its children side by side while they fit at their
/// [ResponsiveRowChild.minWidth], the width left shared by their
/// [ResponsiveRowChild.flex]; a child that does not fit starts a new run
/// (on a phone, one under the other). Each child at the top of its run, as
/// tall as its content.
///
/// The columns of a page rendered on the server, of different widths (a
/// narrow list of links beside an article): css flex-wrap lays it out before
/// any script, so nothing moves once the page is hydrated.
///
/// jaspr: `display: flex; flex-wrap: wrap`, each child
/// `flex: <flex> 1 <minWidth>px`. Flutter: a `LayoutBuilder`, the same runs and widths
/// ([responsiveRowRuns]), each run a `Row` of `SizedBox`es (a child moving
/// to another run loses its state, as a Flutter widget moving to another
/// parent).
class ResponsiveRow extends PrimitiveWidget {
  /// Creates a row of [children] that wraps.
  const ResponsiveRow({
    super.key,
    this.spacing = 0,
    this.runSpacing = 0,
    this.children = const [],
  });

  /// The space between two children of a run.
  final double spacing;

  /// The space between the runs.
  final double runSpacing;

  /// The children, in order.
  final List<ResponsiveRowChild> children;
}

/// The runs of the children of a [ResponsiveRow] [width] wide, as css
/// flex-wrap: the width of each child, run by run. A run takes the children
/// while their [minWidths] and the [spacing] between them fit, then shares
/// the width left by their [flexes]; a child wider than [width] is alone,
/// [width] wide. An infinite [width]: one run, each child at its minimum.
List<List<double>> responsiveRowRuns(
  double width, {
  required List<double> minWidths,
  required List<int> flexes,
  double spacing = 0,
}) {
  assert(minWidths.length == flexes.length, 'a flex per child');
  final runs = <List<int>>[];
  var used = 0.0;
  for (var index = 0; index < minWidths.length; index++) {
    final needed = minWidths[index];
    // A css layout unit is 1/64 px: a width just at a boundary fits.
    if (runs.isEmpty ||
        (runs.last.isNotEmpty && used + spacing + needed > width + 1e-6)) {
      runs.add([index]);
      used = needed;
    } else {
      runs.last.add(index);
      used += spacing + needed;
    }
  }
  return [
    for (final run in runs)
      () {
        if (!width.isFinite) {
          return [for (final index in run) minWidths[index]];
        }
        var left = width - spacing * (run.length - 1);
        for (final index in run) {
          left -= minWidths[index];
        }
        if (left < 0) {
          // Alone and wider than the run: shrunk to it.
          return [for (final _ in run) width];
        }
        final flexTotal = run.fold(0, (total, index) => total + flexes[index]);
        return [
          for (final index in run)
            minWidths[index] + left * flexes[index] / flexTotal,
        ];
      }(),
  ];
}
