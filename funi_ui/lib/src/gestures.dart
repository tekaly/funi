import 'foundation.dart';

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
