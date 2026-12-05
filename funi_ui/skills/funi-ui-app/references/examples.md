# funi-ui-app: more examples

Examples of the [funi-ui-app](../SKILL.md) skill, each a complete file.

## A setting kept by the platform: a store, a notifier, a builder

```dart
import 'package:funi_ui/funi_ui_material.dart';

/// Implemented by each runner app (the local storage of the browser, a
/// file); in memory when the app gets none.
abstract interface class SettingsStore {
  String? read(String key);
  void write(String key, String? value);
}

class SettingsController extends ValueNotifier<ThemeMode> {
  SettingsController(this.store)
    : super(store?.read('theme') == 'dark' ? ThemeMode.dark : ThemeMode.system);

  final SettingsStore? store;

  void setDark(bool dark) {
    value = dark ? ThemeMode.dark : ThemeMode.system;
    store?.write('theme', dark ? 'dark' : null);
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.store});

  final SettingsStore? store;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _settings = SettingsController(widget.store);

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _settings,
    builder: (context, child) => MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _settings.value,
      home: child,
    ),
    // Built once, given to the builder.
    child: Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => _settings.setDark(true),
          child: const Text('Dark'),
        ),
      ),
    ),
  );
}
```
