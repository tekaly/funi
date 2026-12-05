---
name: funi-ui-l10n
description: >-
  Use when translating a funi app or choosing its language with
  package:funi_ui (funi_ui_material.dart, gen_l10n.dart): ARB files and
  flutter gen-l10n in a pure Dart package, funiGenL10nSource, Locale,
  Localizations, LocalizationsDelegate, MaterialApp locale,
  supportedLocales, localizationsDelegates and localeResolutionCallback,
  GlobalMaterialLocalizations.delegates, MaterialLocalizations (the texts
  of the pickers, dates and times), a language setting kept by the app.
  Covers how each renderer finds the language (the device in Flutter,
  navigator.languages and the html lang attribute in html) and what is
  missing (right to left, intl DateFormat data, a live language change of
  the browser).
---

# funi_ui localization

A funi app is localized as a Flutter app: ARB files, the class
`flutter gen-l10n` generates, `MaterialApp(supportedLocales:,
localizationsDelegates:)`, `AppLocalizations.of(context)`. funi_ui has the
few Flutter names the generated code uses (`Localizations`,
`LocalizationsDelegate`, `Locale`, `SynchronousFuture`, the
`Global...Localizations` delegates); the only funi step is a tool that
swaps the Flutter imports of the generated files for funi_ui's.

What gen-l10n generates, in short (a delegate written by hand works the
same way):

```dart
import 'package:funi_ui/funi_ui_material.dart';

abstract class AppLocalizations {
  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const delegate = _AppLocalizationsDelegate();

  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  static const supportedLocales = [Locale('en'), Locale('fr')];

  String get title;
  String items(int count);
}

class _En extends AppLocalizations {
  @override
  String get title => 'My app';
  @override
  String items(int count) => count == 1 ? '1 item' : '$count items';
}

class _Fr extends AppLocalizations {
  @override
  String get title => 'Mon appli';
  @override
  String items(int count) => count < 2 ? '$count article' : '$count articles';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      const ['en', 'fr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(
    locale.languageCode == 'fr' ? _Fr() : _En(),
  );

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.language});

  /// The language chosen in the app, null for the platform's.
  final String? language;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: language == null ? null : Locale(language!),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.title), centerTitle: false),
        body: Center(child: Text(context.l10n.items(3))),
      ),
    ),
  );
}
```

## Guidelines

### Setup

* The packages are not on pub.dev: the shared app package depends on
  `funi_ui` by git (`url: https://github.com/tekaly/funi`, `path: funi_ui`).
  The generated messages also need `intl` in its dependencies, and the tool
  the Flutter SDK on the machine (`flutter gen-l10n`), not in the package.

### Generating the messages

* Keep the ARB files in the shared package (`lib/l10n/app_en.arb`,
  `app_fr.arb`), with the usual syntax: placeholders, plurals, selects.
* Do not give the shared package a `flutter: generate: true` nor an
  `l10n.yaml`: it is a pure Dart package, and with them every
  `flutter pub get` generates the files again with Flutter's imports.
* Generate from a tool of the package (`tool/gen_l10n.dart`, see the
  example): it writes a throwaway Flutter project with the flag and an
  `l10n.yaml` whose `arb-dir` and `output-dir` are the absolute
  `lib/l10n`, runs `flutter gen-l10n` there, then rewrites each generated
  `.dart` with `funiGenL10nSource` of `package:funi_ui/gen_l10n.dart`,
  then formats.
* `funiGenL10nSource(source)` replaces the `package:flutter/...` and
  `package:flutter_localizations/...` imports of a file with one import of
  `package:funi_ui/funi_ui_material.dart`; a file without any (the
  messages of one language) comes back unchanged. Run the tool after each
  ARB change and commit the generated files.
* Useful `l10n.yaml` options: `template-arb-file`, `output-class`,
  `output-localization-file`, `preferred-supported-locales` (the first
  language of the list is the fallback), `nullable-getter: false` (`of`
  returns a non null value).

### In the app

* `MaterialApp(supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates)`, the
  same on `MaterialApp.router`. Without them the app is in `en_US` only.
* Read the messages below the `MaterialApp`, never in the `build` that
  creates it: `AppLocalizations.of(context)`, or an extension `context.l10n`.
  A widget reading them rebuilds when the language changes.
* The locale shown: `Localizations.localeOf(context)`. `Locale('fr')`,
  `Locale('fr', 'CA')`, `locale.toLanguageTag()` (`fr-CA`).
* The `Global...Localizations.delegates` gen-l10n lists are funi's stand-ins
  for flutter_localizations: the Flutter renderer gives Flutter its real
  ones when the app lists them or supports a language other than English.
  No flutter_localizations dependency in the shared package.
* Material's texts and formats: `MaterialLocalizations.of(context)`
  (`formatMediumDate`, `formatFullDate`, `formatShortDate`,
  `formatTimeOfDay`, `okButtonLabel`...), `TimeOfDay.format(context)`.
  Prefer them to intl's `DateFormat`: a pure Dart package would have to
  load the date symbols of each language itself.

### Which language

* `locale: null` follows the platform: Flutter resolves the languages of
  the device against `supportedLocales`; html those of the browser
  (`navigator.languages`), with the same rule (the first preferred language
  that is supported, else the first of the list). Put the fallback language
  first in `supportedLocales`.
* A language chosen by the user is an app setting: a nullable language in
  the state above the `MaterialApp`, given as `locale:`, kept by a store
  the runner apps implement (preferences, the local storage). It is not in
  the url of an app.
* `localeResolutionCallback: (locale, supported) => ...` overrides the
  resolution; return null for the default one.
* html writes the language on `<html lang>`, which the browser uses for
  hyphenation, the fonts of some scripts and screen readers.
* A site with one page per language (rendered on a server) passes the
  language of each page as `locale:`; see the server skill of
  `funi_ui_jaspr`.

### What differs between the renderers

* Material's texts (the pickers, the tooltips of the calendar): Flutter
  has all its languages; html has en, fr, es, de, it, pt, nl and English
  for the others, with dates and times from the browser (`Intl`) in any
  language. They match Flutter's for English and French, and are close
  elsewhere: do not compare formatted dates as strings across renderers.
* Without a browser (a test on the VM, a server render) the html renderer
  takes `locale`, else the first of `supportedLocales`.
* Not there: right to left layout (`Directionality`), a rebuild when the
  browser language changes while the page is open (the next load follows
  it).

## Examples

### The ARB files

```json
{
  "@@locale": "en",
  "title": "My app",
  "items": "{count, plural, =1{1 item} other{{count} items}}",
  "@items": {
    "placeholders": {"count": {"type": "int"}}
  },
  "hello": "Hello {name}",
  "@hello": {
    "placeholders": {"name": {"type": "String"}}
  }
}
```

### The tool: tool/gen_l10n.dart of the shared package

`dev_build` (its `Shell` runs the commands) and `path` are dev
dependencies of the package.

```dart
import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui/gen_l10n.dart';
import 'package:path/path.dart';

/// Generates lib/l10n/app_localizations*.dart from lib/l10n/*.arb.
Future<void> main() async {
  final l10n = absolute('lib', 'l10n');
  // gen-l10n needs a project with `flutter: generate: true`: a throwaway
  // one, reading and writing lib/l10n.
  final project = Directory(join('.dart_tool', 'funi_gen_l10n'))
    ..createSync(recursive: true);
  File(join(project.path, 'pubspec.yaml')).writeAsStringSync('''
name: funi_gen_l10n
environment:
  sdk: ^3.12.0
flutter:
  generate: true
''');
  File(join(project.path, 'l10n.yaml')).writeAsStringSync('''
arb-dir: $l10n
output-dir: $l10n
template-arb-file: app_en.arb
output-class: AppLocalizations
output-localization-file: app_localizations.dart
preferred-supported-locales: [en]
nullable-getter: false
''');
  await Shell(
    workingDirectory: project.path,
  ).runExecutableArguments('flutter', ['gen-l10n']);
  // The Flutter imports of the generated files become funi_ui's.
  for (final file in Directory(l10n).listSync().whereType<File>()) {
    if (file.path.endsWith('.dart')) {
      file.writeAsStringSync(funiGenL10nSource(file.readAsStringSync()));
    }
  }
  await run('dart format lib/l10n');
}
```

Run it from the package: `dart run tool/gen_l10n.dart`.

### More examples

[references/examples.md](references/examples.md):
* a language chosen in the app
* the resolution, tested without a renderer

## Common mistakes

* The generated files import `package:flutter/widgets.dart` again and the
  shared package no longer analyzes: gen-l10n ran without the tool (an
  `l10n.yaml` and `generate: true` in the package, then a `flutter pub
  get`). Remove both and run the tool.
* `AppLocalizations.of(context)` is null (or throws on `!`): the context
  is above the `MaterialApp`, or the delegates are not given to it.
* The app stays in English: `supportedLocales` is missing (its default is
  `en_US` alone).
* An `import 'package:flutter_localizations/...'` added by hand in the
  shared package for the pickers: not needed, funi_ui has the
  `Global...Localizations` names and the renderers localize Material.
* A test compares a date text of the html renderer with Flutter's in a
  language other than English or French: the browser's format may differ
  by a comma or a dot.
* Text is not mirrored for Arabic or Hebrew: no right to left support yet.

## More

* [funi-ui-app](../funi-ui-app/SKILL.md): the app and its stores;
  [funi-ui-forms](../funi-ui-forms/SKILL.md): the pickers;
  [funi-ui-web-pages](../funi-ui-web-pages/SKILL.md): the alternate
  language links of a page.
* `doc/design.md` (localization) of https://github.com/tekaly/funi.
