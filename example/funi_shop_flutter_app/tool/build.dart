/// Builds the Flutter Brumaverger shop for the web (wasm, with its JavaScript
/// fallback) in build/web.
///
/// `dart run tool/build.dart [--web-folder-only]` (`--web-folder-only`:
/// web/ only, for a tool that runs `flutter build web` itself)
library;

import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui_flutter/build.dart';

/// Only creates web/.
const webFolderOnlyOption = '--web-folder-only';

/// The head of its page: web/ is not kept in git, this tool creates
/// it (`ensureFuniFlutterWeb`).
const webHead = FuniFlutterWebHead(
  title: 'Brumaverger',
  description:
      'Brumaverger, an orchard shop that does not exist: a demo of funi, '
      'nothing is sold.',
  themeColor: '#9C3D2E',
  robotsTxt: funiRobotsTxtAllowAll,
);

Future<void> main(List<String> arguments) async {
  final unknown = arguments.where(
    (argument) => argument != webFolderOnlyOption,
  );
  if (unknown.isNotEmpty) {
    stderr.writeln('Unknown arguments: ${unknown.join(' ')}');
    exit(64);
  }
  await ensureFuniFlutterWeb(
    head: webHead,
    create: _createWeb,
    // The icon of the funi pages (two dots), not Flutter's.
    iconsPath: '../funi_web_icons',
  );
  if (arguments.contains(webFolderOnlyOption)) {
    return;
  }
  await Shell().run('flutter build web --release --wasm');
  stdout.writeln('build/web');
}

/// A throwaway Flutter project of this app's name, web only: its web/ is
/// the app's.
Future<void> _createWeb(String project) async {
  await Shell().run(
    'flutter create --no-pub --platforms web --org com.tekaly.funi '
    '--project-name funi_shop_flutter_app ${shellArgument(project)}',
  );
}
