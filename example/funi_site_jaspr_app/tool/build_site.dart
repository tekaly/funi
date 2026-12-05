/// Builds the html site of funi in build/jaspr: the jaspr client build of
/// the app (the script hydrating the pages, the fonts), then each page
/// rendered on the VM, the sitemap and robots.txt.
///
/// `dart run tool/build_site.dart`: the dev site, not indexed.
/// `--prod`: the site at its own address (`siteConfigProd`), alone.
/// `--url <site url> [--flutter-url <url>] [--index]`: another address.
library;

import 'dart:io';

import 'package:dev_build/shell.dart';
import 'package:funi_site/funi_site.dart';
import 'package:funi_site_jaspr_app/site_build_config.dart';
import 'package:funi_ui_jaspr/build.dart';
import 'package:path/path.dart' as p;

import 'src/site_render.dart';

/// The jaspr build output, the site.
final buildPath = p.join('build', 'jaspr');

Future<void> main(List<String> arguments) async {
  final config = siteConfigOfArguments(arguments);
  await buildSite(config);
  stdout.writeln('$buildPath: ${config.siteUrl}');
}

/// The configuration of [arguments]; exits on an unknown one.
SiteConfig siteConfigOfArguments(List<String> arguments) {
  String? url;
  String? flutterUrl;
  var indexable = false;
  var prod = false;
  for (var i = 0; i < arguments.length; i++) {
    switch (arguments[i]) {
      case '--url' when i + 1 < arguments.length:
        url = arguments[++i];
      case '--flutter-url' when i + 1 < arguments.length:
        flutterUrl = arguments[++i];
      case '--index':
        indexable = true;
      case '--prod':
        prod = true;
      default:
        stderr.writeln('Unknown argument: ${arguments[i]}');
        exit(64);
    }
  }
  if (prod) {
    if (url != null || flutterUrl != null || indexable) {
      stderr.writeln('--prod goes alone');
      exit(64);
    }
    return siteConfigProd;
  }
  if (url == null) {
    if (flutterUrl != null || indexable) {
      stderr.writeln('--flutter-url and --index need --url');
      exit(64);
    }
    return siteConfigDev;
  }
  return SiteConfig(
    siteUrl: Uri.parse(url.endsWith('/') ? url : '$url/'),
    flutterUrl: flutterUrl == null
        ? siteConfigDev.flutterUrl
        : Uri.parse(flutterUrl),
    indexable: indexable,
  );
}

/// The client build with the defines of [config], pruned, then the pages.
Future<void> buildSite(SiteConfig config) async {
  final defines = [
    for (final MapEntry(:key, :value) in siteConfigDefines(config).entries)
      '--dart-define-client=${shellArgument('$key=$value')}',
  ];
  await Shell().run('dart run jaspr_cli:jaspr build ${defines.join(' ')}');
  // build_runner leftovers and the Dart sources out, the fonts kept.
  await pruneFuniJasprBuild(buildPath: buildPath);
  writeSiteFiles(buildPath, await renderSiteFiles(config));
}
