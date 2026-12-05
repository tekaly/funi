# funi-ui-l10n: more examples

Examples of the [funi-ui-l10n](../SKILL.md) skill, each a complete file.

## A language chosen in the app

```dart
import 'package:funi_ui/funi_ui_material.dart';

/// Where the language is kept: implemented by each runner app.
abstract interface class LanguageStore {
  String? get language;
  set language(String? value);
}

class LocalizedApp extends StatefulWidget {
  const LocalizedApp({super.key, required this.store});

  final LanguageStore store;

  @override
  State<LocalizedApp> createState() => _LocalizedAppState();
}

class _LocalizedAppState extends State<LocalizedApp> {
  late String? _language = widget.store.language;

  void _setLanguage(String? language) {
    widget.store.language = language;
    setState(() => _language = language);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    // null: the language of the device or the browser.
    locale: switch (_language) {
      final language? => Locale(language),
      null => null,
    },
    supportedLocales: const [Locale('en'), Locale('fr')],
    // With the delegate of the app first, as gen-l10n lists them.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Builder(
      builder: (context) => Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${Localizations.localeOf(context).toLanguageTag()}: '
              '${MaterialLocalizations.of(context).formatFullDate(DateTime(2027, 7, 9))}',
            ),
            for (final language in const [null, 'en', 'fr'])
              TextButton(
                onPressed: () => _setLanguage(language),
                child: Text(language ?? 'auto'),
              ),
          ],
        ),
      ),
    ),
  );
}
```

## The resolution, tested without a renderer

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:test/test.dart';

void main() {
  test('the language of a visitor', () {
    const supported = [Locale('en'), Locale('fr')];
    expect(
      basicLocaleListResolution(const [Locale('fr', 'CA')], supported),
      const Locale('fr'),
    );
    // No supported language: the first of the list.
    expect(
      basicLocaleListResolution(const [Locale('ja')], supported),
      const Locale('en'),
    );
    expect(const Locale('fr', 'CA').toLanguageTag(), 'fr-CA');
  });
}
```
