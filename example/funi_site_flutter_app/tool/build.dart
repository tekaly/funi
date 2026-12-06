/// Builds the Flutter landing page for the web (wasm, with its JavaScript
/// fallback) in build/web.
///
/// `dart run tool/build.dart [--web-folder-only]` (`--web-folder-only`:
/// web/ only, for a tool that runs `flutter build web` itself). The icons
/// of web_icons/ (`flutter test tool/site_icons_test.dart` draws them)
/// replace those of the Flutter template.
library;

import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui_flutter/build.dart';

/// Only creates web/.
const webFolderOnlyOption = '--web-folder-only';

/// The head of its page: web/ is not kept in git, this tool creates
/// it (`ensureFuniFlutterWeb`).
const webHead = FuniFlutterWebHead(
  title: 'funi · painted by Flutter',
  description:
      'The funi landing page painted by Flutter: the same funi app as the '
      'html page.',
  name: 'funi',
  // The html page (funi_site_jaspr_app) is the indexed one.
  noIndex: true,
  // The paper of the page, behind the icon of the installed app.
  themeColor: '#F3F4F6',
);

/// The icons of the page, copied over those of web/: the favicon and
/// the icons of the manifest (two of them maskable).
const webIconsPath = 'web_icons';

Future<void> main(List<String> arguments) async {
  final unknown = arguments.where(
    (argument) => argument != webFolderOnlyOption,
  );
  if (unknown.isNotEmpty) {
    stderr.writeln('Unknown arguments: ${unknown.join(' ')}');
    exit(64);
  }
  await ensureFuniFlutterWeb(head: webHead, create: _createWeb);
  _copyIcons(Directory(webIconsPath), Directory('web'));
  if (arguments.contains(webFolderOnlyOption)) {
    return;
  }
  await Shell().run('flutter build web --release --wasm');
  stdout.writeln('build/web');
}

/// The files of [from] over [to], its folders included.
void _copyIcons(Directory from, Directory to) {
  for (final file in from.listSync(recursive: true).whereType<File>()) {
    final target = File('${to.path}${file.path.substring(from.path.length)}');
    target.parent.createSync(recursive: true);
    file.copySync(target.path);
  }
}

/// A throwaway Flutter project of this app's name, web only: its web/ is
/// the app's.
Future<void> _createWeb(String project) async {
  await Shell().run(
    'flutter create --no-pub --platforms web --org com.tekaly.funi '
    '--project-name funi_site_flutter_app ${shellArgument(project)}',
  );
}
