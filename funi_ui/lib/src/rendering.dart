import 'framework.dart';
import 'geometry.dart';
import 'pickers.dart';

/// What a widget is on the screen once laid out, as a Flutter
/// `RenderObject`: got from [FuniRenderObjectContext.findRenderObject]. The
/// only kind is a [RenderBox].
abstract class RenderObject {
  /// Const constructor for subclasses (the renderers).
  const RenderObject();
}

/// The box of a widget on the screen, as a Flutter `RenderBox`: its [size]
/// and where its points are ([localToGlobal]).
///
/// It is read when asked: keep the context, not the box, and ask again
/// after the next frame. Flutter gives its render object; html the element
/// of the widget, measured (`getBoundingClientRect`), a scale above it
/// taken out so that the values are Flutter's.
abstract class RenderBox extends RenderObject {
  /// Const constructor for subclasses (the renderers).
  const RenderBox();

  /// The size the layout gave the box, in logical pixels: a
  /// [Transform.scale] around it does not change it.
  Size get size;

  /// Where [point] (in the box: `Offset.zero` is its top left corner) is
  /// on the screen, or in the box of [ancestor] when given (a box above
  /// this one, in its own logical pixels whatever scales it). The
  /// transforms between the two are applied, as Flutter's.
  Offset localToGlobal(Offset point, {RenderObject? ancestor});
}

/// The box of the widget of a context, as Flutter's
/// `BuildContext.findRenderObject`.
extension FuniRenderObjectContext on BuildContext {
  /// The box of what the widget of this context built, once it is laid
  /// out: call it after the frame
  /// ([WidgetsBinding.addPostFrameCallback]) or from an event, never
  /// during a build.
  ///
  /// ```dart
  /// WidgetsBinding.instance.addPostFrameCallback((_) {
  ///   final box = context.findRenderObject() as RenderBox?;
  ///   final scene = sceneKey.currentContext?.findRenderObject();
  ///   if (box != null && scene != null) {
  ///     final topLeft = box.localToGlobal(Offset.zero, ancestor: scene);
  ///   }
  /// });
  /// ```
  ///
  /// Null when the widget is not in the tree, shows nothing, or where
  /// nothing is laid out (a page rendered on a server, a test without a
  /// renderer).
  RenderObject? findRenderObject() {
    final context = this;
    return context is PlatformBuildContext ? context.renderObject : null;
  }
}

/// A callback of a frame, as Flutter's `FrameCallback`: [timeStamp] is the
/// time of the frame on the clock of the renderer.
typedef FrameCallback = void Function(Duration timeStamp);

/// The frames of the renderer, as Flutter's `WidgetsBinding`:
/// `WidgetsBinding.instance.addPostFrameCallback` runs code once what was
/// built is laid out.
abstract class WidgetsBinding {
  /// Const constructor for subclasses (the renderers).
  const WidgetsBinding();

  /// The binding of the renderer running the app. Without a renderer (a
  /// test of widgets on the VM) one that never calls back: nothing is laid
  /// out there.
  static WidgetsBinding get instance => funiWidgetsBinding;

  /// Calls [callback] once, at the end of the frame being built, or of
  /// the next one when none is (as Flutter's, it asks for no frame: a
  /// `setState` does).
  void addPostFrameCallback(FrameCallback callback);
}

class _NoFrameBinding extends WidgetsBinding {
  const _NoFrameBinding();

  @override
  void addPostFrameCallback(FrameCallback callback) {}
}

/// The binding [WidgetsBinding.instance] gives, set by the renderer.
WidgetsBinding funiWidgetsBinding = const _NoFrameBinding();
