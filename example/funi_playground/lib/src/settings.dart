import 'package:funi_ui/funi_ui_material.dart';

import 'l10n.dart';
import 'themes.dart';

/// The choices of the settings: the theme preset, the brightness, the
/// language.
class PlaygroundSettings {
  /// Creates the settings.
  const PlaygroundSettings({
    this.preset = 'baseline',
    this.themeMode = ThemeMode.system,
    this.language,
  });

  /// The id of the theme preset ([playgroundPresets]).
  final String preset;

  /// Light, dark, or the platform's.
  final ThemeMode themeMode;

  /// `en`, `fr`, null for the platform's.
  final String? language;

  /// These settings with [preset].
  PlaygroundSettings withPreset(String preset) => PlaygroundSettings(
    preset: preset,
    themeMode: themeMode,
    language: language,
  );

  /// These settings with [themeMode].
  PlaygroundSettings withThemeMode(ThemeMode themeMode) => PlaygroundSettings(
    preset: preset,
    themeMode: themeMode,
    language: language,
  );

  /// These settings with [language].
  PlaygroundSettings withLanguage(String? language) => PlaygroundSettings(
    preset: preset,
    themeMode: themeMode,
    language: language,
  );

  @override
  bool operator ==(Object other) =>
      other is PlaygroundSettings &&
      other.preset == preset &&
      other.themeMode == themeMode &&
      other.language == language;

  @override
  int get hashCode => Object.hash(preset, themeMode, language);

  @override
  String toString() =>
      'PlaygroundSettings($preset, ${themeMode.name}, '
      '${language ?? 'system'})';
}

/// Where the settings are kept between two visits (the local storage of the
/// browser on the web).
abstract interface class PlaygroundSettingsStore {
  /// The value of [key], null if none.
  String? read(String key);

  /// Keeps [value] for [key], null to forget it.
  void write(String key, String? value);
}

/// The settings of the app, notifying its listeners on each change: the
/// app is a `ListenableBuilder` of it.
class PlaygroundSettingsController extends ValueNotifier<PlaygroundSettings> {
  /// Reads the settings from [store] (when given), unless [initial].
  PlaygroundSettingsController({this.store, PlaygroundSettings? initial})
    : super(initial ?? _read(store));

  /// Where the choices are kept, in memory when null.
  final PlaygroundSettingsStore? store;

  static PlaygroundSettings _read(PlaygroundSettingsStore? store) {
    final language = store?.read(_language);
    return PlaygroundSettings(
      preset: playgroundPreset(store?.read(_preset)).id,
      themeMode: switch (store?.read(_themeMode)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      language: playgroundLanguages.containsKey(language) ? language : null,
    );
  }

  static const _preset = 'preset';
  static const _themeMode = 'themeMode';
  static const _language = 'language';

  /// Chooses the theme preset.
  void setPreset(String preset) {
    value = value.withPreset(playgroundPreset(preset).id);
    store?.write(_preset, value.preset);
  }

  /// Chooses light, dark or the platform's.
  void setThemeMode(ThemeMode themeMode) {
    value = value.withThemeMode(themeMode);
    store?.write(
      _themeMode,
      themeMode == ThemeMode.system ? null : themeMode.name,
    );
  }

  /// Chooses the language, null for the platform's.
  void setLanguage(String? language) {
    final supported = playgroundLanguages.containsKey(language)
        ? language
        : null;
    value = value.withLanguage(supported);
    store?.write(_language, supported);
  }
}
