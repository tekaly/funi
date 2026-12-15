import 'dart:async';
import 'dart:io' show File;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show FlutterError, TargetPlatform;
import 'package:flutter/gestures.dart' show GestureRecognizer;
import 'package:flutter/services.dart' as sv;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_web.dart' as funi;
import 'package:funi_ui/link.dart' as funi;
import 'package:funi_ui/responsive.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:funi_ui_flutter/src/values.dart' show flutterImageProvider;
import 'package:material_ui/material_ui.dart' as m;
import 'package:url_launcher/link.dart' as ul;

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
  void reassemble() {
    super.reassemble();
    _log.add('reassemble ${widget.label}');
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
  funi.Widget build(funi.BuildContext context) =>
      funi.Text('primary ${funi.Theme.of(context).colorScheme.primary}');
}

/// A parent whose state the test drives.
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

/// The mounted parent state.
late _ParentState _parent;

/// The messages of the localization tests, as gen-l10n's.
class _Messages {
  const _Messages(this.hello);

  final String hello;

  static _Messages of(funi.BuildContext context) =>
      funi.Localizations.of<_Messages>(context, _Messages)!;
}

class _MessagesDelegate extends funi.LocalizationsDelegate<_Messages> {
  const _MessagesDelegate({this.later = false});

  /// Loaded after a while (a file to read), else at once.
  final bool later;

  @override
  bool isSupported(funi.Locale locale) =>
      const ['fr', 'en'].contains(locale.languageCode);

  @override
  Future<_Messages> load(funi.Locale locale) {
    final messages = _Messages(
      locale.languageCode == 'fr' ? 'Bonjour' : 'Hello',
    );
    return later
        ? Future.delayed(const Duration(milliseconds: 10), () => messages)
        : funi.SynchronousFuture(messages);
  }

  @override
  bool shouldReload(_MessagesDelegate old) => false;
}

/// Its message, its locale and the primary color of its theme.
class _Hello extends funi.StatelessWidget {
  const _Hello();

  @override
  funi.Widget build(funi.BuildContext context) {
    final locale = funi.Localizations.localeOf(context);
    final primary = funi.Theme.of(context).colorScheme.primary;
    return funi.Text(
      '${_Messages.of(context).hello} $locale '
      '#${primary.toARGB32().toRadixString(16)}',
    );
  }
}

class _Tokens extends funi.ThemeExtension<_Tokens> {
  const _Tokens(this.name);

  final String name;

  @override
  _Tokens copyWith({String? name}) => _Tokens(name ?? this.name);

  @override
  _Tokens lerp(_Tokens? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// `<theme brightness> <platform brightness> <tokens>`.
class _ThemeProbe extends funi.StatelessWidget {
  const _ThemeProbe();

  @override
  funi.Widget build(funi.BuildContext context) {
    final theme = funi.Theme.of(context);
    return funi.Text(
      '${theme.brightness.name} '
      '${funi.MediaQuery.platformBrightnessOf(context).name} '
      '${theme.extension<_Tokens>()?.name}',
    );
  }
}

/// Whether less motion is asked, as a text.
class _MotionProbe extends funi.StatelessWidget {
  const _MotionProbe();

  @override
  funi.Widget build(funi.BuildContext context) => funi.Text(
    'less motion ${funi.MediaQuery.disableAnimationsOf(context)} '
    '${funi.MediaQuery.maybeDisableAnimationsOf(context)}',
  );
}

/// A router showing one screen, at every url.
class _OneScreenDelegate extends funi.RouterDelegate<Object>
    with funi.ChangeNotifier {
  _OneScreenDelegate(this.screen);

  final funi.Widget screen;

  @override
  Object? get currentConfiguration => null;

  @override
  Future<void> setNewRoutePath(Object configuration) =>
      funi.SynchronousFuture<void>(null);

  @override
  Future<bool> popRoute() => funi.SynchronousFuture(false);

  @override
  funi.Widget build(funi.BuildContext context) => screen;
}

void main() {
  setUp(_log.clear);

  test('ColorScheme.fromSeed matches Flutter', () {
    for (final brightness in funi.Brightness.values) {
      for (final seed in [
        funi.Colors.deepPurple,
        funi.Colors.teal,
        const funi.Color(0xFF6750A4),
      ]) {
        final scheme = funi.ColorScheme.fromSeed(
          seedColor: seed,
          brightness: brightness,
        );
        final native = m.ColorScheme.fromSeed(
          seedColor: m.Color(seed.toARGB32()),
          brightness: brightness == funi.Brightness.dark
              ? m.Brightness.dark
              : m.Brightness.light,
        );
        void same(String role, funi.Color color, m.Color nativeColor) => expect(
          color.toARGB32(),
          nativeColor.toARGB32(),
          reason: '$role $seed $brightness',
        );
        same('primary', scheme.primary, native.primary);
        same('onPrimary', scheme.onPrimary, native.onPrimary);
        same(
          'primaryContainer',
          scheme.primaryContainer,
          native.primaryContainer,
        );
        same(
          'onPrimaryContainer',
          scheme.onPrimaryContainer,
          native.onPrimaryContainer,
        );
        same('surface', scheme.surface, native.surface);
        same('onSurface', scheme.onSurface, native.onSurface);
        same('inversePrimary', scheme.inversePrimary, native.inversePrimary);
      }
    }
  });

  testWidgets('state kept on rebuild, replaced on type change', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(const _Parent()));
    expect(_log, ['init a']);
    expect(find.text('a 0'), findsOneWidget);

    await tester.tap(find.byType(m.FloatingActionButton));
    await tester.pump();
    expect(find.text('a 1'), findsOneWidget);

    // Same type: the state is kept and updated.
    _parent.change(() => _parent.label = 'b');
    await tester.pump();
    expect(find.text('b 1'), findsOneWidget);
    expect(_log, ['init a', 'update a>b']);

    // Another type: a new state.
    _parent.change(() => _parent.other = true);
    await tester.pump();
    expect(find.text('other'), findsOneWidget);
    expect(_log, ['init a', 'update a>b', 'dispose b', 'init other']);
  });

  testWidgets('Theme.of rebuilds on theme change', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(const _Parent()));
    final purple = funi.ColorScheme.fromSeed(
      seedColor: funi.Colors.deepPurple,
    ).primary;
    final teal = funi.ColorScheme.fromSeed(seedColor: funi.Colors.teal).primary;
    expect(find.text('primary $purple'), findsOneWidget);

    _parent.change(() => _parent.seed = funi.Colors.teal);
    await tester.pump();
    expect(find.text('primary $teal'), findsOneWidget);
    // The native theme follows (the FAB background).
    final fabContext = tester.element(find.byType(m.FloatingActionButton));
    expect(
      m.Theme.of(fabContext).colorScheme.primary,
      m.Color(teal.toARGB32()),
    );
  });

  testWidgets('a hot reload keeps the funi states', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(const _Parent()));
    await tester.tap(find.byType(m.FloatingActionButton));
    await tester.pump();
    expect(find.text('a 1'), findsOneWidget);

    // What a hot reload does after swapping the code: rebuild everything.
    // Its future waits for the frame the pump below draws.
    unawaited(tester.binding.reassembleApplication());
    await tester.pump();
    expect(find.text('a 1'), findsOneWidget);
    // The same state: reassembled, then updated by the rebuilt parent.
    expect(_log, ['init a', 'reassemble a', 'update a>a']);
  });

  testWidgets('an enabled ink well is a button of its own', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Scaffold(
            body: funi.ListView(
              children: [
                funi.Card(
                  child: funi.Column(
                    children: [
                      const funi.Text('title'),
                      funi.InkWell(
                        onTap: () => taps++,
                        child: const funi.Text('read'),
                      ),
                      const funi.InkWell(child: funi.Text('disabled')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('read')),
      isSemantics(label: 'read', isButton: true, hasTapAction: true),
    );
    // Not merged with the button.
    expect(
      tester.getSemantics(find.text('title')),
      isNot(isSemantics(isButton: true)),
    );
    expect(
      tester.getSemantics(find.text('disabled')),
      isNot(isSemantics(isButton: true)),
    );
    await tester.tap(find.text('read'));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('the inspector names the hosts after the funi widgets', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(const _Parent()));
    expect(
      find.byWidgetPredicate((widget) => widget.toStringShort() == '_Child'),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget.toStringShort() == '_ThemeReader',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a rich text: styled spans, a link with a native recognizer', (
    tester,
  ) async {
    var taps = 0;
    final link = funi.TapGestureRecognizer()..onTap = () => taps++;
    addTearDown(link.dispose);
    Future<void> pump(funi.TapGestureRecognizer recognizer) =>
        tester.pumpWidget(
          funiUiFlutter.widget(
            funi.MaterialApp(
              home: funi.Scaffold(
                body: funi.Text.rich(
                  funi.TextSpan(
                    text: 'Read ',
                    children: [
                      const funi.TextSpan(
                        text: 'the',
                        style: funi.TextStyle(
                          fontWeight: funi.FontWeight.bold,
                          fontStyle: funi.FontStyle.italic,
                        ),
                      ),
                      const funi.TextSpan(text: ' '),
                      funi.TextSpan(
                        text: 'white paper',
                        recognizer: recognizer,
                        style: const funi.TextStyle(
                          decoration: funi.TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 2,
                ),
              ),
            ),
          ),
        );
    await pump(link);
    final paragraph = find.text('Read the white paper', findRichText: true);
    expect(paragraph, findsOneWidget);
    final spans = <m.TextSpan>[];
    tester.widget<m.RichText>(paragraph).text.visitChildren((span) {
      spans.add(span as m.TextSpan);
      return true;
    });
    final bold = spans.singleWhere((span) => span.text == 'the');
    expect(bold.style?.fontWeight, m.FontWeight.w700);
    expect(bold.style?.fontStyle, m.FontStyle.italic);
    final linkSpan = spans.singleWhere((span) => span.text == 'white paper');
    expect(linkSpan.style?.decoration, m.TextDecoration.underline);
    final native = linkSpan.recognizer;
    expect(native, isNotNull);

    final handle = tester.ensureSemantics();
    expect(
      find.semantics.byLabel('white paper').evaluate().single,
      isSemantics(isLink: true, hasTapAction: true),
    );
    handle.dispose();

    await tester.tapOnText(find.textRange.ofSubstring('white paper'));
    expect(taps, 1);
    await tester.tapOnText(find.textRange.ofSubstring('Read'));
    expect(taps, 1);

    // The same funi recognizer keeps its native one, a new one gets its own.
    await pump(link);
    GestureRecognizer? nativeOf() {
      GestureRecognizer? found;
      tester.widget<m.RichText>(paragraph).text.visitChildren((span) {
        if (span is m.TextSpan && span.text == 'white paper') {
          found = span.recognizer;
        }
        return true;
      });
      return found;
    }

    expect(nativeOf(), same(native));
    final other = funi.TapGestureRecognizer()..onTap = () => taps += 10;
    addTearDown(other.dispose);
    await pump(other);
    expect(nativeOf(), isNot(same(native)));
    await tester.tapOnText(find.textRange.ofSubstring('white paper'));
    expect(taps, 11);
  });

  testWidgets(
    'a list tile is a Flutter ListTile, standard density on the desktop too',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        funiUiFlutter.widget(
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
      final tiles = find.byType(m.ListTile);
      expect(tiles, findsNWidgets(4));
      // Material 3 heights (a compact desktop density would remove 8).
      expect(tester.getSize(tiles.at(0)).height, 56);
      expect(tester.getSize(tiles.at(1)).height, 72);
      expect(tester.getSize(tiles.at(2)).height, 88);

      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('one')),
        isSemantics(label: 'one', isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('two')),
        isNot(isSemantics(isButton: true)),
      );
      expect(
        tester.getSemantics(find.text('off')),
        isSemantics(
          label: 'off',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();

      await tester.tap(find.text('one'));
      await tester.tap(find.text('off'), warnIfMissed: false);
      expect(taps, 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );
  testWidgets('Image.asset: a native asset image', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.Center(
          child: funi.Image.asset(
            'assets/logo.webp',
            package: 'pkg',
            width: 10,
            height: 10,
          ),
        ),
      ),
    );
    final image = tester.widget<m.Image>(find.byType(m.Image)).image;
    expect(image, isA<m.AssetImage>());
    expect((image as m.AssetImage).keyName, 'packages/pkg/assets/logo.webp');
  });

  test('Image.network: an html <img> on the web when it cannot be fetched', () {
    // A host of another origin without a CORS header: the bytes cannot
    // be fetched, the image still shows (as in the html renderer).
    final image = flutterImageProvider(
      const funi.NetworkImage('https://example.com/banner.webp'),
    );
    expect(image, isA<m.NetworkImage>());
    image as m.NetworkImage;
    expect(image.url, 'https://example.com/banner.webp');
    expect(image.webHtmlElementStrategy, m.WebHtmlElementStrategy.fallback);
  });

  test('Image.memory: a Flutter memory image of the same bytes', () {
    final bytes = Uint8List.fromList([1, 2, 3]);
    final image = flutterImageProvider(funi.MemoryImage(bytes));
    expect(image, isA<m.MemoryImage>());
    expect((image as m.MemoryImage).bytes, same(bytes));
    // Equal for the same bytes only (the image cache key).
    expect(funi.MemoryImage(bytes), funi.MemoryImage(bytes));
    expect(
      funi.MemoryImage(bytes),
      isNot(funi.MemoryImage(Uint8List.fromList([1, 2, 3]))),
    );
  });

  testWidgets('ListView.builder: lazy, items in a funi context', (
    tester,
  ) async {
    tester.view.physicalSize = const m.Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final built = <int>{};
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Scaffold(
            body: funi.ListView.builder(
              itemCount: 1000,
              itemBuilder: (context, index) {
                built.add(index);
                return funi.SizedBox(
                  height: 50,
                  child: funi.Text(
                    'item $index',
                    style: funi.TextStyle(
                      color: funi.Theme.of(context).colorScheme.primary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    // 600px of items and Flutter's cache (250px on stable: 17 of 1000;
    // more on beta, 22 on 2026-12-13): a few, not the 1000.
    expect(built.length, lessThan(50));
    expect(find.text('item 0'), findsOneWidget);
    expect(find.text('item 500'), findsNothing);
    await tester.scrollUntilVisible(find.text('item 500'), 500);
    expect(find.text('item 500'), findsOneWidget);
    // Far above: disposed.
    expect(find.text('item 0'), findsNothing);

    // An open list ends where the builder returns null (a key: a new
    // list, not the one scrolled to item 500).
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Scaffold(
            body: funi.ListView.builder(
              key: const funi.ValueKey('open'),
              itemBuilder: (context, index) =>
                  index < 3 ? funi.Text('end $index') : null,
            ),
          ),
        ),
      ),
    );
    expect(find.text('end 2'), findsOneWidget);
    expect(find.textContaining('end '), findsNWidgets(3));
  });

  testWidgets('MaterialApp: the locale of the device, the messages', (
    tester,
  ) async {
    funi.Widget app({funi.Locale? locale}) => funi.MaterialApp(
      locale: locale,
      supportedLocales: const [funi.Locale('fr'), funi.Locale('en')],
      localizationsDelegates: const [
        _MessagesDelegate(),
        funi.GlobalMaterialLocalizations.delegate,
      ],
      home: const _Hello(),
    );
    // The test device is en_US.
    await tester.pumpWidget(funiUiFlutter.widget(app()));
    expect(find.textContaining('Hello en '), findsOneWidget);
    await tester.pumpWidget(
      funiUiFlutter.widget(app(locale: const funi.Locale('fr'))),
    );
    expect(find.textContaining('Bonjour fr '), findsOneWidget);
    // Material's own strings: material_ui's, in French.
    final element = tester.element(find.textContaining('Bonjour'));
    expect(m.MaterialLocalizations.of(element).cancelButtonLabel, 'Annuler');
  });

  testWidgets('messages loaded later: built once loaded', (tester) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const funi.MaterialApp(
          supportedLocales: [funi.Locale('fr')],
          localizationsDelegates: [_MessagesDelegate(later: true)],
          home: _Hello(),
        ),
      ),
    );
    expect(find.textContaining('Bonjour'), findsNothing);
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.textContaining('Bonjour fr '), findsOneWidget);
  });

  testWidgets('FuniWidget: in a Flutter app, its theme and its locale', (
    tester,
  ) async {
    final theme = m.ThemeData(
      colorScheme: m.ColorScheme.fromSeed(seedColor: const m.Color(0xFF00897B)),
    );
    final primary = theme.colorScheme.primary.toARGB32().toRadixString(16);
    await tester.pumpWidget(
      m.MaterialApp(
        theme: theme,
        locale: const m.Locale('fr'),
        supportedLocales: const [m.Locale('fr'), m.Locale('en')],
        localizationsDelegates: m.GlobalMaterialLocalizations.delegates,
        home: const m.Scaffold(
          body: m.Column(
            children: [
              m.Text('native'),
              FuniWidget(
                _Hello(),
                localizationsDelegates: [_MessagesDelegate()],
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('native'), findsOneWidget);
    expect(find.text('Bonjour fr #$primary'), findsOneWidget);
    // The type scale too: the one of Theme.of (a ThemeData has no font
    // sizes of its own, Theme.of adds those of the locale).
    final hostTheme = m.Theme.of(tester.element(find.text('native')));
    final funiTheme = funiThemeData(hostTheme);
    expect(hostTheme.textTheme.bodyMedium!.fontSize, 14);
    expect(funiTheme.textTheme.bodyMedium.fontSize, 14);
    expect(
      funiTheme.textTheme.bodyMedium.color!.toARGB32(),
      hostTheme.textTheme.bodyMedium!.color!.toARGB32(),
    );
    expect(
      funiTheme.colorScheme.surface.toARGB32(),
      theme.colorScheme.surface.toARGB32(),
    );
  });

  testWidgets('theme mode: the platform brightness, a switch, extensions', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = m.Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final mode = funi.ValueNotifier(funi.ThemeMode.system);
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.ListenableBuilder(
          listenable: mode,
          builder: (context, child) => funi.MaterialApp(
            theme: funi.ThemeData(extensions: const [_Tokens('light')]),
            darkTheme: funi.ThemeData(
              brightness: funi.Brightness.dark,
              extensions: const [_Tokens('dark')],
            ),
            themeMode: mode.value,
            home: child,
          ),
          child: const _ThemeProbe(),
        ),
      ),
    );
    expect(find.text('dark dark dark'), findsOneWidget);
    m.Brightness native() =>
        m.Theme.of(tester.element(find.byType(m.Text))).brightness;
    expect(native(), m.Brightness.dark);
    mode.value = funi.ThemeMode.light;
    await tester.pumpAndSettle();
    expect(find.text('light dark light'), findsOneWidget);
    expect(native(), m.Brightness.light);
    // The platform turns light: system follows it.
    mode.value = funi.ThemeMode.system;
    tester.platformDispatcher.platformBrightnessTestValue = m.Brightness.light;
    await tester.pumpAndSettle();
    expect(find.text('light light light'), findsOneWidget);
  });

  testWidgets('FuniWidget: the platform brightness of the Flutter app', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = m.Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      m.MaterialApp(
        darkTheme: m.ThemeData(brightness: m.Brightness.dark),
        home: const m.Scaffold(body: FuniWidget(_ThemeProbe())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('dark dark null'), findsOneWidget);
  });

  testWidgets('less motion asked by the system: read, followed', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      funiUiFlutter.widget(const funi.MaterialApp(home: _MotionProbe())),
    );
    expect(find.text('less motion false false'), findsOneWidget);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pumpAndSettle();
    expect(find.text('less motion true true'), findsOneWidget);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pumpAndSettle();
    expect(find.text('less motion false false'), findsOneWidget);
  });

  testWidgets('FuniWidget: less motion of the Flutter app', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      const m.MaterialApp(home: m.Scaffold(body: FuniWidget(_MotionProbe()))),
    );
    await tester.pumpAndSettle();
    expect(find.text('less motion true true'), findsOneWidget);
  });

  testWidgets('Semantics: an image, a live region; ExcludeSemantics', (
    tester,
  ) async {
    const picture = funi.ValueKey('picture');
    const status = funi.ValueKey('status');
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const funi.MaterialApp(
          home: funi.Column(
            children: [
              // A picture made of widgets: one image, what is inside is
              // not read.
              funi.Semantics(
                key: picture,
                label: 'A shared folder',
                image: true,
                child: funi.ExcludeSemantics(child: funi.Text('drawn')),
              ),
              funi.Semantics(
                key: status,
                liveRegion: true,
                child: funi.Text('step one'),
              ),
              funi.ExcludeSemantics(excluding: false, child: funi.Text('kept')),
            ],
          ),
        ),
      ),
    );
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byKey(const m.ValueKey<funi.Key>(picture))),
      matchesSemantics(label: 'A shared folder', isImage: true),
    );
    expect(find.text('drawn'), findsOneWidget);
    expect(find.bySemanticsLabel('drawn'), findsNothing);
    expect(
      tester.getSemantics(find.byKey(const m.ValueKey<funi.Key>(status))),
      matchesSemantics(label: 'step one', isLiveRegion: true),
    );
    expect(find.bySemanticsLabel('kept'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Semantics: a container is a node of its own', (tester) async {
    const picture = funi.ValueKey('picture');
    const status = funi.ValueKey('status');
    funi.Widget app({required bool container}) => funi.MaterialApp(
      // A box of shortcuts is a node that takes what it can of its child.
      home: funi.CallbackShortcuts(
        bindings: const {},
        child: funi.Column(
          children: [
            funi.Semantics(
              key: picture,
              container: container,
              label: 'A shared folder',
              image: true,
              child: const funi.ExcludeSemantics(child: funi.Text('drawn')),
            ),
            funi.Semantics(
              key: status,
              container: container,
              liveRegion: true,
              child: const funi.Text('step one'),
            ),
          ],
        ),
      ),
    );
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(funiUiFlutter.widget(app(container: true)));
    expect(
      tester.getSemantics(find.byKey(const m.ValueKey<funi.Key>(picture))),
      matchesSemantics(label: 'A shared folder', isImage: true),
    );
    expect(
      tester.getSemantics(find.byKey(const m.ValueKey<funi.Key>(status))),
      matchesSemantics(label: 'step one', isLiveRegion: true),
    );
    // Without: Flutter makes one node of the two, an image that is a live
    // region, with both texts (a browser keeps two elements).
    await tester.pumpWidget(funiUiFlutter.widget(app(container: false)));
    expect(
      tester.getSemantics(find.byKey(const m.ValueKey<funi.Key>(picture))),
      matchesSemantics(
        label: 'A shared folder\nstep one',
        isImage: true,
        isLiveRegion: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('MaterialApp.router: an overlay for the tooltips', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp.router(
          routerDelegate: _OneScreenDelegate(
            funi.Scaffold(
              body: const funi.Text('screen'),
              floatingActionButton: funi.FloatingActionButton(
                tooltip: 'Add',
                onPressed: () => taps++,
                child: const funi.Icon(funi.Icons.add),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.longPress(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    // The tooltip, in the overlay.
    expect(find.text('Add'), findsOneWidget);
    await tester.tap(find.byTooltip('Add'));
    expect(taps, 1);
  });

  testWidgets('loadFonts: a missing file reported once, then done', (
    tester,
  ) async {
    final errors = <Object>[];
    await tester.runAsync(() async {
      final previous = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      try {
        const missing = [funi.FontAsset('Missing', 'fonts/missing.ttf')];
        await funiUiFlutter.loadFonts(missing);
        // Not loaded again.
        await funiUiFlutter.loadFonts(missing);
      } finally {
        FlutterError.onError = previous;
      }
    });
    expect(errors, hasLength(1));
  });

  testWidgets('a dropdown menu: its labels measured again in a font loaded', (
    tester,
  ) async {
    // A family of its own, unknown at first: the test font, 14 a glyph.
    const family = 'FuniLateDropdown';
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          theme: funi.ThemeData(fontFamily: family),
          home: const funi.Scaffold(
            body: funi.Column(
              crossAxisAlignment: funi.CrossAxisAlignment.start,
              children: [
                funi.DropdownMenu<String>(
                  initialSelection: 's',
                  dropdownMenuEntries: [
                    funi.DropdownMenuEntry(value: 's', label: 'Small'),
                    funi.DropdownMenuEntry(value: 'xl', label: 'Extra large'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final menu = find.byWidgetPredicate((widget) => widget is m.DropdownMenu);
    // 'Extra large' (11 glyphs and their spacing), 28 of padding, the
    // arrow and the start (72).
    expect(tester.getSize(menu).width, closeTo(255.1, 0.05));
    // Then the family arrives (Poppins Medium, the demo font, from its
    // file): the menu follows, as wide as when the font was there first.
    await tester.runAsync(() async {
      final bytes = File(
        '../example/funi_demo_fonts/lib/fonts/poppins/Poppins-Medium.ttf',
      ).readAsBytesSync();
      final loader = sv.FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    });
    await tester.pumpAndSettle();
    expect(tester.getSize(menu).width, closeTo(175.8, 0.05));
    // Its selection kept.
    expect(find.text('Small'), findsWidgets);
  });

  test('seed schemes: every variant, every role as Flutter', () {
    for (final variant in funi.DynamicSchemeVariant.values) {
      for (final brightness in funi.Brightness.values) {
        final scheme = funi.ColorScheme.fromSeed(
          seedColor: const funi.Color(0xFF1565C0),
          brightness: brightness,
          dynamicSchemeVariant: variant,
        );
        final native = m.ColorScheme.fromSeed(
          seedColor: const m.Color(0xFF1565C0),
          brightness: m.Brightness.values.byName(brightness.name),
          dynamicSchemeVariant: m.DynamicSchemeVariant.values.byName(
            variant.name,
          ),
        );
        // The roles funi has, through the theme the Flutter renderer
        // builds (funiThemeData of a native theme reads them back).
        final back = funiThemeData(m.ThemeData(colorScheme: native));
        expect(
          back.colorScheme.roles,
          scheme.roles,
          reason: '${variant.name} ${brightness.name}',
        );
      }
    }
  });

  testWidgets('component themes, icons, family: the native theme', (
    tester,
  ) async {
    const paper = funi.Color(0xFFF3F4F6);
    const line = funi.Color(0xFFE2E4E9);
    const shape = funi.RoundedRectangleBorder(
      borderRadius: funi.BorderRadius.all(funi.Radius.circular(16)),
      side: funi.BorderSide(color: line),
    );
    final theme = funi.ThemeData(
      colorScheme: funi.ColorScheme.fromSeed(
        seedColor: const funi.Color(0xFF3157D5),
      ),
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: paper,
      canvasColor: paper,
      iconTheme: const funi.IconThemeData(size: 22),
      appBarTheme: const funi.AppBarThemeData(
        backgroundColor: paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: const funi.CardThemeData(
        elevation: 0,
        margin: funi.EdgeInsets.zero,
        shape: shape,
      ),
      listTileTheme: const funi.ListTileThemeData(
        minVerticalPadding: 10,
        contentPadding: funi.EdgeInsets.symmetric(horizontal: 16),
      ),
      dividerTheme: const funi.DividerThemeData(color: line, space: 1),
      floatingActionButtonTheme: const funi.FloatingActionButtonThemeData(
        elevation: 2,
        shape: shape,
      ),
    );
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          theme: theme,
          home: const funi.Scaffold(body: funi.Text('themed')),
        ),
      ),
    );
    final native = m.Theme.of(tester.element(find.text('themed')));
    expect(native.scaffoldBackgroundColor, const m.Color(0xFFF3F4F6));
    expect(native.canvasColor, const m.Color(0xFFF3F4F6));
    expect(native.textTheme.bodyMedium?.fontFamily, 'Poppins');
    expect(native.primaryTextTheme.bodyMedium?.fontFamily, 'Poppins');
    // The size of the theme, the color of the brightness (not black87 in
    // dark).
    expect(native.iconTheme.size, 22);
    expect(native.iconTheme.color, const m.Color(0xDD000000));
    expect(native.appBarTheme.backgroundColor, const m.Color(0xFFF3F4F6));
    expect(native.appBarTheme.scrolledUnderElevation, 0);
    expect(native.cardTheme.margin, m.EdgeInsets.zero);
    final cardShape = native.cardTheme.shape! as m.RoundedRectangleBorder;
    expect(cardShape.borderRadius, m.BorderRadius.circular(16));
    expect(cardShape.side.color, const m.Color(0xFFE2E4E9));
    expect(native.listTileTheme.minVerticalPadding, 10);
    expect(
      native.listTileTheme.contentPadding,
      const m.EdgeInsets.symmetric(horizontal: 16),
    );
    expect(native.dividerTheme.space, 1);
    expect(native.floatingActionButtonTheme.elevation, 2);
    // And back: funi reads the same theme.
    final back = funiThemeData(native);
    expect(back.scaffoldBackgroundColor, paper);
    expect(back.cardTheme, theme.cardTheme);
    expect(back.listTileTheme.minVerticalPadding, 10);
    expect(back.dividerTheme.color, line);
    expect(back.floatingActionButtonTheme.shape, shape);
  });

  testWidgets('a theme without icon theme: Flutter\'s icon colors', (
    tester,
  ) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          theme: funi.ThemeData.fallback(),
          darkTheme: funi.ThemeData(
            colorScheme: funi.ColorScheme.fromSeed(
              seedColor: const funi.Color(0xFF6750A4),
              brightness: funi.Brightness.dark,
            ),
          ),
          themeMode: funi.ThemeMode.dark,
          home: const funi.Scaffold(body: funi.Text('dark')),
        ),
      ),
    );
    final native = m.Theme.of(tester.element(find.text('dark')));
    expect(native.iconTheme.color, m.ThemeData.dark().iconTheme.color);
  });

  testWidgets('Link: url_launcher\'s Link; the size of the view', (
    tester,
  ) async {
    final uri = Uri.parse('https://example.com/');
    funi.Widget probe(String label) => funi.Builder(
      builder: (context) =>
          funi.Text('$label ${funi.MediaQuery.sizeOf(context)}'),
    );
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.Link(
                uri: uri,
                target: funi.LinkTarget.blank,
                builder: (context, followLink) =>
                    probe('follow ${followLink != null}'),
              ),
              funi.Link(
                uri: null,
                builder: (context, followLink) =>
                    probe('none ${followLink != null}'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final links = tester.widgetList<ul.Link>(find.byType(ul.Link)).toList();
    expect(links.map((link) => link.uri), [uri, null]);
    expect(links.first.target, ul.LinkTarget.blank);
    expect(links.last.target, ul.LinkTarget.defaultTarget);
    expect(find.text('follow true Size(800.0, 600.0)'), findsOneWidget);
    expect(find.text('none false Size(800.0, 600.0)'), findsOneWidget);

    // A FuniWidget: the size of its Flutter app.
    tester.view.physicalSize = const m.Size(1200, 900);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(m.MaterialApp(home: FuniWidget(probe('widget'))));
    expect(find.text('widget Size(800.0, 600.0)'), findsOneWidget);
  });
  testWidgets('Semantics, DocumentHead (a Title), the text height of css', (
    tester,
  ) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          title: 'app',
          home: funi.DocumentHead(
            title: 'page',
            description: 'ignored on Flutter',
            canonical: Uri.parse('https://example.com/'),
            child: const funi.Column(
              children: [
                funi.Semantics(headingLevel: 1, child: funi.Text('h1')),
                funi.Semantics(header: true, child: funi.Text('h2')),
                funi.Semantics(label: 'dots', child: funi.Text('..')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    m.Semantics semanticsOf(String text) => tester.widget<m.Semantics>(
      find
          .ancestor(of: find.text(text), matching: find.byType(m.Semantics))
          .first,
    );
    expect(semanticsOf('h1').properties.header, isTrue);
    expect(semanticsOf('h1').properties.headingLevel, 1);
    expect(semanticsOf('h2').properties.header, isTrue);
    expect(semanticsOf('h2').properties.headingLevel, isNull);
    expect(semanticsOf('..').properties.label, 'dots');
    expect(semanticsOf('..').properties.header, isNull);
    // The innermost title wins: the page's.
    final titles = tester
        .widgetList<m.Title>(find.byType(m.Title))
        .map((title) => title.title);
    expect(titles, ['app', 'page']);
    // The leading of css, split evenly.
    expect(
      m.DefaultTextHeightBehavior.maybeOf(
        tester.element(find.text('h1')),
      )?.leadingDistribution,
      m.TextLeadingDistribution.even,
    );
  });
  testWidgets('LayoutBuilder: the constraints of Flutter', (tester) async {
    // The scenario of funi_ui_jaspr's layout_builder_browser_test.dart: the
    // same widths there.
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
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.SizedBox(
                width: 400,
                child: funi.Column(
                  children: [
                    probe('column'),
                    funi.Padding(
                      padding: const funi.EdgeInsets.symmetric(horizontal: 16),
                      child: probe('padding'),
                    ),
                    funi.Row(
                      children: [
                        const funi.SizedBox(width: 100),
                        funi.Expanded(child: probe('expanded')),
                      ],
                    ),
                    funi.Row(children: [probe('row')]),
                    funi.Center(child: probe('center')),
                    funi.Align(
                      alignment: funi.Alignment.centerRight,
                      child: probe('align'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    for (final text in [
      'column 400 free',
      'padding 368 free',
      'expanded 300 free',
      'row inf free',
      'center 400 free',
      'align 400 free',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // A Scaffold body gives a height in Flutter (never in html).
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(home: funi.Scaffold(body: probe('body'))),
      ),
    );
    expect(find.text('body 800 bounded'), findsOneWidget);
  });
  testWidgets('ResponsiveGrid: the columns and rows of css grid', (
    tester,
  ) async {
    // The scenario of funi_ui_jaspr's grid_browser_test.dart.
    Future<List<List<double>>> items(double width) async {
      await tester.pumpWidget(
        funiUiFlutter.widget(
          funi.MaterialApp(
            home: funi.Column(
              crossAxisAlignment: funi.CrossAxisAlignment.start,
              children: [
                funi.SizedBox(
                  width: width,
                  child: funi.ResponsiveGrid(
                    key: const funi.ValueKey('grid'),
                    minItemWidth: 200,
                    spacing: 10,
                    runSpacing: 20,
                    children: [
                      for (final (index, height) in [
                        40.0,
                        80.0,
                        60.0,
                        20.0,
                        30.0,
                      ].indexed)
                        funi.Container(
                          key: funi.ValueKey(index),
                          color: const funi.Color(0xFF3157D5),
                          child: funi.SizedBox(height: height),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final grid = tester.getTopLeft(
        find.byKey(const m.ValueKey<funi.Key>(funi.ValueKey('grid'))),
      );
      // A css layout unit is 1/64px: compared at 0.1px.
      double round(double value) => (value * 10).round() / 10;
      return [
        for (var index = 0; index < 5; index++)
          () {
            final rect = tester.getRect(
              find.byKey(m.ValueKey<funi.Key>(funi.ValueKey(index))),
            );
            return [
              round(rect.left - grid.dx),
              round(rect.top - grid.dy),
              round(rect.width),
              round(rect.height),
            ];
          }(),
      ];
    }

    expect(await items(700), [
      [0, 0, 226.7, 80],
      [236.7, 0, 226.7, 80],
      [473.3, 0, 226.7, 80],
      [0, 100, 226.7, 30],
      [236.7, 100, 226.7, 30],
    ]);
    expect((await items(150)).map((item) => [item[0], item[2], item[3]]), [
      [0, 150, 40],
      [0, 150, 80],
      [0, 150, 60],
      [0, 150, 20],
      [0, 150, 30],
    ]);
  });
  testWidgets('ResponsiveRow: the runs and widths of css flex-wrap', (
    tester,
  ) async {
    // The scenario of funi_ui_jaspr's responsive_row_browser_test.dart.
    Future<List<List<double>>> items(double width) async {
      await tester.pumpWidget(
        funiUiFlutter.widget(
          funi.MaterialApp(
            home: funi.Column(
              crossAxisAlignment: funi.CrossAxisAlignment.start,
              children: [
                funi.SizedBox(
                  width: width,
                  child: funi.ResponsiveRow(
                    key: const funi.ValueKey('row'),
                    spacing: 10,
                    runSpacing: 20,
                    children: [
                      for (final (index, (minWidth, flex, height)) in [
                        (200.0, 1, 40.0),
                        (300.0, 2, 80.0),
                        (150.0, 1, 60.0),
                      ].indexed)
                        funi.ResponsiveRowChild(
                          minWidth: minWidth,
                          flex: flex,
                          child: funi.Container(
                            key: funi.ValueKey(index),
                            color: const funi.Color(0xFF3157D5),
                            child: funi.SizedBox(height: height),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final row = tester.getTopLeft(
        find.byKey(const m.ValueKey<funi.Key>(funi.ValueKey('row'))),
      );
      // A css layout unit is 1/64px: compared at 0.1px.
      double round(double value) => (value * 10).round() / 10;
      return [
        for (var index = 0; index < 3; index++)
          () {
            final rect = tester.getRect(
              find.byKey(m.ValueKey<funi.Key>(funi.ValueKey(index))),
            );
            return [
              round(rect.left - row.dx),
              round(rect.top - row.dy),
              round(rect.width),
              round(rect.height),
            ];
          }(),
      ];
    }

    expect(await items(700), [
      [0, 0, 207.5, 40],
      [217.5, 0, 315, 80],
      [542.5, 0, 157.5, 60],
    ]);
    expect(await items(600), [
      [0, 0, 230, 40],
      [240, 0, 360, 80],
      [0, 100, 600, 60],
    ]);
    expect(await items(250), [
      [0, 0, 250, 40],
      [0, 60, 250, 80],
      [0, 160, 250, 60],
    ]);
  });
  testWidgets('Stack, Positioned, Align: the places of css', (tester) async {
    // The scenario of funi_ui_jaspr's stack_browser_test.dart.
    funi.Widget box(String id, {double? width, double? height}) =>
        funi.Container(
          key: funi.ValueKey(id),
          width: width,
          height: height,
          color: const funi.Color(0xFF3157D5),
        );
    Future<Map<String, List<double>>> rects(funi.Alignment alignment) async {
      await tester.pumpWidget(
        funiUiFlutter.widget(
          funi.MaterialApp(
            home: funi.Column(
              crossAxisAlignment: funi.CrossAxisAlignment.start,
              children: [
                funi.SizedBox(
                  width: 300,
                  height: 200,
                  child: funi.Stack(
                    key: const funi.ValueKey('s1'),
                    alignment: alignment,
                    children: [
                      box('a', width: 100, height: 60),
                      funi.Positioned(
                        left: 10,
                        top: 20,
                        child: box('b', width: 50, height: 30),
                      ),
                      funi.Positioned(
                        left: 150,
                        right: 0,
                        bottom: 0,
                        child: box('c', height: 40),
                      ),
                      funi.Positioned.fill(left: 280, child: box('d')),
                    ],
                  ),
                ),
                funi.Stack(
                  key: const funi.ValueKey('s2'),
                  children: [
                    box('e', width: 120, height: 50),
                    box('f', width: 80, height: 90),
                    funi.Positioned(
                      left: 100,
                      top: 70,
                      child: box('g', width: 40, height: 40),
                    ),
                  ],
                ),
                funi.SizedBox(
                  key: const funi.ValueKey('s3'),
                  width: 200,
                  height: 100,
                  child: funi.Align(
                    alignment: const funi.Alignment(0.5, 1),
                    child: box('h', width: 50, height: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      m.Rect rectOf(String id) =>
          tester.getRect(find.byKey(m.ValueKey<funi.Key>(funi.ValueKey(id))));
      double round(double value) => (value * 10).round() / 10;
      List<double> relative(String id, String parent) {
        final rect = rectOf(id);
        final origin = rectOf(parent).topLeft;
        return [
          round(rect.left - origin.dx),
          round(rect.top - origin.dy),
          round(rect.width),
          round(rect.height),
        ];
      }

      return {
        for (final id in ['a', 'b', 'c', 'd']) id: relative(id, 's1'),
        for (final id in ['e', 'f', 'g']) id: relative(id, 's2'),
        's2': relative('s2', 's2'),
        'h': relative('h', 's3'),
      };
    }

    final fixed = {
      'b': [10.0, 20, 50, 30],
      'c': [150.0, 160, 150, 40],
      'd': [280.0, 0, 20, 200],
      'e': [0.0, 0, 120, 50],
      'f': [0.0, 0, 80, 90],
      'g': [100.0, 70, 40, 40],
      's2': [0.0, 0, 120, 90],
      'h': [112.5, 80, 50, 20],
    };
    expect(await rects(funi.Alignment.bottomRight), {
      'a': [200.0, 140, 100, 60],
      ...fixed,
    });
    expect(await rects(funi.Alignment.center), {
      'a': [100.0, 70, 100, 60],
      ...fixed,
    });
    expect(await rects(const funi.Alignment(0.5, -0.5)), {
      'a': [150.0, 35, 100, 60],
      ...fixed,
    });
  });

  testWidgets('GestureDetector: tap, double tap, long press, the whole box', (
    tester,
  ) async {
    final calls = <String>[];
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.GestureDetector(
                key: const funi.ValueKey('single'),
                onTap: () => calls.add('tap'),
                onLongPress: () => calls.add('long'),
                // Nothing painted: a tap anywhere in the box.
                child: const funi.SizedBox(width: 100, height: 40),
              ),
              funi.GestureDetector(
                key: const funi.ValueKey('double'),
                onTap: () => calls.add('tap2'),
                onDoubleTap: () => calls.add('double'),
                child: const funi.SizedBox(width: 100, height: 40),
              ),
            ],
          ),
        ),
      ),
    );
    final single = find.byKey(
      const m.ValueKey<funi.Key>(funi.ValueKey('single')),
    );
    final double = find.byKey(
      const m.ValueKey<funi.Key>(funi.ValueKey('double')),
    );
    await tester.tap(single);
    await tester.longPress(single);
    expect(calls, ['tap', 'long']);
    calls.clear();
    // A tap waits for the double tap time.
    await tester.tap(double);
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    expect(calls, ['tap2']);
    await tester.tap(double);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(double);
    await tester.pumpAndSettle();
    expect(calls, ['tap2', 'double']);
  });
  testWidgets('buttons: the Material 3 defaults of funi are Flutter\'s', (
    tester,
  ) async {
    funi.BuildContext? funiContext;
    for (final brightness in funi.Brightness.values) {
      final theme = funi.ThemeData(
        colorScheme: funi.ColorScheme.fromSeed(
          seedColor: const funi.Color(0xFF3157D5),
          brightness: brightness,
        ),
      );
      await tester.pumpWidget(
        funiUiFlutter.widget(
          funi.MaterialApp(
            theme: theme,
            home: funi.Builder(
              builder: (context) {
                funiContext = context;
                return const funi.SizedBox(key: funi.ValueKey('probe'));
              },
            ),
          ),
        ),
      );
      final context = tester.element(
        find.byKey(const m.ValueKey<funi.Key>(funi.ValueKey('probe'))),
      );
      const icon = funi.Icon(funi.Icons.add);
      const label = funi.Text('label');
      void noop() {}
      final pairs = <String, (funi.ButtonStyleButton, m.ButtonStyleButton)>{
        'text': (
          funi.TextButton(onPressed: noop, child: label),
          m.TextButton(onPressed: noop, child: const m.Text('label')),
        ),
        'text icon': (
          funi.TextButton.icon(onPressed: noop, icon: icon, label: label),
          m.TextButton.icon(
            onPressed: noop,
            icon: const m.Icon(m.Icons.add),
            label: const m.Text('label'),
          ),
        ),
        'elevated': (
          funi.ElevatedButton(onPressed: noop, child: label),
          m.ElevatedButton(onPressed: noop, child: const m.Text('label')),
        ),
        'elevated icon': (
          funi.ElevatedButton.icon(onPressed: noop, icon: icon, label: label),
          m.ElevatedButton.icon(
            onPressed: noop,
            icon: const m.Icon(m.Icons.add),
            label: const m.Text('label'),
          ),
        ),
        'filled': (
          funi.FilledButton(onPressed: noop, child: label),
          m.FilledButton(onPressed: noop, child: const m.Text('label')),
        ),
        'filled icon': (
          funi.FilledButton.icon(onPressed: noop, icon: icon, label: label),
          m.FilledButton.icon(
            onPressed: noop,
            icon: const m.Icon(m.Icons.add),
            label: const m.Text('label'),
          ),
        ),
        'tonal': (
          funi.FilledButton.tonal(onPressed: noop, child: label),
          m.FilledButton.tonal(onPressed: noop, child: const m.Text('label')),
        ),
        'outlined': (
          funi.OutlinedButton(onPressed: noop, child: label),
          m.OutlinedButton(onPressed: noop, child: const m.Text('label')),
        ),
        'outlined icon': (
          funi.OutlinedButton.icon(onPressed: noop, icon: icon, label: label),
          m.OutlinedButton.icon(
            onPressed: noop,
            icon: const m.Icon(m.Icons.add),
            label: const m.Text('label'),
          ),
        ),
      };
      String? hex(m.Color? color) => color == null
          ? null
          : '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}';
      for (final MapEntry(key: name, value: (funiButton, flutterButton))
          in pairs.entries) {
        final funiStyle = flutterButtonStyleOrNull(
          funiButton.defaultStyleOf(funiContext!),
        )!;
        // The defaults of the native button (a protected member).
        // ignore: invalid_use_of_protected_member
        final flutterStyle = flutterButton.defaultStyleOf(context);
        for (final states in <Set<m.WidgetState>>[
          {},
          {m.WidgetState.hovered},
          {m.WidgetState.focused},
          {m.WidgetState.pressed},
          {m.WidgetState.disabled},
        ]) {
          Map<String, Object?> values(m.ButtonStyle style) {
            final text = style.textStyle?.resolve(states);
            return {
              'background': hex(style.backgroundColor?.resolve(states)),
              'foreground': hex(style.foregroundColor?.resolve(states)),
              'overlay': hex(style.overlayColor?.resolve(states)),
              'icon': hex(style.iconColor?.resolve(states)),
              'iconSize': style.iconSize?.resolve(states),
              'elevation': style.elevation?.resolve(states),
              'padding': style.padding
                  ?.resolve(states)
                  ?.resolve(m.TextDirection.ltr),
              'minimumSize': style.minimumSize?.resolve(states),
              'side': switch (style.side?.resolve(states)) {
                null => null,
                final side => '${hex(side.color)} ${side.width}',
              },
              'shape': style.shape?.resolve(states),
              'text': [
                text?.fontSize,
                text?.fontWeight,
                text?.letterSpacing,
                text?.height,
              ],
            };
          }

          expect(
            values(funiStyle),
            values(flutterStyle),
            reason: '$name $brightness $states',
          );
        }
      }
    }
  });

  testWidgets('buttons: native, styles and themes converted, tap targets', (
    tester,
  ) async {
    final taps = <String>[];
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          theme: funi.ThemeData(
            filledButtonTheme: funi.FilledButtonThemeData(
              style: funi.FilledButton.styleFrom(
                backgroundColor: const funi.Color(0xFF112233),
                shape: funi.RoundedRectangleBorder(
                  borderRadius: funi.BorderRadius.circular(6),
                ),
              ),
            ),
          ),
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.FilledButton(
                key: const funi.ValueKey('filled'),
                onPressed: () => taps.add('filled'),
                child: const funi.Text('Filled'),
              ),
              funi.OutlinedButton.icon(
                key: const funi.ValueKey('outlined'),
                onPressed: () => taps.add('outlined'),
                style: funi.OutlinedButton.styleFrom(
                  foregroundColor: const funi.Color(0xFFAA0000),
                ),
                icon: const funi.Icon(funi.Icons.add),
                label: const funi.Text('Add'),
              ),
              funi.IconButton(
                key: const funi.ValueKey('icon'),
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
    Finder byKey(String id) =>
        find.byKey(m.ValueKey<funi.Key>(funi.ValueKey(id)));
    await tester.tap(byKey('filled'));
    await tester.tap(byKey('outlined'));
    await tester.tap(byKey('icon'));
    expect(taps, ['filled', 'outlined', 'icon']);
    // The tap targets of a phone on every platform: 48 high, 40 visible.
    expect(tester.getSize(byKey('filled')).height, 48);
    expect(tester.getSize(byKey('icon')), const m.Size(48, 48));
    // The theme's fill and shape, the widget's foreground.
    final filled = tester.widget<m.Material>(
      find.descendant(of: byKey('filled'), matching: find.byType(m.Material)),
    );
    expect(filled.color, const m.Color(0xFF112233));
    expect(
      filled.shape,
      m.RoundedRectangleBorder(borderRadius: m.BorderRadius.circular(6)),
    );
    final outlined = tester.widget<m.Material>(
      find.descendant(of: byKey('outlined'), matching: find.byType(m.Material)),
    );
    expect(outlined.textStyle?.color, const m.Color(0xFFAA0000));
    expect(find.byTooltip('Remove'), findsOneWidget);
    expect(
      tester
          .widget<m.TextButton>(find.widgetWithText(m.TextButton, 'Off'))
          .enabled,
      isFalse,
    );
  });
  testWidgets('SingleChildScrollView: its direction given to Flutter', (
    tester,
  ) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const funi.MaterialApp(
          home: funi.Column(
            children: [
              funi.SingleChildScrollView(child: funi.Text('down')),
              funi.SingleChildScrollView(
                scrollDirection: funi.Axis.horizontal,
                child: funi.Text('across'),
              ),
            ],
          ),
        ),
      ),
    );
    m.Axis directionAbove(String text) => tester
        .widget<m.SingleChildScrollView>(
          find.ancestor(
            of: find.text(text),
            matching: find.byType(m.SingleChildScrollView),
          ),
        )
        .scrollDirection;
    expect(directionAbove('down'), m.Axis.vertical);
    expect(directionAbove('across'), m.Axis.horizontal);
  });
}

extension on funi.ColorScheme {
  /// The roles by name (`#aarrggbb`): a scheme read from Flutter has no
  /// variant.
  Map<String, String> get roles => {
    'primary': primary.hex,
    'onPrimary': onPrimary.hex,
    'primaryContainer': primaryContainer.hex,
    'onPrimaryContainer': onPrimaryContainer.hex,
    'secondary': secondary.hex,
    'onSecondary': onSecondary.hex,
    'secondaryContainer': secondaryContainer.hex,
    'onSecondaryContainer': onSecondaryContainer.hex,
    'tertiary': tertiary.hex,
    'onTertiary': onTertiary.hex,
    'tertiaryContainer': tertiaryContainer.hex,
    'onTertiaryContainer': onTertiaryContainer.hex,
    'error': error.hex,
    'onError': onError.hex,
    'errorContainer': errorContainer.hex,
    'onErrorContainer': onErrorContainer.hex,
    'surface': surface.hex,
    'onSurface': onSurface.hex,
    'onSurfaceVariant': onSurfaceVariant.hex,
    'surfaceDim': surfaceDim.hex,
    'surfaceBright': surfaceBright.hex,
    'surfaceContainerLowest': surfaceContainerLowest.hex,
    'surfaceContainerLow': surfaceContainerLow.hex,
    'surfaceContainer': surfaceContainer.hex,
    'surfaceContainerHigh': surfaceContainerHigh.hex,
    'surfaceContainerHighest': surfaceContainerHighest.hex,
    'outline': outline.hex,
    'outlineVariant': outlineVariant.hex,
    'shadow': shadow.hex,
    'scrim': scrim.hex,
    'inverseSurface': inverseSurface.hex,
    'onInverseSurface': onInverseSurface.hex,
    'inversePrimary': inversePrimary.hex,
    'surfaceTint': surfaceTint.hex,
  };
}

extension on funi.Color {
  String get hex => '#${toARGB32().toRadixString(16).padLeft(8, '0')}';
}
