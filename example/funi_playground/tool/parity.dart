/// Compares the playground on its two renderers: each widget page opened in
/// headless Chrome, built by Flutter (the reference) and by jaspr, at a
/// desktop and a phone width, in the parity mode of the app (`?parity`).
///
/// The app measures the boxes of its probes (the page, each section, its
/// title, its box, its note) with the same funi code on both renderers,
/// and its texts as each renderer reads them (matched by their
/// characters), and prints them; this tool compares them (a size, or a
/// place in the box around, more than `--tolerance` pixels apart) and
/// writes
/// `build/parity/index.html`: the differences, the two screenshots side by
/// side with the boxes that differ outlined, and their difference.
///
/// `dart run tool/parity.dart [--no-build] [--only text,icon]
/// [--width 1000,390] [--tolerance 1] [--lang fr] [--dark] [--no-fail]
/// [--flutter-url <url>] [--jaspr-url <url>]`
///
/// Builds both apps first (`tool/build.dart` of each), unless `--no-build`,
/// and serves them. `--flutter-url`, `--jaspr-url`: the root of a deployed
/// app of that renderer instead (built with the parity mode, any build of
/// this playground), neither built nor served here.
/// Exits with 1 when a page differs, unless `--no-fail`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:dev_build/shell.dart';
import 'package:funi_playground/funi_playground.dart';
import 'package:funi_playground/parity.dart';
import 'package:path/path.dart' as p;
import 'package:tekartik_common_build/script_package_path.dart';
import 'package:tekartik_common_build/site_screenshots.dart';

import 'src/png_diff.dart';

/// The renderers compared, the reference first.
enum ParityRenderer {
  /// Flutter: the reference.
  flutter('Flutter', 'funi_playground_flutter_app', 'build/web'),

  /// jaspr: html.
  jaspr('jaspr', 'funi_playground_jaspr_app', 'build/jaspr');

  const ParityRenderer(this.label, this.app, this.build);

  /// Its name in the report.
  final String label;

  /// The folder of its runner app, next to funi_playground.
  final String app;

  /// Its web build, in [app].
  final String build;
}

/// The height of the window a page is first opened in.
const _firstHeight = 900;

/// The highest window: a longer page is cut in its screenshot.
const _maxHeight = 12000;

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addFlag(
      'build',
      defaultsTo: true,
      help: 'Build both apps first (tool/build.dart of each).',
    )
    ..addMultiOption('only', help: 'The demo ids to compare (all by default).')
    ..addMultiOption(
      'width',
      defaultsTo: ['1000', '390'],
      help: 'The widths of the window.',
    )
    ..addOption(
      'tolerance',
      defaultsTo: '1',
      help: 'The largest difference allowed, in pixels.',
    )
    ..addOption(
      'flutter-url',
      help: 'The root of a deployed Flutter playground, instead of its build.',
    )
    ..addOption(
      'jaspr-url',
      help: 'The root of a deployed jaspr playground, instead of its build.',
    )
    ..addOption('lang', defaultsTo: 'en', help: 'The language: en, fr.')
    ..addFlag('dark', help: 'The dark theme.')
    ..addOption('out', defaultsTo: p.join('build', 'parity'))
    ..addFlag(
      'fail',
      defaultsTo: true,
      help: 'Exit with 1 when a page differs.',
    )
    ..addFlag('help', abbr: 'h', negatable: false);
  final ArgResults options;
  try {
    options = parser.parse(arguments);
  } on FormatException catch (e) {
    stderr.writeln('${e.message}\n${parser.usage}');
    exit(64);
  }
  if (options.flag('help')) {
    stdout.writeln(parser.usage);
    return;
  }
  final package = scriptPackagePath();
  final only = options.multiOption('only');
  final demos = [
    for (final demo in playgroundDemos)
      if (only.isEmpty || only.contains(demo.id)) demo,
  ];
  final unknown = only.where((id) => playgroundDemo(id) == null);
  if (unknown.isNotEmpty) {
    stderr.writeln('Unknown demos: ${unknown.join(', ')}');
    exit(64);
  }
  final widths = [
    for (final width in options.multiOption('width')) int.parse(width),
  ];
  final tolerance = double.parse(options.option('tolerance')!);
  final query = {
    'parity': '',
    'lang': options.option('lang')!,
    if (options.flag('dark')) 'theme': 'dark',
  };
  final out = Directory(p.join(package, options.option('out')!));
  if (out.existsSync()) {
    out.deleteSync(recursive: true);
  }
  out.createSync(recursive: true);

  // A deployed app: its root, a folder (a trailing /).
  final deployed = <ParityRenderer, Uri>{
    for (final renderer in ParityRenderer.values)
      if (options.option('${renderer.name}-url') case final url?)
        renderer: Uri.parse(url.endsWith('/') ? url : '$url/'),
  };
  final roots = <ParityRenderer, String>{};
  for (final renderer in ParityRenderer.values) {
    if (deployed.containsKey(renderer)) {
      continue;
    }
    final app = p.normalize(p.join(package, '..', renderer.app));
    if (options.flag('build')) {
      stdout.writeln('Building ${renderer.label}...');
      await Shell(workingDirectory: app).run('dart run tool/build.dart');
    }
    final root = roots[renderer] = p.join(app, renderer.build);
    if (!File(p.join(root, 'index.html')).existsSync()) {
      stderr.writeln('No build in $root: run without --no-build');
      exit(1);
    }
  }

  final servers = <ParityRenderer, StaticSiteServer>{};
  final tabs = <ParityRenderer, _ParityTab>{};
  // The root of each app: deployed, or served here.
  final bases = {...deployed};
  try {
    for (final renderer in ParityRenderer.values) {
      if (!bases.containsKey(renderer)) {
        final server = servers[renderer] = await StaticSiteServer.start(
          roots[renderer]!,
          spa: true,
        );
        bases[renderer] = server.uri;
      }
      stdout.writeln('${renderer.label}: ${bases[renderer]}');
      // One Chrome each: a tab in the background does not draw.
      tabs[renderer] = await _ParityTab.start(renderer);
    }
    final results = <_PageResult>[];
    for (final demo in demos) {
      for (final width in widths) {
        final name = '${demo.id}_$width';
        final pages = <ParityRenderer, _Capture>{};
        // Both opened at once, then both made tall enough for the longer.
        final first = await Future.wait([
          for (final renderer in ParityRenderer.values)
            tabs[renderer]!.load(
              bases[renderer]!
                  .resolve('widgets/${demo.id}')
                  .replace(queryParameters: query),
              width,
            ),
        ]);
        var height = _firstHeight;
        for (final report in first) {
          height = height < _neededHeight(report)
              ? _neededHeight(report)
              : height;
        }
        if (height > _maxHeight) {
          height = _maxHeight;
        }
        final captures = await Future.wait([
          for (final renderer in ParityRenderer.values)
            tabs[renderer]!.capture(
              width,
              height,
              p.join(out.path, '${name}_${renderer.name}.png'),
            ),
        ]);
        for (final (index, renderer) in ParityRenderer.values.indexed) {
          pages[renderer] = captures[index];
        }
        final all = compareParityReports(
          pages[ParityRenderer.flutter]!.report,
          pages[ParityRenderer.jaspr]!.report,
          tolerance: tolerance,
          knockOn: true,
        );
        // What the eye sees: the text, the colors (information only).
        final pixels = pixelDifference(
          PngPixels.decode(
            File(
              p.join(out.path, pages[ParityRenderer.flutter]!.screenshot),
            ).readAsBytesSync(),
          ),
          PngPixels.decode(
            File(
              p.join(out.path, pages[ParityRenderer.jaspr]!.screenshot),
            ).readAsBytesSync(),
          ),
        );
        final result = _PageResult(
          demo,
          width,
          pages,
          all,
          pixels,
          parityTextsApart(
            pages[ParityRenderer.flutter]!.report,
            pages[ParityRenderer.jaspr]!.report,
          ),
        );
        results.add(result);
        final differences = result.differences;
        stdout.writeln(
          '${demo.id} $width: ${differences.length} '
          '${differences.length == 1 ? 'difference' : 'differences'}'
          ', ${result.textsLine}, pixels ${_percent(pixels)}'
          '${differences.isEmpty ? '' : ', ${differences.first}'}',
        );
      }
    }
    File(p.join(out.path, 'index.html')).writeAsStringSync(
      _html(results, tolerance: tolerance, query: query, deployed: deployed),
    );
    File(p.join(out.path, 'parity.json')).writeAsStringSync(
      const JsonEncoder.withIndent(
        '  ',
      ).convert([for (final result in results) result.toJson()]),
    );
    final differing = results.where((result) => result.differences.isNotEmpty);
    stdout.writeln(
      '${results.length - differing.length}/${results.length} pages the same '
      'within ${tolerance}px: ${p.join(out.path, 'index.html')}',
    );
    if (differing.isNotEmpty && options.flag('fail')) {
      exitCode = 1;
    }
  } finally {
    for (final tab in tabs.values) {
      await tab.close();
    }
    for (final server in servers.values) {
      await server.close();
    }
  }
}

/// The window height that shows the whole of the page of [report]: the app
/// bar, the page, the bottom padding of the list and the bottom bar.
int _neededHeight(ParityReport report) =>
    (report.origin.dy + report.pageHeight + 96 + 96).ceil();

/// What a renderer gave for a page.
class _Capture {
  _Capture(this.report, this.screenshot, this.errors);

  /// The boxes, in the tall window.
  final ParityReport report;

  /// The png of the window.
  final String screenshot;

  /// The errors of the console and the exceptions.
  final List<String> errors;
}

/// The share [value] (0 to 1) as a percentage.
String _percent(double value) => '${(value * 100).toStringAsFixed(1)}%';

/// A page at a width on both renderers.
class _PageResult {
  _PageResult(
    this.demo,
    this.width,
    this.captures,
    this.all,
    this.pixels,
    this.textsApart,
  );

  final PlaygroundDemo demo;
  final int width;
  final Map<ParityRenderer, _Capture> captures;

  /// The differences, the knock-ons too.
  final List<ParityDifference> all;

  /// The share of the pixels of the screenshots that differ.
  final double pixels;

  /// The texts of one renderer only (not compared).
  final ({List<String> referenceOnly, List<String> otherOnly}) textsApart;

  /// The texts of both renderers, compared.
  int get textsCompared =>
      captures[ParityRenderer.flutter]!.report.texts.length -
      textsApart.referenceOnly.length;

  /// The texts compared and those of one side, in a few words.
  String get textsLine =>
      '$textsCompared texts'
      '${textsApart.referenceOnly.isEmpty ? '' : ', ${textsApart.referenceOnly.length} Flutter only'}'
      '${textsApart.otherOnly.isEmpty ? '' : ', ${textsApart.otherOnly.length} jaspr only'}';

  /// The differences of their own.
  List<ParityDifference> get differences => [
    for (final difference in all)
      if (!difference.knockOn) difference,
  ];

  String get anchor => '${demo.id}-$width';

  Map<String, Object?> toJson() => {
    'demo': demo.id,
    'width': width,
    'pixels': pixels,
    'texts': textsCompared,
    if (textsApart.referenceOnly.isNotEmpty)
      'flutterOnlyTexts': textsApart.referenceOnly,
    if (textsApart.otherOnly.isNotEmpty) 'jasprOnlyTexts': textsApart.otherOnly,
    'differences': [
      for (final difference in all)
        {
          'id': difference.id,
          'kind': difference.kind.name,
          if (difference.knockOn) 'knockOn': true,
          'dx': difference.dx,
          'dy': difference.dy,
          'flutter': difference.reference?.toJson()['rect'],
          'jaspr': difference.other?.toJson()['rect'],
        },
    ],
    for (final MapEntry(key: renderer, value: capture) in captures.entries)
      renderer.name: {
        'report': capture.report.toJson(),
        if (capture.errors.isNotEmpty) 'errors': capture.errors,
      },
  };
}

/// A headless Chrome showing one renderer, reading the reports the app
/// prints in its console.
class _ParityTab {
  _ParityTab(this.renderer, this.chrome, this.page) {
    page.events.listen(_onEvent);
  }

  static Future<_ParityTab> start(ParityRenderer renderer) async {
    final chrome = await HeadlessChrome.start(
      arguments: headlessChromeFlutterArguments,
    );
    final page = await chrome.openPage();
    await page.call('Page.enable');
    await page.call('Runtime.enable');
    return _ParityTab(renderer, chrome, page);
  }

  final ParityRenderer renderer;
  final HeadlessChrome chrome;
  final CdpSession page;

  /// The reports of the page shown, the last last.
  final _reports = <ParityReport>[];
  var _lastReport = DateTime.now();
  final _errors = <String>[];
  Uri? _url;

  void _onEvent(CdpEvent event) {
    switch (event.method) {
      case 'Runtime.consoleAPICalled':
        final args = (event.params['args'] as List?) ?? const [];
        final text = [
          for (final arg in args)
            '${(arg as Map)['value'] ?? arg['description'] ?? ''}',
        ].join(' ');
        final report = ParityReport.fromLine(text);
        if (report != null) {
          _reports.add(report);
          _lastReport = DateTime.now();
        } else if (event.params['type'] == 'error') {
          _errors.add(text);
        }
      case 'Runtime.exceptionThrown':
        final details = event.params['exceptionDetails'] as Map?;
        final exception = details?['exception'] as Map?;
        _errors.add(
          '${exception?['description'] ?? details?['text'] ?? 'exception'}',
        );
    }
  }

  Future<void> _size(int width, int height) => page.call(
    'Emulation.setDeviceMetricsOverride',
    {'width': width, 'height': height, 'deviceScaleFactor': 1, 'mobile': false},
  );

  /// Opens [url] in a window [width] wide; returns its first stable report.
  Future<ParityReport> load(Uri url, int width) async {
    _reports.clear();
    _errors.clear();
    _url = url;
    await _size(width, _firstHeight);
    await page.call('Page.navigate', {'url': '$url'});
    return _settled((report) => true);
  }

  /// Makes the window [height] tall, waits for the report of that window,
  /// captures it to [path].
  Future<_Capture> capture(int width, int height, String path) async {
    await _size(width, height);
    final report = await _settled(
      (report) => report.window.height.round() == height,
    );
    // A frame after the last change.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final shot = await page.call('Page.captureScreenshot', {'format': 'png'});
    File(path).writeAsBytesSync(base64Decode(shot['data']! as String));
    return _Capture(report, p.basename(path), List.of(_errors));
  }

  /// The last report matching [test] once no new one came for a while (a
  /// font or an image arriving gives a new one).
  Future<ParityReport> _settled(bool Function(ParityReport report) test) async {
    const quiet = Duration(milliseconds: 1500);
    final end = DateTime.now().add(const Duration(seconds: 90));
    while (true) {
      final last = _reports.isEmpty ? null : _reports.last;
      if (last != null &&
          test(last) &&
          DateTime.now().difference(_lastReport) > quiet) {
        return last;
      }
      if (DateTime.now().isAfter(end)) {
        throw StateError(
          '${renderer.label}: no report for $_url'
          '${_errors.isEmpty ? '' : '\n${_errors.join('\n')}'}',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> close() async {
    await page.close();
    await chrome.close();
  }
}

String _rect(ParityBox? box) => box == null
    ? '-'
    : '${_n(box.x)}, ${_n(box.y)} ${_n(box.width)} x ${_n(box.height)}';

String _n(double value) => value == value.roundToDouble()
    ? '${value.round()}'
    : value.toStringAsFixed(1);

/// The report page: a summary, then each page at each width.
String _html(
  List<_PageResult> results, {
  required double tolerance,
  required Map<String, String> query,
  Map<ParityRenderer, Uri> deployed = const {},
}) {
  final escape = const HtmlEscape().convert;
  final buffer = StringBuffer()
    ..writeln('<!DOCTYPE html>')
    ..writeln('<html lang="en"><head><meta charset="utf-8">')
    ..writeln('<title>funi parity: Flutter and jaspr</title>')
    ..writeln('<style>$_css</style></head><body>')
    ..writeln('<h1>funi parity: Flutter and jaspr</h1>')
    ..writeln(
      '<p>Each page of the playground, built by Flutter (the reference) and '
      'by jaspr, measured by the app itself (<code>?parity</code>). A box '
      'differs when its size, or its place in the box around it, is more '
      'than ${_n(tolerance)}px apart; a knock-on (grey) is accounted for by '
      'the boxes in it, or above it. The pixels: the share of the '
      'screenshots that differ (the text drawn, the colors), for the eye. ${escape(query.entries.where((e) => e.key != 'parity').map((e) => '${e.key}=${e.value}').join(', '))}</p>',
    )
    ..writeln(
      '<p>${[for (final renderer in ParityRenderer.values) '${renderer.label}: ${deployed[renderer] == null ? 'local build' : 'deployed, <a href="${escape('${deployed[renderer]}')}">${escape('${deployed[renderer]}')}</a>'}'].join(', ')}</p>',
    )
    ..writeln(
      '<table class="summary"><tr><th>page</th><th>width</th>'
      '<th>differences</th><th>largest</th><th>pixels</th><th>errors</th></tr>',
    );
  for (final result in results) {
    final errors = result.captures.values.fold(
      0,
      (count, c) => count + c.errors.length,
    );
    final largest = result.differences.isEmpty
        ? null
        : result.differences.first;
    buffer.writeln(
      '<tr class="${result.differences.isEmpty ? 'same' : 'differs'}">'
      '<td><a href="#${result.anchor}">${escape(result.demo.id)}</a></td>'
      '<td>${result.width}</td><td>${result.differences.length}</td>'
      '<td>${largest == null ? '' : escape('${largest.id} (${largest.delta.isFinite ? '${_n(largest.delta)}px' : largest.kind.name})')}</td>'
      '<td>${_percent(result.pixels)}</td>'
      '<td>${errors == 0 ? '' : errors}</td></tr>',
    );
  }
  buffer.writeln('</table>');
  for (final result in results) {
    final flutter = result.captures[ParityRenderer.flutter]!;
    final jaspr = result.captures[ParityRenderer.jaspr]!;
    buffer
      ..writeln('<section id="${result.anchor}">')
      ..writeln(
        '<h2>${escape(result.demo.title)} <small>${escape(result.demo.id)}, '
        '${result.width}px, ${result.differences.length} '
        '${result.differences.length == 1 ? 'difference' : 'differences'}, '
        '${escape(result.textsLine)}, pixels ${_percent(result.pixels)}</small></h2>',
      );
    if (result.all.isNotEmpty) {
      buffer.writeln(
        '<table><tr><th>box</th><th>what</th><th>Flutter</th>'
        '<th>jaspr</th><th>jaspr - Flutter</th></tr>',
      );
      for (final difference in result.all) {
        buffer.writeln(
          '<tr${difference.knockOn ? ' class="knock-on"' : ''}>'
          '<td>${escape(difference.id)}</td>'
          '<td>${difference.kind.name}${difference.knockOn ? ', knock-on' : ''}</td>'
          '<td>${_rect(difference.reference)}</td><td>${_rect(difference.other)}</td>'
          '<td>${difference.delta.isFinite ? '${_n(difference.dx)}, ${_n(difference.dy)}' : ''}</td></tr>',
        );
      }
      buffer.writeln('</table>');
    }
    for (final (label, texts) in [
      ('Flutter only', result.textsApart.referenceOnly),
      ('jaspr only', result.textsApart.otherOnly),
    ]) {
      if (texts.isNotEmpty) {
        buffer.writeln(
          '<p class="apart">Texts $label (not compared): '
          '${escape(texts.map((id) => id.substring(parityTextPrefix.length)).join(' · '))}</p>',
        );
      }
    }
    for (final MapEntry(key: renderer, value: capture)
        in result.captures.entries) {
      for (final error in capture.errors) {
        buffer.writeln(
          '<p class="error">${renderer.label}: ${escape(error)}</p>',
        );
      }
    }
    String shot(_Capture capture, bool reference) {
      final report = capture.report;
      final outlines = StringBuffer();
      for (final difference in result.differences) {
        final box = reference ? difference.reference : difference.other;
        if (box == null) {
          continue;
        }
        String percent(double value, double total) =>
            '${(value / total * 100).toStringAsFixed(3)}%';
        outlines.write(
          '<div class="box" title="${escape(difference.id)}" style="'
          'left:${percent(report.origin.dx + box.x, report.window.width)};'
          'top:${percent(report.origin.dy + box.y, report.window.height)};'
          'width:${percent(box.width, report.window.width)};'
          'height:${percent(box.height, report.window.height)}"></div>',
        );
      }
      return '<div class="shot"><img src="${capture.screenshot}" '
          'loading="lazy">$outlines</div>';
    }

    buffer
      ..writeln('<div class="shots">')
      ..writeln(
        '<figure>${shot(flutter, true)}<figcaption>Flutter</figcaption></figure>',
      )
      ..writeln(
        '<figure>${shot(jaspr, false)}<figcaption>jaspr</figcaption></figure>',
      )
      ..writeln(
        '<figure><div class="shot"><img src="${flutter.screenshot}" loading="lazy">'
        '<img class="difference" src="${jaspr.screenshot}" loading="lazy"></div>'
        '<figcaption>difference (black: the same)</figcaption></figure>',
      )
      ..writeln('</div></section>');
  }
  buffer.writeln('</body></html>');
  return buffer.toString();
}

const _css = '''
body { font: 14px/1.4 system-ui, sans-serif; margin: 24px; color: #1d1b20; }
table { border-collapse: collapse; margin: 8px 0 16px; }
th, td { border: 1px solid #ccc; padding: 3px 8px; text-align: left; font-variant-numeric: tabular-nums; }
tr.differs td:first-child a { color: #b3261e; font-weight: 600; }
tr.same td:first-child a { color: #386a20; }
section { border-top: 2px solid #ddd; padding-top: 8px; margin-top: 24px; }
h2 small { font-weight: 400; color: #666; font-size: 14px; }
.shots { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; align-items: start; }
figure { margin: 0; }
figcaption { color: #666; text-align: center; }
.shot { position: relative; line-height: 0; border: 1px solid #ccc; }
.shot img { width: 100%; }
.shot img.difference { position: absolute; left: 0; top: 0; mix-blend-mode: difference; }
.box { position: absolute; outline: 2px solid #e8175d; background: #e8175d22; }
.error { color: #b3261e; font-family: monospace; white-space: pre-wrap; }
tr.knock-on td { color: #999; }
.apart { color: #666; font-size: 13px; }
''';
