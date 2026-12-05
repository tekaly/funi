import 'foundation.dart';
import 'framework.dart';
import 'primitives.dart';

// Widgets composed of other funi widgets: no renderer needs to know them.

/// An empty space taking a share of the free space of a [Row] or a
/// [Column], as a Flutter `Spacer`.
class Spacer extends StatelessWidget {
  /// Creates a flexible space.
  const Spacer({super.key, this.flex = 1});

  /// The share of the free space, relative to the other expanded children.
  final int flex;

  @override
  Widget build(BuildContext context) =>
      Expanded(flex: flex, child: const SizedBox.shrink());
}

/// Builds a widget, as Flutter's `WidgetBuilder`.
typedef WidgetBuilder = Widget Function(BuildContext context);

/// Builds its content with a context of its own, below the widgets above
/// it, as a Flutter `Builder`.
class Builder extends StatelessWidget {
  /// Creates the builder.
  const Builder({super.key, required this.builder});

  /// Builds the content.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => builder(context);
}

/// Builds a widget from a [child] built once (null when none).
typedef TransitionBuilder =
    Widget Function(BuildContext context, Widget? child);

/// Builds again each time [listenable] notifies, as a Flutter
/// `ListenableBuilder` (a controller, a `ValueNotifier`): [child], built
/// once, is passed to [builder].
class ListenableBuilder extends StatefulWidget {
  /// Creates the builder.
  const ListenableBuilder({
    super.key,
    required this.listenable,
    required this.builder,
    this.child,
  });

  /// What is listened to.
  final Listenable listenable;

  /// Builds the widget, each time [listenable] notifies.
  final TransitionBuilder builder;

  /// The part that does not depend on [listenable], given to [builder].
  final Widget? child;

  @override
  State<ListenableBuilder> createState() => _ListenableBuilderState();
}

class _ListenableBuilderState extends State<ListenableBuilder> {
  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_changed);
  }

  @override
  void didUpdateWidget(ListenableBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable.removeListener(_changed);
      widget.listenable.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) => widget.builder(context, widget.child);
}
