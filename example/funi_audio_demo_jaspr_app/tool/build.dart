/// Builds the jaspr funi_audio demo in build/jaspr: the jaspr client build,
/// then pruned (build_runner leftovers and the Dart sources out, the
/// assets of the pubspec, `funi: assets:`, kept): a static site, served
/// from the root of a host.
///
/// `dart run tool/build.dart`
library;

import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_ui_jaspr/build.dart';
import 'package:path/path.dart' as p;

/// The jaspr build output.
final buildPath = p.join('build', 'jaspr');

Future<void> main(List<String> arguments) async {
  if (arguments.isNotEmpty) {
    stderr.writeln('Unknown arguments: ${arguments.join(' ')}');
    exit(64);
  }
  await Shell().run('dart run jaspr_cli:jaspr build');
  final assets = await pruneFuniJasprBuild(buildPath: buildPath);
  stdout.writeln('assets: ${assets.isEmpty ? 'none' : assets.join(', ')}');
  stdout.writeln(buildPath);
}
