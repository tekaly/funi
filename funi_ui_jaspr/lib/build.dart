/// Build tools of a funi jaspr app (dart:io: tools, not the app).
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// The assets of a funi jaspr app: the `funi: assets:` list of its
/// pubspec, written as Flutter's (`packages/<package>/<folder>/`, a folder,
/// or a file), empty without one.
List<String> funiJasprAssets({String pubspecPath = 'pubspec.yaml'}) {
  final pubspec = loadYaml(File(pubspecPath).readAsStringSync());
  if (pubspec case {'funi': {'assets': final List<Object?> assets}}) {
    return [for (final asset in assets) asset.toString()];
  }
  return const [];
}

/// Leaves in a jaspr client build ([buildPath]) the files of the site:
/// removes build_runner's leftovers (`.dart_tool`, `.build.manifest`) and,
/// in `packages/`, the Dart sources of every package (the lib/ folders
/// `jaspr build` writes there), but the [assets]
/// ([funiJasprAssets] of the app's pubspec by default).
///
/// Returns the asset files kept, relative to [buildPath].
Future<List<String>> pruneFuniJasprBuild({
  String buildPath = 'build/jaspr',
  List<String>? assets,
}) async {
  assets ??= funiJasprAssets();
  for (final name in ['.dart_tool', '.build.manifest']) {
    final path = p.join(buildPath, name);
    switch (FileSystemEntity.typeSync(path)) {
      case FileSystemEntityType.directory:
        await Directory(path).delete(recursive: true);
      case FileSystemEntityType.notFound:
        break;
      default:
        await File(path).delete();
    }
  }
  final kept = <String>[];
  final packages = Directory(p.join(buildPath, 'packages'));
  if (!packages.existsSync()) {
    return kept;
  }
  bool isAsset(String path) => assets!.any(
    (asset) => asset.endsWith('/') ? path.startsWith(asset) : path == asset,
  );
  await for (final entity in packages.list(recursive: true)) {
    if (entity is File) {
      final path = p.posix.joinAll(
        p.split(p.relative(entity.path, from: buildPath)),
      );
      if (isAsset(path)) {
        kept.add(path);
      } else {
        await entity.delete();
      }
    }
  }
  // The folders left empty, deepest first.
  final folders =
      packages.listSync(recursive: true).whereType<Directory>().toList()
        ..sort((a, b) => b.path.length.compareTo(a.path.length));
  for (final folder in [...folders, packages]) {
    if (folder.listSync().isEmpty) {
      await folder.delete();
    }
  }
  return kept..sort();
}
