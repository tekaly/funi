import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui/gen_l10n.dart';
import 'package:path/path.dart';

/// The options of `flutter gen-l10n` (its `l10n.yaml`): French is the
/// template and the first language, English the other one.
const _options = '''
template-arb-file: app_fr.arb
output-class: SylvoraLocalizations
output-localization-file: sylvora_localizations.dart
preferred-supported-locales: [fr]
nullable-getter: false
''';

/// Generates the messages of Sylvora (`lib/l10n/*.arb`) with
/// `flutter gen-l10n`, then gives the generated files funi_ui's import.
///
/// gen-l10n only runs in a project with `flutter: generate: true`, and
/// `flutter pub get` generates the files again (with Flutter's imports) in
/// a project with that flag and an `l10n.yaml`: it runs in a throwaway
/// project instead, reading and writing lib/l10n.
Future<void> main() async {
  final l10n = absolute('lib', 'l10n');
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
$_options''');
  await Shell(
    workingDirectory: project.path,
  ).runExecutableArguments('flutter', ['gen-l10n']);
  for (final file in Directory(l10n).listSync().whereType<File>()) {
    if (file.path.endsWith('.dart')) {
      file.writeAsStringSync(funiGenL10nSource(file.readAsStringSync()));
    }
  }
  await run('dart format lib/l10n');
}
