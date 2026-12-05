import 'package:funi_ui/funi_ui_material.dart';

import 'routes.dart';
import 'settings.dart';

/// What the pages of the playground share: the settings, the taps of the
/// floating button, the navigator, the renderer.
class PlaygroundScope extends InheritedWidget {
  /// Gives the values to [child].
  const PlaygroundScope({
    super.key,
    required this.settings,
    required this.fabTaps,
    required this.navigator,
    this.renderer,
    required super.child,
  });

  /// The settings of the app.
  final PlaygroundSettingsController settings;

  /// How many times the floating button of the Scaffold page was tapped.
  final ValueNotifier<int> fabTaps;

  /// Opens the screens.
  final PlaygroundNavigator navigator;

  /// The name of the renderer (Flutter, jaspr), null when unknown.
  final String? renderer;

  /// The scope above [context]; throws without one.
  static PlaygroundScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PlaygroundScope>();
    if (scope == null) {
      throw StateError('No PlaygroundScope above ${context.widget}.');
    }
    return scope;
  }

  @override
  bool updateShouldNotify(PlaygroundScope oldWidget) =>
      settings != oldWidget.settings ||
      fabTaps != oldWidget.fabTaps ||
      navigator != oldWidget.navigator ||
      renderer != oldWidget.renderer;
}
