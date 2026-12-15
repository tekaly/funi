// The renderer on the VM (jaspr_test, dart:io); the browser tests:
// *_browser_test.dart.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_web.dart' as funi;
import 'package:funi_ui/link.dart' as funi;
import 'package:funi_ui/responsive.dart' as funi;
import 'package:funi_ui/services.dart' as funi;
import 'package:funi_ui_jaspr/build.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:funi_ui_jaspr/server.dart';
import 'package:funi_ui_jaspr/src/css.dart';
import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

import 'src/messages.dart';
import 'src/theme_probe.dart';

/// Records the lifecycle calls of the test states.
final _log = <String>[];

class _Child extends funi.StatefulWidget {
  const _Child(this.label);

  final String label;

  @override
  funi.State<_Child> createState() => _ChildState();
}

class _ChildState extends funi.State<_Child> {
  var _count = 0;

  @override
  void initState() {
    super.initState();
    _log.add('init ${widget.label}');
  }

  @override
  void didUpdateWidget(_Child oldWidget) {
    super.didUpdateWidget(oldWidget);
    _log.add('update ${oldWidget.label}>${widget.label}');
  }

  @override
  void dispose() {
    _log.add('dispose ${widget.label}');
    super.dispose();
  }

  @override
  funi.Widget build(funi.BuildContext context) => funi.FloatingActionButton(
    onPressed: () => setState(() => _count++),
    child: funi.Text('${widget.label} $_count'),
  );
}

class _OtherChild extends funi.StatefulWidget {
  const _OtherChild();

  @override
  funi.State<_OtherChild> createState() => _OtherChildState();
}

class _OtherChildState extends funi.State<_OtherChild> {
  @override
  void initState() {
    super.initState();
    _log.add('init other');
  }

  @override
  funi.Widget build(funi.BuildContext context) => const funi.Text('other');
}

/// Reads the theme: rebuilt when the theme above changes.
class _ThemeReader extends funi.StatelessWidget {
  const _ThemeReader();

  @override
  funi.Widget build(funi.BuildContext context) => funi.Text(
    'primary ${colorCss(funi.Theme.of(context).colorScheme.primary)}',
  );
}

late _ParentState _parent;

class _Parent extends funi.StatefulWidget {
  const _Parent();

  @override
  funi.State<_Parent> createState() => _ParentState();
}

class _ParentState extends funi.State<_Parent> {
  var label = 'a';
  var other = false;
  var seed = funi.Colors.deepPurple;

  @override
  void initState() {
    super.initState();
    _parent = this;
  }

  void change(void Function() fn) => setState(fn);

  @override
  funi.Widget build(funi.BuildContext context) => funi.MaterialApp(
    home: funi.Theme(
      data: funi.ThemeData(
        colorScheme: funi.ColorScheme.fromSeed(seedColor: seed),
      ),
      child: funi.Scaffold(
        body: funi.Column(
          children: [
            const _ThemeReader(),
            if (other) const _OtherChild() else _Child(label),
          ],
        ),
      ),
    ),
  );
}

void main() {
  setUp(_log.clear);

  testComponents('state kept on rebuild, replaced on type change', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(const _Parent()));
    expect(_log, ['init a']);
    expect(find.text('a 0'), findsOneComponent);

    await tester.click(find.tag('button'));
    expect(find.text('a 1'), findsOneComponent);

    _parent.change(() => _parent.label = 'b');
    await tester.pump();
    expect(find.text('b 1'), findsOneComponent);
    expect(_log, ['init a', 'update a>b']);

    _parent.change(() => _parent.other = true);
    await tester.pump();
    expect(find.text('other'), findsOneComponent);
    expect(_log, ['init a', 'update a>b', 'dispose b', 'init other']);
  });

  testComponents('Theme.of rebuilds on theme change', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(const _Parent()));
    String primary(funi.Color seed) =>
        colorCss(funi.ColorScheme.fromSeed(seedColor: seed).primary);
    expect(
      find.text('primary ${primary(funi.Colors.deepPurple)}'),
      findsOneComponent,
    );

    _parent.change(() => _parent.seed = funi.Colors.teal);
    await tester.pump();
    expect(
      find.text('primary ${primary(funi.Colors.teal)}'),
      findsOneComponent,
    );
  });

  test('css', () {
    expect(colorCss(const funi.Color(0xFF6750A4)), '#6750a4');
    expect(colorCss(const funi.Color(0x80000000)), 'rgba(0, 0, 0, 0.502)');
    expect(pxCss(28), '28px');
    expect(pxCss(0.25), '0.25px');
    expect(textStyleCss(const funi.TextTheme().headlineMedium), {
      'font-size': '28px',
      'font-weight': '400',
      'letter-spacing': '0px',
      // Read by its glyphs (funi-glyphs: half of it to the right).
      '--funi-ls': '0px',
      '--funi-line-height': '1.29',
      'line-height': '1.29',
    });
    // A text, a span: the `.funi-text` rule makes the line height.
    expect(
      textStyleCss(const funi.TextStyle(height: 1.45), lineHeight: false),
      {'--funi-line-height': '1.45'},
    );
    expect(
      edgeInsetsCss(const funi.EdgeInsets.fromLTRB(1, 2, 3, 4)),
      '2px 3px 4px 1px',
    );
    expect(borderRadiusCss(funi.BorderRadius.circular(12)), '12px');
    expect(
      borderRadiusCss(
        const funi.BorderRadius.only(topLeft: funi.Radius.circular(4)),
      ),
      '4px 0px 0px 0px',
    );
    // Flutter blur radius 30: sigma 17.82, css blur 35.64.
    expect(blurCss(30), closeTo(35.64, 0.01));
    expect(
      boxShadowCss(const [
        funi.BoxShadow(
          color: funi.Color(0x0E191417),
          offset: funi.Offset(0, 10),
          blurRadius: 30,
        ),
      ]),
      '0px 10px 35.64px 0px rgba(25, 20, 23, 0.055)',
    );
    expect(
      gradientCss(
        const funi.LinearGradient(
          colors: [funi.Colors.black, funi.Colors.white],
        ),
      ),
      'linear-gradient(90deg, #000000, #ffffff)',
    );
    expect(
      gradientCss(
        const funi.LinearGradient(
          begin: funi.Alignment.topCenter,
          end: funi.Alignment.bottomCenter,
          colors: [funi.Colors.black, funi.Colors.white],
          stops: [0, 0.68],
        ),
      ),
      'linear-gradient(180deg, #000000 0%, #ffffff 68%)',
    );
    expect(
      boxDecorationCss(
        funi.BoxDecoration(
          color: funi.Colors.white,
          border: funi.Border.all(color: funi.Colors.black),
          borderRadius: funi.BorderRadius.circular(8),
        ),
      ),
      {
        'background-color': '#ffffff',
        'border': '1px solid #000000',
        'border-radius': '8px',
      },
    );
    expect(
      textLayoutCss(funi.TextAlign.center, 1, funi.TextOverflow.ellipsis),
      {
        'text-align': 'center',
        'white-space': 'pre',
        'max-width': '100%',
        'overflow': 'hidden',
        'text-overflow': 'ellipsis',
      },
    );
    expect(boxFitCss(null), 'scale-down');
  });

  testComponents('layout primitives', (tester) async {
    var taps = 0;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Scaffold(
            body: funi.ListView(
              padding: const funi.EdgeInsets.all(16),
              children: [
                funi.Row(
                  children: [
                    const funi.Expanded(child: funi.Text('left')),
                    funi.InkWell(
                      onTap: () => taps++,
                      child: const funi.Text('tap'),
                    ),
                  ],
                ),
                const funi.Divider(),
                const funi.Wrap(
                  spacing: 8,
                  children: [funi.Text('a'), funi.Text('b')],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('left'), findsOneComponent);
    expect(find.text('a'), findsOneComponent);
    // The ink well element itself receives the click.
    await tester.click(
      find
          .ancestor(
            of: find.text('tap'),
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent &&
                  component.attributes?['role'] == 'button',
            ),
          )
          .first,
    );
    expect(taps, 1);
  });

  test('rich text css', () {
    expect(
      textStyleCss(
        const funi.TextStyle(
          backgroundColor: funi.Colors.white,
          fontStyle: funi.FontStyle.italic,
          decoration: funi.TextDecoration.underline,
          decorationColor: funi.Colors.black,
        ),
      ),
      {
        'background-color': '#ffffff',
        'font-style': 'italic',
        'text-decoration-line': 'underline',
        'text-decoration-color': '#000000',
      },
    );
    expect(
      textDecorationCss(
        funi.TextDecoration.combine(const [
          funi.TextDecoration.underline,
          funi.TextDecoration.lineThrough,
        ]),
      ),
      'underline line-through',
    );
    expect(textDecorationCss(funi.TextDecoration.none), 'none');
  });

  testComponents('a rich text: styled spans, a link', (tester) async {
    var taps = 0;
    final link = funi.TapGestureRecognizer()..onTap = () => taps++;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Scaffold(
            body: funi.Text.rich(
              funi.TextSpan(
                text: 'Read ',
                children: [
                  const funi.TextSpan(
                    text: 'the',
                    style: funi.TextStyle(fontWeight: funi.FontWeight.bold),
                  ),
                  const funi.TextSpan(text: ' '),
                  funi.TextSpan(
                    text: 'white paper',
                    recognizer: link,
                    style: const funi.TextStyle(
                      decoration: funi.TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Read '), findsOneComponent);
    final bold = _dom(
      find.ancestor(of: find.text('the'), matching: find.tag('span')).first,
    );
    expect(bold.styles?.properties, {'font-weight': '700'});
    final linkElement = _dom(
      find
          .ancestor(of: find.text('white paper'), matching: find.tag('span'))
          .first,
    );
    expect(linkElement.classes, 'funi-link');
    expect(linkElement.attributes, {'role': 'link', 'tabindex': '0'});
    final underline = _dom(
      find
          .ancestor(of: find.text('white paper'), matching: find.tag('span'))
          .at(1),
    );
    expect(underline.styles?.properties, {'text-decoration-line': 'underline'});
    await tester.click(
      find
          .ancestor(of: find.text('white paper'), matching: find.tag('span'))
          .first,
    );
    expect(taps, 1);
  });

  testComponents('a list tile: Material 3 sizes and colors', (tester) async {
    var taps = 0;
    final scheme = funi.ThemeData.fallback().colorScheme;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Scaffold(
            body: funi.ListView(
              children: [
                funi.ListTile(
                  leading: const funi.Icon(funi.Icons.info_outlined),
                  title: const funi.Text('one'),
                  trailing: const funi.Icon(funi.Icons.chevron_right),
                  onTap: () => taps++,
                ),
                const funi.ListTile(
                  title: funi.Text('two'),
                  subtitle: funi.Text('line'),
                ),
                const funi.ListTile(
                  title: funi.Text('three'),
                  subtitle: funi.Text('lines'),
                  isThreeLine: true,
                  selected: true,
                ),
                funi.ListTile(
                  title: const funi.Text('off'),
                  enabled: false,
                  onTap: () => taps++,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    DomComponent tile(String title) => _dom(
      find
          .ancestor(
            of: find.text(title),
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent &&
                  (component.classes ?? '')
                      .split(' ')
                      .contains('funi-list-tile'),
            ),
          )
          .first,
    );
    String? titleColor(String title) => _dom(
      find
          .ancestor(
            of: find.text(title),
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent &&
                  component.classes == 'funi-list-tile-title',
            ),
          )
          .first,
    ).styles?.properties['color'];

    final one = tile('one');
    expect(one.classes, 'funi-list-tile funi-ink');
    expect(one.attributes, {'role': 'button', 'tabindex': '0'});
    expect(one.styles?.properties, {
      'min-height': '56px',
      'padding': '8px 24px 8px 16px',
      '--funi-icon-color': colorCss(scheme.onSurfaceVariant),
    });
    expect(titleColor('one'), colorCss(scheme.onSurface));

    expect(tile('two').classes, 'funi-list-tile');
    expect(tile('two').attributes, isEmpty);
    expect(tile('two').styles?.properties['min-height'], '72px');

    final three = tile('three');
    expect(three.classes, 'funi-list-tile funi-list-tile-three');
    expect(three.styles?.properties['min-height'], '88px');
    expect(
      three.styles?.properties['--funi-icon-color'],
      colorCss(scheme.primary),
    );
    expect(titleColor('three'), colorCss(scheme.primary));

    final off = tile('off');
    expect(off.attributes, {'role': 'button', 'aria-disabled': 'true'});
    expect(off.events, isNull);
    expect(titleColor('off'), 'rgba(0, 0, 0, 0.380)');

    await tester.click(find.byComponentPredicate((c) => c == one));
    expect(taps, 1);
  });
  testComponents('Image.asset, ListView.builder: the first batch on the VM', (
    tester,
  ) async {
    final built = <int>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.Image.asset('assets/logo.webp', package: 'pkg', width: 10),
              funi.Expanded(
                child: funi.ListView.builder(
                  itemCount: 1000,
                  itemBuilder: (context, index) {
                    built.add(index);
                    return funi.Text('item $index');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // The url of an asset is its key (jaspr build writes lib/ there).
    expect(
      _dom(find.tag('img')).attributes?['src'],
      'packages/pkg/assets/logo.webp',
    );
    expect(built, List.generate(20, (index) => index));
    expect(find.text('item 19'), findsOneComponent);
    expect(find.text('item 20'), findsNothing);
  });

  testComponents('Image.memory: a data url, its type sniffed or given', (
    tester,
  ) async {
    // The first bytes of a WebP file (RIFF....WEBP).
    final webp = Uint8List.fromList([
      ...'RIFF'.codeUnits,
      0,
      0,
      0,
      0,
      ...'WEBPVP8 '.codeUnits,
    ]);
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.Image.memory(webp, width: 10),
              funi.Image.memory(
                Uint8List.fromList([1, 2, 3]),
                mimeType: 'image/png',
              ),
            ],
          ),
        ),
      ),
    );
    final sources = [
      for (final element in find.tag('img').evaluate())
        _dom(find.byElementPredicate((e) => e == element)).attributes?['src'],
    ];
    expect(sources, [
      'data:image/webp;base64,${base64Encode(webp)}',
      'data:image/png;base64,AQID',
    ]);
  });

  testComponents('an open ListView.builder ends where null is returned', (
    tester,
  ) async {
    final built = <int>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.ListView.builder(
            itemBuilder: (context, index) {
              built.add(index);
              return index < 3 ? funi.Text('end $index') : null;
            },
          ),
        ),
      ),
    );
    expect(built, [0, 1, 2, 3]);
    expect(find.text('end 2'), findsOneComponent);
  });

  test('pruneFuniJasprBuild keeps the declared assets only', () async {
    final dir = await Directory.systemTemp.createTemp('funi_prune');
    addTearDown(() => dir.delete(recursive: true));
    final build = '${dir.path}/build/jaspr';
    for (final path in [
      'index.html',
      'main.client.dart.js',
      '.build.manifest',
      '.dart_tool/x',
      'packages/app/assets/logo.webp',
      'packages/app/assets/icons/a.svg',
      'packages/app/src/app.dart',
      'packages/jaspr/jaspr.dart',
      'packages/other/data.json',
    ]) {
      await File('$build/$path').create(recursive: true);
    }
    final pubspec = File('${dir.path}/pubspec.yaml')
      ..writeAsStringSync('''
name: app
funi:
  assets:
    - packages/app/assets/
    - packages/other/data.json
''');
    expect(funiJasprAssets(pubspecPath: pubspec.path), [
      'packages/app/assets/',
      'packages/other/data.json',
    ]);
    final kept = await pruneFuniJasprBuild(
      buildPath: build,
      assets: funiJasprAssets(pubspecPath: pubspec.path),
    );
    expect(kept, [
      'packages/app/assets/icons/a.svg',
      'packages/app/assets/logo.webp',
      'packages/other/data.json',
    ]);
    final left = [
      for (final entity in Directory(build).listSync(recursive: true))
        // Windows lists them with its own separator.
        entity.path.substring(build.length + 1).replaceAll(r'\', '/'),
    ]..sort();
    expect(left, [
      'index.html',
      'main.client.dart.js',
      'packages',
      'packages/app',
      'packages/app/assets',
      'packages/app/assets/icons',
      'packages/app/assets/icons/a.svg',
      'packages/app/assets/logo.webp',
      'packages/other',
      'packages/other/data.json',
    ]);
    // Without assets: no packages folder left.
    await pruneFuniJasprBuild(buildPath: build, assets: const []);
    expect(Directory('$build/packages').existsSync(), isFalse);
  });

  testComponents('localizations: the first supported locale on the VM', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          supportedLocales: [funi.Locale('fr'), funi.Locale('en')],
          localizationsDelegates: [TestMessagesDelegate()],
          home: TestHello(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Bonjour fr'), findsOneComponent);
  });

  testComponents('localizations: the locale of the app, a later load', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          locale: funi.Locale('de'),
          supportedLocales: [funi.Locale('fr'), funi.Locale('de')],
          localizationsDelegates: [TestMessagesDelegate(later: true)],
          home: TestHello(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Hallo de'), findsNothing);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await tester.pump();
    expect(find.text('Hallo de'), findsOneComponent);
  });

  testComponents('theme mode: dark, system (light on the VM), extensions', (
    tester,
  ) async {
    final mode = funi.ValueNotifier(funi.ThemeMode.dark);
    tester.pumpComponent(funiUiJaspr.component(testThemedApp(mode)));
    await tester.pump();
    expect(find.text('dark light dark'), findsOneComponent);
    mode.value = funi.ThemeMode.system;
    await tester.pump();
    expect(find.text('light light light'), findsOneComponent);
  });
  test('fonts css: the rules, the fallbacks', () {
    expect(
      fontFaceCss(const [
        funi.FontAsset('Poppins', 'packages/x/fonts/Poppins-Regular.ttf'),
        funi.FontAsset(
          'Poppins',
          'packages/x/fonts/Poppins-Italic.ttf',
          style: funi.FontStyle.italic,
        ),
      ]),
      '@font-face { font-family: "Poppins"; '
      'src: url("packages/x/fonts/Poppins-Regular.ttf") format("truetype"); '
      'font-weight: 400; font-style: normal; font-display: swap; }\n'
      '@font-face { font-family: "Poppins"; '
      'src: url("packages/x/fonts/Poppins-Italic.ttf") format("truetype"); '
      'font-weight: 400; font-style: italic; font-display: swap; }',
    );
    // Web files: a rule each, in place of the file of Flutter, the first
    // of the list last (the browser tries it first).
    expect(
      fontFaceCss(const [
        funi.FontAsset(
          'Poppins',
          'fonts/Poppins-Bold.ttf',
          weight: funi.FontWeight.w700,
          web: [
            funi.WebFontAsset(
              'fonts/web/Poppins-Bold.latin.woff2',
              unicodeRange: 'U+0000-00FF',
            ),
            funi.WebFontAsset('fonts/web/Poppins-Bold.rest.woff2'),
          ],
        ),
      ]),
      '@font-face { font-family: "Poppins"; '
      'src: url("fonts/web/Poppins-Bold.rest.woff2") format("woff2"); '
      'font-weight: 700; font-style: normal; font-display: swap; }\n'
      '@font-face { font-family: "Poppins"; '
      'src: url("fonts/web/Poppins-Bold.latin.woff2") format("woff2"); '
      'font-weight: 700; font-style: normal; unicode-range: U+0000-00FF; '
      'font-display: swap; }',
    );
    expect(
      fontFamilyCss('Poppins'),
      '"Poppins", Roboto, system-ui, -apple-system, "Segoe UI", sans-serif',
    );
    expect(
      fontFamilyCss('JetBrains Mono'),
      '"JetBrains Mono", ui-monospace, Menlo, Consolas, monospace',
    );
  });

  testComponents('component themes, icons and fonts of the theme', (
    tester,
  ) async {
    const paper = funi.Color(0xFFF3F4F6);
    const line = funi.Color(0xFFE2E4E9);
    const accent = funi.Color(0xFF3157D5);
    const radius = funi.BorderRadius.all(funi.Radius.circular(16));
    final scheme = funi.ColorScheme.fromSeed(seedColor: accent);
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          fonts: const [funi.FontAsset('Poppins', 'fonts/Poppins.ttf')],
          theme: funi.ThemeData(
            colorScheme: scheme,
            fontFamily: 'Poppins',
            scaffoldBackgroundColor: paper,
            canvasColor: paper,
            iconTheme: const funi.IconThemeData(color: line, size: 22),
            appBarTheme: const funi.AppBarThemeData(
              backgroundColor: paper,
              titleTextStyle: funi.TextStyle(fontSize: 18),
            ),
            cardTheme: const funi.CardThemeData(
              elevation: 0,
              margin: funi.EdgeInsets.zero,
              shape: funi.RoundedRectangleBorder(
                borderRadius: radius,
                side: funi.BorderSide(color: line),
              ),
            ),
            dividerTheme: const funi.DividerThemeData(color: line, space: 1),
            floatingActionButtonTheme: const funi.FloatingActionButtonThemeData(
              backgroundColor: accent,
              foregroundColor: funi.Color(0xFFFFFFFF),
              shape: funi.RoundedRectangleBorder(borderRadius: radius),
            ),
          ),
          home: funi.Scaffold(
            appBar: const funi.AppBar(title: funi.Text('bar')),
            floatingActionButton: funi.FloatingActionButton(
              onPressed: () {},
              child: const funi.Icon(funi.Icons.add),
            ),
            body: const funi.Column(
              children: [
                funi.Card(child: funi.Text('card')),
                funi.Divider(),
                funi.Icon(funi.Icons.info_outlined),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    Map<String, String> stylesOf(String classes) =>
        _dom(
          find.byComponentPredicate(
            (component) =>
                component is DomComponent &&
                (component.classes ?? '').split(' ').contains(classes),
          ),
        ).styles?.properties ??
        const {};
    final app = stylesOf('funi-app');
    expect(app['background-color'], colorCss(paper));
    expect(app['font-family'], fontFamilyCss('Poppins'));
    expect(app['--funi-icon-color'], colorCss(line));
    expect(app['--funi-icon-size'], '22px');
    expect(
      find.byComponentPredicate(
        (component) =>
            component is RawText &&
            component.text.contains('src: url("fonts/Poppins.ttf")'),
      ),
      findsOneComponent,
    );
    expect(stylesOf('funi-scaffold')['background-color'], colorCss(paper));
    final bar = stylesOf('funi-app-bar');
    expect(bar['background-color'], colorCss(paper));
    // Its icons: its color, 24px.
    expect(bar['--funi-icon-color'], 'currentColor');
    expect(bar['--funi-icon-size'], '24px');
    expect(
      _dom(
        find.ancestor(
          of: find.text('bar'),
          matching: find.byComponentPredicate(
            (component) =>
                component is DomComponent &&
                (component.classes ?? '').contains('funi-app-bar-title'),
          ),
        ),
      ).styles?.properties['font-size'],
      '18px',
    );
    final fab = stylesOf('funi-fab');
    expect(fab['background-color'], colorCss(accent));
    expect(fab['border-radius'], '16px');
    final card = _dom(
      find
          .ancestor(
            of: find.text('card'),
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent &&
                  component.styles?.properties['border-radius'] == '16px',
            ),
          )
          .first,
    ).styles!.properties;
    expect(card['margin'], '0px 0px 0px 0px');
    expect(card['box-shadow'], elevationCss(0));
    expect(card['border'], '1px solid ${colorCss(line)}');
    expect(stylesOf('funi-divider')['height'], '1px');
    // An icon without size: the one of the theme (the variable).
    final icon = stylesOf('funi-icon');
    expect(icon['width'], 'var(--funi-icon-size, 24px)');
  });
  testComponents('Link: an anchor the browser follows; the size', (
    tester,
  ) async {
    funi.Widget probe(funi.BuildContext context, String label) =>
        funi.Text('$label ${funi.MediaQuery.sizeOf(context)}');
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.Link(
                uri: Uri.parse('https://example.com/a?b=1'),
                target: funi.LinkTarget.blank,
                builder: (context, followLink) =>
                    probe(context, 'blank ${followLink != null}'),
              ),
              funi.Link(
                uri: Uri.parse('/fr/'),
                builder: (context, followLink) =>
                    probe(context, 'self ${followLink != null}'),
              ),
              funi.Link(
                uri: null,
                builder: (context, followLink) =>
                    probe(context, 'none ${followLink != null}'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final anchors = find
        .byComponentPredicate(
          (component) => component is DomComponent && component.tag == 'a',
        )
        .evaluate()
        .map((element) => (element.component as DomComponent).attributes)
        .toList();
    expect(anchors, [
      {
        'href': 'https://example.com/a?b=1',
        'target': '_blank',
        'rel': 'noopener',
      },
      {'href': '/fr/'},
    ]);
    // The VM: Flutter's test view.
    expect(find.text('blank false Size(800.0, 600.0)'), findsOneComponent);
    expect(find.text('self false Size(800.0, 600.0)'), findsOneComponent);
    expect(find.text('none false Size(800.0, 600.0)'), findsOneComponent);
  });
  testComponents('Semantics: headings, labels', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.Semantics(headingLevel: 1, child: funi.Text('page')),
              funi.Semantics(header: true, child: funi.Text('section')),
              funi.Semantics(
                header: true,
                headingLevel: 3,
                child: funi.Text('part'),
              ),
              funi.Semantics(label: 'two dots', child: funi.Text('..')),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    DomComponent tag(String name) => _dom(
      find.byComponentPredicate(
        (component) => component is DomComponent && component.tag == name,
      ),
    );
    for (final name in ['h1', 'h2', 'h3']) {
      expect(tag(name).classes, 'funi-box funi-heading');
    }
    expect(
      find.ancestor(of: find.text('page'), matching: find.tag('h1')),
      findsOneComponent,
    );
    expect(
      find.ancestor(of: find.text('section'), matching: find.tag('h2')),
      findsOneComponent,
    );
    final labelled = _dom(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?['aria-label'] == 'two dots',
      ),
    );
    expect(labelled.tag, 'div');
    // The headings look as their text.
    expect(
      funiBaseCss,
      contains('.funi-heading { margin: 0; font: inherit; }'),
    );
  });

  test('Semantics: an image, a live region; ExcludeSemantics', () async {
    final html = await renderFuniPage(
      const funi.MaterialApp(
        home: funi.Column(
          children: [
            // A picture made of widgets: one image, what is inside is not
            // read.
            funi.Semantics(
              label: 'A "shared" folder',
              image: true,
              child: funi.ExcludeSemantics(child: funi.Text('drawn')),
            ),
            funi.Semantics(liveRegion: true, child: funi.Text('step one')),
            funi.ExcludeSemantics(excluding: false, child: funi.Text('kept')),
            funi.Semantics(image: false, liveRegion: false, label: 'plain'),
            // A node of its own for Flutter: an element is one already.
            funi.Semantics(container: true, label: 'apart'),
            funi.Semantics(
              identifier: 'part-ragu',
              headingLevel: 2,
              child: funi.Text('Ragù'),
            ),
          ],
        ),
      ),
    );
    expect(
      // The renderer breaks the lines of a deep element: the tags only.
      html.replaceAll(RegExp(r'>\n\s*<'), '><'),
      contains(
        '<div class="funi-box" aria-label="A &quot;shared&quot; folder" '
        'role="img"><div class="funi-box" aria-hidden="true">'
        '<span class="funi-text"><span class="funi-glyphs">drawn</span></span></div></div>',
      ),
    );
    // Said again when it changes, whole.
    expect(
      html,
      contains(
        '<div class="funi-box" aria-live="polite" aria-atomic="true">'
        '<span class="funi-text"><span class="funi-glyphs">step one</span></span></div>',
      ),
    );
    expect(
      html,
      contains(
        '<div class="funi-box"><span class="funi-text"><span class="funi-glyphs">kept</span></span></div>',
      ),
    );
    expect(html, contains('<div class="funi-box" aria-label="plain"></div>'));
    expect(html, contains('<div class="funi-box" aria-label="apart"></div>'));
    // An id: a link to #part-ragu scrolls to it, without a script.
    expect(
      html,
      contains(
        '<h2 class="funi-box funi-heading" id="part-ragu">'
        '<span class="funi-text"><span class="funi-glyphs">Ragù</span></span></h2>',
      ),
    );
    expect('aria-hidden='.allMatches(html), hasLength(1));
    expect('role="img"'.allMatches(html), hasLength(1));
    expect('aria-live='.allMatches(html), hasLength(1));
  });

  test('focusNode: the same button, the same ink well in the page', () async {
    funi.Widget controls(funi.FocusNode? node) => funi.Column(
      children: [
        funi.TextButton(
          focusNode: node,
          onPressed: () {},
          child: const funi.Text('a'),
        ),
        funi.TextButton(
          focusNode: node == null ? null : funi.FocusNode(),
          onPressed: () {},
          onLongPress: () {},
          child: const funi.Text('long'),
        ),
        funi.IconButton(
          focusNode: node == null ? null : funi.FocusNode(),
          onPressed: () {},
          tooltip: 'More',
          icon: const funi.Text('i'),
        ),
        funi.InkWell(
          focusNode: node == null ? null : funi.FocusNode(),
          onTap: () {},
          child: const funi.Text('ink'),
        ),
        // Not to be pressed: a box without a tabindex, with a node too.
        funi.InkWell(
          focusNode: node == null ? null : funi.FocusNode(),
          child: const funi.Text('still'),
        ),
      ],
    );
    final node = funi.FocusNode();
    final plain = await renderFuniPage(funi.MaterialApp(home: controls(null)));
    final focusable = await renderFuniPage(
      funi.MaterialApp(home: controls(node)),
    );
    expect(focusable, plain);
    expect('<button '.allMatches(plain), hasLength(3));
    expect('role="button"'.allMatches(plain), hasLength(1));
    // On a server no control has the focus, asking for it does nothing.
    node.requestFocus();
    expect([node.hasFocus, node.hasPrimaryFocus], [false, false]);
    node.dispose();
  });

  test('CallbackShortcuts: a box around its child; no motion to read', () async {
    final html = await renderFuniPage(
      funi.MaterialApp(
        home: funi.Column(
          children: [
            funi.CallbackShortcuts(
              bindings: {
                const funi.SingleActivator(funi.LogicalKeyboardKey.space):
                    () {},
              },
              child: const funi.Text('keys'),
            ),
            // As wide as allowed when its child is.
            const funi.CallbackShortcuts(
              bindings: {},
              child: funi.SizedBox(width: double.infinity, height: 4),
            ),
            const funi.ExcludeSemantics(
              child: funi.SizedBox(width: double.infinity, height: 4),
            ),
            // Out of the focus: inert, the pointer and the screen
            // readers with it.
            const funi.ExcludeFocus(child: funi.Text('shown')),
            const funi.ExcludeFocus(excluding: false, child: funi.Text('used')),
            // The VM knows nothing of the system: no less motion.
            funi.Builder(
              builder: (context) => funi.Text(
                'less motion '
                '${funi.MediaQuery.disableAnimationsOf(context)}',
              ),
            ),
          ],
        ),
      ),
    );
    // The listener is added in the page: nothing of it in the html.
    expect(
      html,
      contains(
        '<div class="funi-box"><span class="funi-text"><span class="funi-glyphs">keys</span></span></div>',
      ),
    );
    expect(html, contains('<div class="funi-box funi-fill-w">'));
    expect(
      html,
      contains('<div class="funi-box funi-fill-w" aria-hidden="true">'),
    );
    expect(
      html,
      matches(
        '<div class="funi-box" inert(="")?>'
        '<span class="funi-text"><span class="funi-glyphs">shown</span></span></div>',
      ),
    );
    expect(
      html,
      contains(
        '<div class="funi-box"><span class="funi-text"><span class="funi-glyphs">used</span></span></div>',
      ),
    );
    expect(html, contains('less motion false'));
  });

  test('renderFuniPage: the html of a page, its head, on the VM', () async {
    final html = await renderFuniPage(
      funi.MaterialApp(
        title: 'app',
        locale: const funi.Locale('fr'),
        home: funi.DocumentHead(
          title: 'Page · funi',
          description: 'Une page.',
          canonical: Uri.parse('https://example.com/site/fr/'),
          alternates: {
            'en': Uri.parse('https://example.com/site/'),
            'fr': Uri.parse('https://example.com/site/fr/'),
            'x-default': Uri.parse('https://example.com/site/'),
          },
          robots: 'noindex',
          meta: const {'twitter:card': 'summary_large_image'},
          properties: const {'og:title': 'Page', 'og:locale': 'fr_FR'},
          jsonLd: const [
            {'@type': 'WebPage', 'name': 'a </script> b'},
          ],
          child: funi.Column(
            children: [
              const funi.Semantics(headingLevel: 1, child: funi.Text('Titre')),
              funi.Link(
                uri: Uri.parse('fr/'),
                builder: (context, followLink) => const funi.Text('Lien'),
              ),
            ],
          ),
        ),
      ),
      base: '/site/',
      scripts: ['main.client.dart.js'],
    );
    final head = html.substring(0, html.indexOf('</head>'));
    expect(html, contains('<html lang="fr">'));
    expect(head, contains('<base href="/site/"/>'));
    expect(head, contains('<meta name="viewport"'));
    // The title of the page, not the one of the app.
    expect('<title>'.allMatches(html), hasLength(1));
    expect(head, contains('<title>Page · funi</title>'));
    expect(head, contains('<meta name="description" content="Une page."/>'));
    expect(head, contains('<meta name="robots" content="noindex"/>'));
    expect(
      head,
      contains('<meta name="twitter:card" content="summary_large_image"/>'),
    );
    expect(
      head,
      contains('<link rel="canonical" href="https://example.com/site/fr/"/>'),
    );
    expect(
      head,
      contains(
        '<link rel="alternate" hreflang="x-default" '
        'href="https://example.com/site/"/>',
      ),
    );
    expect(head, contains('<meta property="og:locale" content="fr_FR"/>'));
    expect(head, contains(r'"name":"a <\/script> b"'));
    expect(head, contains('<script src="main.client.dart.js" defer'));
    final body = html.substring(html.indexOf('<body'));
    expect(body, contains('<h1 class="funi-box funi-heading"'));
    expect(body, contains('Titre'));
    expect(body, contains('href="fr/"'));
    expect(body, contains('Lien'));
  });
  testComponents('buttons: the label in the foreground, not the text color', (
    tester,
  ) async {
    // A text theme with colors (the festenao themes): the labels keep the
    // foreground of their button.
    final base = funi.ThemeData();
    final theme = funi.ThemeData(
      textTheme: base.textTheme.copyWith(
        labelLarge: base.textTheme.labelLarge.copyWith(
          color: const funi.Color(0xFF123456),
        ),
      ),
    );
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          theme: theme,
          home: funi.FilledButton(
            onPressed: () {},
            child: const funi.Text('Filled'),
          ),
        ),
      ),
    );
    final button = _dom(
      find
          .ancestor(
            of: find.text('Filled'),
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent && component.tag == 'button',
            ),
          )
          .first,
    );
    final css = button.styles!.properties;
    expect(css.containsKey('color'), isFalse);
    expect(css['--funi-fg'], colorCss(theme.colorScheme.onPrimary));
    expect(css['font-size'], '14px');
  });
  testComponents('buttons: a <button> of the resolved style and states', (
    tester,
  ) async {
    final taps = <String>[];
    final theme = funi.ThemeData(
      outlinedButtonTheme: funi.OutlinedButtonThemeData(
        style: funi.OutlinedButton.styleFrom(
          shape: funi.RoundedRectangleBorder(
            borderRadius: funi.BorderRadius.circular(6),
          ),
        ),
      ),
    );
    final scheme = theme.colorScheme;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          theme: theme,
          home: funi.Column(
            children: [
              funi.FilledButton(
                onPressed: () => taps.add('filled'),
                child: const funi.Text('Filled'),
              ),
              funi.OutlinedButton.icon(
                onPressed: () => taps.add('outlined'),
                style: funi.OutlinedButton.styleFrom(
                  foregroundColor: const funi.Color(0xFFAA0000),
                ),
                icon: const funi.Icon(funi.Icons.add),
                label: const funi.Text('Add'),
              ),
              funi.IconButton(
                onPressed: () => taps.add('icon'),
                tooltip: 'Remove',
                icon: const funi.Icon(funi.Icons.remove),
              ),
              const funi.TextButton(onPressed: null, child: funi.Text('Off')),
            ],
          ),
        ),
      ),
    );
    DomComponent button(String text) => _dom(
      find
          .ancestor(
            of: find.text(text),
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent && component.tag == 'button',
            ),
          )
          .first,
    );
    final filled = button('Filled');
    expect(filled.attributes, {'type': 'button'});
    expect(filled.classes, 'funi-button');
    final filledCss = filled.styles!.properties;
    expect(filledCss['--funi-bg'], colorCss(scheme.primary));
    expect(filledCss['--funi-fg'], colorCss(scheme.onPrimary));
    expect(filledCss['padding'], '0px 24px 0px 24px');
    expect(filledCss['min-height'], '40px');
    expect(filledCss['margin'], '4px 0px');
    expect(filledCss['border-radius'], '9999px');
    expect(filledCss['font-size'], '14px');
    // Hovered: elevation 1 and the 8% overlay of the foreground.
    expect(filledCss['--funi-shadow-hover'], elevationCss(1));
    expect(
      filledCss['--funi-overlay-hover'],
      colorCss(scheme.onPrimary.withValues(alpha: 0.08)),
    );
    expect(filledCss.containsKey('--funi-shadow'), isFalse);

    final outlined = button('Add');
    expect(outlined.classes, 'funi-button funi-button-icon');
    final outlinedCss = outlined.styles!.properties;
    // The widget's foreground, the theme's shape, the default side.
    expect(outlinedCss['--funi-fg'], '#aa0000');
    expect(outlinedCss['--funi-icon'], '#aa0000');
    expect(outlinedCss['border-radius'], '6px');
    expect(outlinedCss['--funi-side-width'], '1px');
    expect(outlinedCss['--funi-side'], colorCss(scheme.outline));
    expect(outlinedCss['--funi-side-focus'], colorCss(scheme.primary));
    expect(outlinedCss['padding'], '0px 24px 0px 16px');

    final icon = _dom(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?['aria-label'] == 'Remove',
      ),
    );
    expect(icon.attributes?['title'], 'Remove');
    expect(icon.styles!.properties['margin'], '4px 4px');
    expect(icon.styles!.properties['--funi-icon-size'], '24px');
    expect(
      icon.styles!.properties['--funi-fg'],
      colorCss(scheme.onSurfaceVariant),
    );

    final off = button('Off');
    expect(off.attributes, {'type': 'button', 'disabled': ''});
    expect(off.events, isNull);
    expect(
      off.styles!.properties['--funi-fg'],
      colorCss(scheme.onSurface.withValues(alpha: 0.38)),
    );
    expect(
      off.styles!.properties.keys.where((name) => name.endsWith('-hover')),
      isEmpty,
    );

    await tester.click(find.byComponentPredicate((c) => c == filled));
    await tester.click(find.byComponentPredicate((c) => c == outlined));
    await tester.click(find.byComponentPredicate((c) => c == icon));
    expect(taps, ['filled', 'outlined', 'icon']);
  });

  testComponents('inputs: a server rendered field, checkbox and switch', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.TextField(
                controller: funi.TextEditingController(text: 'Ada'),
                keyboardType: funi.TextInputType.emailAddress,
                textInputAction: funi.TextInputAction.next,
                autofillHints: const [funi.AutofillHints.email],
                decoration: const funi.InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                  border: funi.OutlineInputBorder(),
                ),
              ),
              const funi.TextField(
                maxLines: 3,
                decoration: funi.InputDecoration(
                  labelText: 'Message',
                  errorText: 'Required',
                ),
              ),
              funi.Checkbox(value: null, tristate: true, onChanged: (_) {}),
              const funi.Switch(value: false, onChanged: null),
            ],
          ),
        ),
      ),
    );
    DomComponent byTag(String tag) => _dom(
      find.byComponentPredicate(
        (component) => component is DomComponent && component.tag == tag,
      ),
    );
    final input = byTag('input');
    expect(input.attributes, containsPair('value', 'Ada'));
    expect(input.attributes, containsPair('type', 'email'));
    expect(input.attributes, containsPair('inputmode', 'email'));
    expect(input.attributes, containsPair('enterkeyhint', 'next'));
    expect(input.attributes, containsPair('autocomplete', 'email'));
    expect(input.attributes, containsPair('placeholder', 'you@example.com'));
    final field = _dom(
      find
          .ancestor(
            of: find.text('Email').first,
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent &&
                  (component.classes ?? '').startsWith('funi-field '),
            ),
          )
          .first,
    );
    expect(
      field.classes,
      'funi-field funi-field-outline funi-field-labeled funi-field-float '
      'funi-field-auto',
    );
    final textarea = byTag('textarea');
    expect(textarea.attributes, containsPair('rows', '3'));
    expect(textarea.attributes, containsPair('aria-invalid', 'true'));
    expect(textarea.styles?.properties['height'], '72px');
    expect(find.text('Required'), findsOneComponent);
    final checkbox = _dom(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?['role'] == 'checkbox',
      ),
    );
    expect(checkbox.attributes?['aria-checked'], 'mixed');
    final toggle = _dom(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?['role'] == 'switch',
      ),
    );
    expect(toggle.attributes, containsPair('disabled', ''));
    expect(toggle.attributes?['aria-checked'], 'false');
  });

  testComponents('a field follows its controller, without a browser', (
    tester,
  ) async {
    final controller = funi.TextEditingController(text: 'one');
    final notes = funi.TextEditingController();
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.TextField(controller: controller),
              funi.TextField(controller: notes, maxLines: 3),
              funi.TextButton(
                onPressed: controller.clear,
                child: const funi.Text('Clear'),
              ),
            ],
          ),
        ),
      ),
    );
    String? value() => _dom(find.tag('input')).attributes?['value'];
    expect(value(), 'one');

    // No element behind the field on the VM (a test, a server): its
    // markup says the text.
    controller.text = 'two';
    await tester.pump();
    expect(value(), 'two');
    notes.text = 'A note';
    await tester.pump();
    expect(find.text('A note'), findsOneComponent);

    await tester.click(
      find.ancestor(of: find.text('Clear'), matching: find.tag('button')),
    );
    await tester.pump();
    expect(value(), '');
  });

  testComponents('form controls: an autofill form, radios, tiles, chips and '
      'a select, without a browser', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.AutofillGroup(
            child: funi.Column(
              children: [
                const funi.TextField(
                  autofillHints: [
                    funi.AutofillHints.addressCity,
                    funi.AutofillHints.addressState,
                  ],
                ),
                const funi.AutofillGroup(child: funi.Text('nested')),
                funi.RadioGroup<int>(
                  groupValue: 2,
                  onChanged: (_) {},
                  child: const funi.Column(
                    children: [
                      funi.Radio<int>(value: 1),
                      funi.RadioListTile<int>(
                        value: 2,
                        title: funi.Text('Two'),
                      ),
                    ],
                  ),
                ),
                funi.CheckboxListTile(
                  value: true,
                  onChanged: (_) {},
                  title: const funi.Text('Check'),
                ),
                const funi.SwitchListTile(
                  value: false,
                  onChanged: null,
                  title: funi.Text('Switch'),
                ),
                funi.FilterChip(
                  label: const funi.Text('Chip'),
                  selected: true,
                  onSelected: (_) {},
                ),
                funi.DropdownButtonFormField<String>(
                  initialValue: 'fr',
                  decoration: const funi.InputDecoration(labelText: 'Country'),
                  items: const [
                    funi.DropdownMenuItem(
                      value: 'be',
                      child: funi.Text('Belgium'),
                    ),
                    funi.DropdownMenuItem(
                      value: 'fr',
                      child: funi.Text('France'),
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    List<DomComponent> where(bool Function(DomComponent component) test) => [
      for (final element
          in find
              .byComponentPredicate(
                (component) => component is DomComponent && test(component),
              )
              .evaluate())
        element.component as DomComponent,
    ];
    List<DomComponent> byTag(String tag) =>
        where((component) => component.tag == tag);
    List<DomComponent> byRole(String role) =>
        where((component) => component.attributes?['role'] == role);

    // One form (the group in it is a box), which a browser never submits.
    final form = byTag('form').single;
    expect(form.attributes, containsPair('novalidate', ''));
    expect(form.attributes, containsPair('onsubmit', 'return false'));
    // The html token of the first hint of a field, its name too.
    final input = byTag('input').single;
    expect(input.attributes, containsPair('autocomplete', 'address-level2'));
    expect(input.attributes, containsPair('name', 'address-level2'));

    expect(byRole('radiogroup'), hasLength(1));
    final radios = byRole('radio');
    expect(
      [for (final radio in radios) radio.tag],
      ['button', 'div'],
      reason: 'a radio button, a radio tile',
    );
    expect(
      [for (final radio in radios) radio.attributes?['aria-checked']],
      ['false', 'true'],
    );
    // Tab stops on the selected one.
    expect(
      [for (final radio in radios) radio.attributes?['tabindex']],
      ['-1', '0'],
    );
    final check = byRole('checkbox').single;
    expect(check.tag, 'div');
    expect(check.classes, contains('funi-list-tile'));
    expect(check.attributes, containsPair('aria-checked', 'true'));
    final toggle = byRole('switch').single;
    expect(toggle.attributes, containsPair('aria-checked', 'false'));
    expect(toggle.attributes, containsPair('aria-disabled', 'true'));
    expect(toggle.attributes?['tabindex'], isNull);
    // The control in a tile is its look: no button in a button.
    expect(
      where(
        (component) => (component.classes ?? '').contains('funi-toggle-tile'),
      ).map((component) => component.tag),
      ['span', 'span', 'span'],
    );

    final chip = where(
      (component) => (component.classes ?? '').startsWith('funi-chip '),
    ).single;
    expect(chip.tag, 'button');
    expect(chip.attributes, containsPair('aria-pressed', 'true'));

    // The select: the selected option says the value in the html.
    final select = byTag('select').single;
    final label = byTag('label').single;
    expect(label.attributes?['for'], select.attributes?['id']);
    final options = byTag('option');
    expect(
      [for (final option in options) option.attributes?['value']],
      ['', '0', '1'],
    );
    expect(
      [for (final option in options) option.attributes?['selected']],
      [null, null, ''],
    );
    expect(find.text('France'), findsNComponents(2));
    expect(find.text('Belgium'), findsOneComponent);
  });

  testComponents('LayoutBuilder on the VM: the window\'s width, no height', (
    tester,
  ) async {
    /// What a LayoutBuilder gets: its max width (rounded, `inf` when
    /// infinite) and whether its height is bounded.
    funi.Widget probe(String label) => funi.LayoutBuilder(
      builder: (context, constraints) => funi.Text(
        '$label '
        '${constraints.hasBoundedWidth ? constraints.maxWidth.round() : 'inf'} '
        '${constraints.hasBoundedHeight ? 'bounded' : 'free'}',
        // Small: Flutter's text without a Scaffold is 48px.
        style: const funi.TextStyle(fontSize: 8),
      ),
    );
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.SizedBox(width: 400, child: probe('sized')),
              funi.Row(children: [probe('row')]),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    // No page to measure (a server): the width of the window, 800 by
    // default, even in a box 400 wide. A child of a row: infinite, as
    // in Flutter.
    expect(find.text('sized 800 free'), findsOneComponent);
    expect(find.text('row inf free'), findsOneComponent);
    Finder layout(String classes) => find.byComponentPredicate(
      (component) => component is DomComponent && component.classes == classes,
    );
    expect(layout('funi-box funi-fill-w funi-layout'), findsOneComponent);
    expect(layout('funi-box funi-layout'), findsOneComponent);
  });

  testComponents('ResponsiveRow: css flex-wrap, a flex per child', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.ResponsiveRow(
            spacing: 16,
            runSpacing: 8,
            children: [
              funi.ResponsiveRowChild(minWidth: 280, child: funi.Text('a')),
              funi.ResponsiveRowChild(
                minWidth: 400,
                flex: 2,
                child: funi.Text('b'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final row = _dom(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.classes == 'funi-responsive-row',
      ),
    );
    expect(row.styles!.properties, {'column-gap': '16px', 'row-gap': '8px'});
    final cells = find
        .byComponentPredicate(
          (component) =>
              component is DomComponent &&
              component.classes == 'funi-box funi-responsive-row-cell',
        )
        .evaluate()
        .map(
          (element) => (element.component as DomComponent).styles!.properties,
        )
        .toList();
    expect(cells, [
      {'flex': '1 1 280px'},
      {'flex': '2 1 400px'},
    ]);
  });

  testComponents('ResponsiveGrid: a css grid of auto-fill columns', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.ResponsiveGrid(
            minItemWidth: 300,
            spacing: 16,
            runSpacing: 8,
            children: [funi.Text('a'), funi.Text('b')],
          ),
        ),
      ),
    );
    await tester.pump();
    final grid = _dom(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent && component.classes == 'funi-grid',
      ),
    );
    expect(grid.styles!.properties, {
      'grid-template-columns':
          'repeat(auto-fill, minmax(min(100%, 300px), 1fr))',
      'column-gap': '16px',
      'row-gap': '8px',
    });
    expect(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.classes == 'funi-box funi-grid-cell',
      ),
      findsNComponents(2),
    );
  });
  testComponents('SingleChildScrollView: horizontal; the icons as svg', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.SingleChildScrollView(child: funi.Text('down')),
              funi.SingleChildScrollView(
                scrollDirection: funi.Axis.horizontal,
                child: funi.Text('across'),
              ),
              funi.Icon(funi.Icons.share),
            ],
          ),
        ),
      ),
    );
    String classesAbove(String text) => _dom(
      find
          .ancestor(
            of: find.text(text),
            matching: find.byComponentPredicate(
              (component) =>
                  component is DomComponent &&
                  (component.classes ?? '').contains('funi-scroll'),
            ),
          )
          .first,
    ).classes!;
    expect(classesAbove('down'), 'funi-scroll');
    expect(classesAbove('across'), 'funi-scroll funi-scroll-x');
    // An icon of the list is drawn with its path, not its name as text.
    expect(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.tag == 'path' &&
            component.attributes?['d'] == iconSvgPaths['share'],
      ),
      findsOneComponent,
    );
    for (final icon in const [
      funi.Icons.share,
      funi.Icons.chat_bubble_outline,
      funi.Icons.star,
      funi.Icons.event,
      funi.Icons.question_mark,
      funi.Icons.edit,
      funi.Icons.verified,
      funi.Icons.how_to_vote,
    ]) {
      expect(iconSvgPaths[icon.name], isNotNull, reason: icon.name);
    }
  });
}

DomComponent _dom(Finder finder) =>
    finder.evaluate().first.component as DomComponent;
