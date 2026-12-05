/// Builds the folder of the images of the demo (`media/*.webp`) in
/// build/media, with an index page: a static site, hosted at the
/// [sylvoraMediaUrl] of the apps.
///
/// `dart run tool/build_media.dart`
library;

import 'dart:io';

import 'package:funi_sylvora/funi_sylvora.dart';
import 'package:path/path.dart' as p;

/// The folder built.
final mediaBuildPath = p.join('build', 'media');

Future<void> main(List<String> arguments) async {
  if (arguments.isNotEmpty) {
    stderr.writeln('Unknown arguments: ${arguments.join(' ')}');
    exit(64);
  }
  // Only the images: not their svg sources, not the readme.
  final dir = Directory(mediaBuildPath);
  if (dir.existsSync()) {
    await dir.delete(recursive: true);
  }
  await dir.create(recursive: true);
  final names = <String>[
    for (final file in Directory('media').listSync().whereType<File>())
      if (file.path.endsWith('.webp')) p.basename(file.path),
  ]..sort();
  for (final name in names) {
    await File(p.join('media', name)).copy(p.join(dir.path, name));
  }
  // A static site needs an index: the images, for a human.
  await File(p.join(dir.path, 'index.html')).writeAsString(_index(names));
  stdout.writeln('$mediaBuildPath: to host at $sylvoraMediaUrl');
}

String _index(List<String> names) =>
    '''
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Sylvora : images de la démo</title>
  <style>
    body { font-family: sans-serif; margin: 24px; color: #20222a; }
    figure { margin: 0 0 24px; }
    img { max-width: 100%; border: 1px solid #e7e8ed; }
  </style>
</head>
<body>
  <h1>Sylvora : images de la démo</h1>
  <p>Sylvora est un lieu imaginaire : les images de la démo funi.</p>
${names.map((name) => '  <figure><img src="$name" alt="$name"><figcaption>$name</figcaption></figure>').join('\n')}
</body>
</html>
''';
