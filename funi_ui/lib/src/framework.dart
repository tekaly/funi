import 'package:meta/meta.dart';

import 'foundation.dart';

/// Describes a part of the user interface, as a Flutter `Widget`.
///
/// A funi widget is a plain immutable configuration: funi has no element
/// tree of its own. A renderer (funi_ui_flutter, funi_ui_jaspr) turns each
/// widget into a native one and lets the native framework (Flutter, jaspr)
/// keep the elements, the states and the rebuilds.
///
/// Extend [StatelessWidget], [StatefulWidget] or [InheritedWidget]; the other
/// widgets are the primitives of funi (`PrimitiveWidget`), that each renderer
/// maps to its native equivalent.
@immutable
abstract class Widget {
  /// Initializes [key] for subclasses.
  const Widget({this.key});

  /// Controls how one widget replaces another widget in the tree.
  final Key? key;

  /// Whether [newWidget] can update an element built for [oldWidget]: same
  /// runtime type and same key, as in Flutter.
  static bool canUpdate(Widget oldWidget, Widget newWidget) =>
      oldWidget.runtimeType == newWidget.runtimeType &&
      oldWidget.key == newWidget.key;

  @override
  String toString() => key == null ? '$runtimeType' : '$runtimeType-$key';
}

/// The location of a widget in the tree, given to its `build` method.
///
/// Implemented by each renderer on top of its native context (a Flutter
/// `BuildContext`, a jaspr `BuildContext`).
abstract class BuildContext {
  /// The widget being built at this location.
  Widget get widget;

  /// Whether the widget is still in the tree.
  bool get mounted;

  /// The nearest [InheritedWidget] of exact type [T] above this location, or
  /// null. Registers this location to be rebuilt when that widget changes.
  T? dependOnInheritedWidgetOfExactType<T extends InheritedWidget>();
}

/// The states of the [GlobalKey]s in the tree.
final _globalKeyStates = Expando<State<StatefulWidget>>('GlobalKey');

/// A key unique in the whole app that gives the [State] of its widget, as
/// a Flutter `GlobalKey`: `formKey.currentState!.validate()`.
///
/// Only a [StatefulWidget] registers itself (its [currentState],
/// [currentContext] and [currentWidget]); keys are compared by identity.
class GlobalKey<T extends State<StatefulWidget>> extends Key {
  /// Creates a key, [debugLabel] for its [toString] only.
  GlobalKey({this.debugLabel});

  /// A label for debugging.
  final String? debugLabel;

  /// The state of the widget of this key in the tree, if it is a [T].
  T? get currentState {
    final state = _globalKeyStates[this];
    return state is T ? state : null;
  }

  /// The context of the widget of this key in the tree.
  BuildContext? get currentContext => _globalKeyStates[this]?.context;

  /// The widget of this key in the tree.
  Widget? get currentWidget => _globalKeyStates[this]?._widget;

  @override
  String toString() =>
      '[GlobalKey#${identityHashCode(this)}${debugLabel == null ? '' : ' $debugLabel'}]';
}

/// Builds the widget of [index], as a Flutter `IndexedWidgetBuilder`.
typedef IndexedWidgetBuilder = Widget Function(BuildContext context, int index);

/// Builds the widget of [index], or null past the end, as a Flutter
/// `NullableIndexedWidgetBuilder`.
typedef NullableIndexedWidgetBuilder =
    Widget? Function(BuildContext context, int index);

/// A widget that builds its user interface from its configuration only.
abstract class StatelessWidget extends Widget {
  /// Initializes [key] for subclasses.
  const StatelessWidget({super.key});

  /// Describes the part of the user interface represented by this widget.
  @protected
  Widget build(BuildContext context);
}

/// A widget that has mutable state, kept in a [State] by the renderer.
abstract class StatefulWidget extends Widget {
  /// Initializes [key] for subclasses.
  const StatefulWidget({super.key});

  /// Creates the mutable state for this widget at a location in the tree.
  @protected
  State createState();
}

/// The logic and internal state of a [StatefulWidget], as a Flutter `State`.
///
/// The renderer keeps it in a native state object (Flutter `State`, jaspr
/// `State`): it lives as long as the native element, so it survives a
/// rebuild of its parent and a hot reload.
abstract class State<T extends StatefulWidget> {
  T? _widget;
  FuniStateHost? _host;

  /// The current configuration.
  T get widget => _widget!;

  /// The location in the tree, available from [initState].
  BuildContext get context {
    assert(_host != null, 'State.context used after dispose() of $this');
    return _host!.funiContext;
  }

  /// Whether this state is in the tree.
  bool get mounted => _host != null;

  /// Called once, when this state is inserted in the tree.
  @protected
  @mustCallSuper
  void initState() {}

  /// Called after [initState] and when an inherited widget this state
  /// depends on changes.
  @protected
  @mustCallSuper
  void didChangeDependencies() {}

  /// Called when the parent rebuilds with a new configuration of the same
  /// type and key.
  @protected
  @mustCallSuper
  void didUpdateWidget(covariant T oldWidget) {}

  /// Called after a hot reload (Flutter, jaspr), before the next build:
  /// reset what was computed from the code.
  @protected
  @mustCallSuper
  void reassemble() {}

  /// Called once, when this state is removed from the tree for good.
  @protected
  @mustCallSuper
  void dispose() {}

  /// Runs [fn], then schedules a build of this state.
  @protected
  void setState(VoidCallback fn) {
    assert(_host != null, 'setState() called after dispose() of $this');
    final Object? result = fn() as dynamic;
    assert(
      result is! Future,
      'setState() callback of $this returned a Future: '
      'do the async work first, then call setState() synchronously.',
    );
    _host!.markNeedsBuild();
  }

  /// Describes the part of the user interface represented by this state.
  @protected
  Widget build(BuildContext context);

  @override
  String toString() => '$runtimeType#${identityHashCode(this)}';
}

/// A widget that exposes data to the widgets below it, found with
/// [BuildContext.dependOnInheritedWidgetOfExactType].
abstract class InheritedWidget extends Widget {
  /// Initializes [key] and [child] for subclasses.
  const InheritedWidget({super.key, required this.child});

  /// The widget below this widget in the tree.
  final Widget child;

  /// Whether the widgets that depend on this widget must be rebuilt when it
  /// replaces [oldWidget].
  @protected
  bool updateShouldNotify(covariant InheritedWidget oldWidget);
}

/// The native object hosting a [State]: implemented by the renderers only.
abstract interface class FuniStateHost {
  /// The context given to the state.
  BuildContext get funiContext;

  /// Schedules a native rebuild of the host (called by [State.setState]).
  void markNeedsBuild();
}

/// Renderer side of a [StatelessWidget].
extension FuniStatelessWidgetRenderer on StatelessWidget {
  /// Builds the widget.
  Widget funiBuild(BuildContext context) => build(context);
}

/// Renderer side of a [StatefulWidget].
extension FuniStatefulWidgetRenderer on StatefulWidget {
  /// Creates the state.
  State<StatefulWidget> funiCreateState() => createState();
}

/// Renderer side of an [InheritedWidget].
extension FuniInheritedWidgetRenderer on InheritedWidget {
  /// Whether the dependents must rebuild when this widget replaces
  /// [oldWidget] (of the same runtime type).
  bool funiUpdateShouldNotify(InheritedWidget oldWidget) =>
      updateShouldNotify(oldWidget);
}

/// Renderer side of a [State]: the lifecycle, driven by the native host.
extension FuniStateRenderer on State<StatefulWidget> {
  /// Attaches the state to its first [widget] and its [host], then calls
  /// [State.initState] and [State.didChangeDependencies].
  void funiMount(StatefulWidget widget, FuniStateHost host) {
    _widget = widget;
    _host = host;
    if (widget.key case GlobalKey key) {
      _globalKeyStates[key] = this;
    }
    initState();
  }

  /// Calls [State.didChangeDependencies].
  void funiDidChangeDependencies() => didChangeDependencies();

  /// Calls [State.reassemble] (hot reload).
  void funiReassemble() => reassemble();

  /// Gives the state a new [widget] of the same type and key, then calls
  /// [State.didUpdateWidget].
  void funiUpdate(StatefulWidget widget) {
    final oldWidget = _widget!;
    _widget = widget;
    didUpdateWidget(oldWidget);
  }

  /// Builds the state.
  Widget funiBuild() => build(context);

  /// Calls [State.dispose] and detaches the state from its host.
  void funiUnmount() {
    dispose();
    if (_widget?.key case GlobalKey key when _globalKeyStates[key] == this) {
      _globalKeyStates[key] = null;
    }
    _host = null;
  }
}
