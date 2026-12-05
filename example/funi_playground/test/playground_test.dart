import 'package:funi_playground/funi_playground.dart';
import 'package:funi_ui/funi_ui_material.dart';
import 'package:test/test.dart';

class _MemoryStore implements PlaygroundSettingsStore {
  final values = <String, String>{};

  @override
  String? read(String key) => values[key];

  @override
  void write(String key, String? value) {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

void main() {
  test('routes: each path back to its route', () {
    final routes = [
      for (final tab in PlaygroundTab.values) PlaygroundRoute.tab(tab),
      for (final demo in playgroundDemos) PlaygroundRoute.demo(demo.id),
    ];
    for (final route in routes) {
      expect(PlaygroundRoute.fromPath(route.path), route, reason: route.path);
    }
    expect(const PlaygroundRoute.demo('list-tile').path, '/widgets/list-tile');
    expect(PlaygroundRoute.fromPath(''), PlaygroundRoute.home);
    expect(PlaygroundRoute.fromPath('/widgets'), PlaygroundRoute.home);
    expect(PlaygroundRoute.fromPath('/widgets/nope'), isNull);
    expect(PlaygroundRoute.fromPath('/nope'), isNull);
    // Every demo id is unique.
    expect(
      playgroundDemos.map((demo) => demo.id).toSet(),
      hasLength(playgroundDemos.length),
    );
  });

  test('presets: a light and a dark theme, their tokens', () {
    for (final preset in playgroundPresets) {
      expect(preset.light.brightness, Brightness.light);
      expect(preset.dark.brightness, Brightness.dark);
      expect(preset.light.extension<PlaygroundTokens>()?.radius, preset.radius);
      expect(
        preset.dark.extension<PlaygroundTokens>()?.heroStart,
        preset.dark.colorScheme.primary,
      );
    }
    expect(playgroundPreset('nope').id, 'baseline');
    const tokens = PlaygroundTokens.fallback;
    final other = tokens.copyWith(radius: 20);
    expect(tokens.lerp(other, 0.5).radius, 16);
    expect(tokens.lerp(other, 1), other);
  });

  test('settings: kept in the store, read back', () {
    final store = _MemoryStore();
    final controller = PlaygroundSettingsController(store: store);
    expect(controller.value, const PlaygroundSettings());
    var notified = 0;
    controller.addListener(() => notified++);
    controller
      ..setPreset('ocean')
      ..setThemeMode(ThemeMode.dark)
      ..setLanguage('fr');
    expect(notified, 3);
    expect(store.values, {
      'preset': 'ocean',
      'themeMode': 'dark',
      'language': 'fr',
    });
    expect(
      PlaygroundSettingsController(store: store).value,
      const PlaygroundSettings(
        preset: 'ocean',
        themeMode: ThemeMode.dark,
        language: 'fr',
      ),
    );
    controller
      ..setThemeMode(ThemeMode.system)
      ..setLanguage('de')
      ..setPreset('nope');
    expect(store.values, {'preset': 'baseline'});
    expect(controller.value, const PlaygroundSettings());
  });

  test('messages: English and French plurals', () async {
    final en = await PlaygroundLocalizations.delegate.load(const Locale('en'));
    expect(en.itemCount(0), 'No apple');
    expect(en.itemCount(1), 'One apple');
    expect(en.itemCount(3), '3 apples');
    final fr = await PlaygroundLocalizations.delegate.load(const Locale('fr'));
    expect(fr.itemCount(0), 'Aucune pomme');
    expect(fr.itemCount(3), '3 pommes');
    expect(fr.homeTheme('Forêt', 'Sombre'), 'Thème : Forêt, Sombre');
  });
}
