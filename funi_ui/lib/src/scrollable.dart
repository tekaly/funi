import 'animation.dart';
import 'foundation.dart';
import 'framework.dart';
import 'pickers.dart' show PlatformBuildContext;

/// The scrolling of the scroll views ([ListView], [SingleChildScrollView]),
/// as Flutter's `Scrollable`: its static [ensureVisible] only (the scroll
/// views are the widgets).
abstract final class Scrollable {
  /// Scrolls the scroll views around [context] until its widget shows, as
  /// Flutter's `Scrollable.ensureVisible`: [alignment] 0 brings its top to
  /// the top of the view, 1 its bottom to the bottom, 0.5 its middle to the
  /// middle; a [duration] of zero jumps there.
  ///
  /// ```dart
  /// TextButton(
  ///   onPressed: () => Scrollable.ensureVisible(
  ///     partKey.currentContext!,
  ///     duration: const Duration(milliseconds: 300),
  ///   ),
  ///   child: const Text('Béchamel'),
  /// )
  /// ```
  ///
  /// Flutter: `Scrollable.ensureVisible`. html: the `scrollIntoView` of the
  /// element (`block` start, center or end from [alignment], every
  /// scrolling box around it and the page), smooth when [duration] is not
  /// zero: the browser's motion and duration, not [curve]; a jump when the
  /// system asks for less motion. From an event (a tap) or after a frame,
  /// never during a build; nothing happens where nothing is laid out (a
  /// page rendered on a server, a widget no longer in the tree).
  static Future<void> ensureVisible(
    BuildContext context, {
    double alignment = 0.0,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    if (context is! PlatformBuildContext) {
      throw FlutterError(
        'Scrollable.ensureVisible needs the context of a widget in a funi '
        'app, got ${context.runtimeType}.',
      );
    }
    return context.ensureVisible(
      alignment: alignment,
      duration: duration,
      curve: curve,
    );
  }
}
