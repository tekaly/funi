import 'package:funi_ui/funi_ui_material.dart';

import '../l10n/playground_localizations.dart';
import 'catalog.dart';
import 'routes.dart';
import 'themes.dart';

export '../l10n/playground_localizations.dart';

/// The messages of the app (`dart run tool/gen_l10n.dart` after an ARB
/// change).
extension PlaygroundL10nContext on BuildContext {
  /// The messages in the language of the app.
  PlaygroundLocalizations get l10n => PlaygroundLocalizations.of(this);
}

/// The languages of the settings, with their own names.
const playgroundLanguages = {'en': 'English', 'fr': 'Français'};

/// The labels of the tabs, the presets, the modes and the groups.
extension PlaygroundL10nLabels on PlaygroundLocalizations {
  /// The label of [tab] in the bottom bar.
  String tabLabel(PlaygroundTab tab) => switch (tab) {
    PlaygroundTab.widgets => tabWidgets,
    PlaygroundTab.colors => tabColors,
    PlaygroundTab.typography => tabTypography,
    PlaygroundTab.settings => tabSettings,
  };

  /// The label of [mode].
  String modeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => modeSystem,
    ThemeMode.light => modeLight,
    ThemeMode.dark => modeDark,
  };

  /// The name of [preset].
  String presetLabel(PlaygroundPreset preset) => switch (preset.id) {
    'forest' => presetForest,
    'ocean' => presetOcean,
    'sunset' => presetSunset,
    'graphite' => presetGraphite,
    _ => presetBaseline,
  };

  /// The title of [group] on the home.
  String groupLabel(PlaygroundGroup group) => switch (group) {
    PlaygroundGroup.basics => groupBasics,
    PlaygroundGroup.layout => groupLayout,
    PlaygroundGroup.scrolling => groupScrolling,
    PlaygroundGroup.material => groupMaterial,
    PlaygroundGroup.input => groupInput,
    PlaygroundGroup.effects => groupEffects,
    PlaygroundGroup.state => groupState,
    PlaygroundGroup.platform => groupPlatform,
  };
}
