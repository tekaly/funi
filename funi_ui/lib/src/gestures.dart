import 'foundation.dart';
import 'geometry.dart';

/// Recognizes a gesture on a span of a rich text, as a Flutter
/// `GestureRecognizer`: only [TapGestureRecognizer].
///
/// As in Flutter, the owner of a recognizer (usually a `State`) creates it
/// once and disposes of it; a renderer maps it to a native recognizer of
/// its own, or to the events of an html element.
sealed class GestureRecognizer {
  GestureRecognizer();

  /// Releases the recognizer: it no longer calls its callbacks.
  void dispose();
}

/// Recognizes a tap, as a Flutter `TapGestureRecognizer` (`onTap` only):
/// a link in a `TextSpan`.
class TapGestureRecognizer extends GestureRecognizer {
  /// Creates a tap recognizer; set [onTap] before use.
  TapGestureRecognizer();

  /// Called on a tap (a click, or Enter on the web); null disables it.
  VoidCallback? onTap;

  @override
  void dispose() {
    onTap = null;
  }
}

/// Where a drag started, as Flutter's `DragStartDetails`
/// (`GestureDetector.onPanStart`).
class DragStartDetails {
  /// Creates the details of the start of a drag.
  const DragStartDetails({
    this.globalPosition = Offset.zero,
    Offset? localPosition,
  }) : localPosition = localPosition ?? globalPosition;

  /// The position of the pointer in the window (Flutter: the global
  /// coordinates; html: the viewport, `clientX`/`clientY`).
  final Offset globalPosition;

  /// The position of the pointer in the box of the detector.
  final Offset localPosition;

  @override
  String toString() => 'DragStartDetails($globalPosition)';
}

/// A move of a drag, as Flutter's `DragUpdateDetails`
/// (`GestureDetector.onPanUpdate`).
class DragUpdateDetails {
  /// Creates the details of a move.
  const DragUpdateDetails({
    this.delta = Offset.zero,
    required this.globalPosition,
    Offset? localPosition,
  }) : localPosition = localPosition ?? globalPosition;

  /// How far the pointer moved since the last update (or the start).
  final Offset delta;

  /// The position of the pointer in the window.
  final Offset globalPosition;

  /// The position of the pointer in the box of the detector.
  final Offset localPosition;

  @override
  String toString() => 'DragUpdateDetails($delta)';
}

/// A speed, as Flutter's `Velocity`.
class Velocity {
  /// Creates a velocity.
  const Velocity({required this.pixelsPerSecond});

  /// Not moving.
  static const zero = Velocity(pixelsPerSecond: Offset.zero);

  /// The pixels per second, in each direction.
  final Offset pixelsPerSecond;

  @override
  String toString() => 'Velocity($pixelsPerSecond)';
}

/// The end of a drag, as Flutter's `DragEndDetails`
/// (`GestureDetector.onPanEnd`).
class DragEndDetails {
  /// Creates the details of the end of a drag.
  const DragEndDetails({
    this.velocity = Velocity.zero,
    this.globalPosition = Offset.zero,
    Offset? localPosition,
  }) : localPosition = localPosition ?? globalPosition;

  /// The speed of the pointer when it was released (html: zero).
  final Velocity velocity;

  /// The position of the pointer in the window.
  final Offset globalPosition;

  /// The position of the pointer in the box of the detector.
  final Offset localPosition;

  @override
  String toString() => 'DragEndDetails($velocity)';
}

/// The callback of the start of a drag.
typedef GestureDragStartCallback = void Function(DragStartDetails details);

/// The callback of a move of a drag.
typedef GestureDragUpdateCallback = void Function(DragUpdateDetails details);

/// The callback of the end of a drag.
typedef GestureDragEndCallback = void Function(DragEndDetails details);

/// The callback of a drag that did not end (the pointer was lost).
typedef GestureDragCancelCallback = void Function();
