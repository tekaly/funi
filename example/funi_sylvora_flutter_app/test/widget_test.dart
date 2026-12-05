import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter/widgets.dart'
    show AssetImage, Brightness, Color, Image, Scrollable, Size, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_sylvora/funi_sylvora.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

const _content = SylvoraContent(
  news: [
    SylvoraNews(
      id: 'n1',
      date: '2026-11-27',
      tag: 'Actualité',
      title: 'La grainothèque',
      summary: 'Le résumé de la grainothèque.',
      bodyHtml:
          '<p>Premier paragraphe.</p><h2>Un titre</h2><p>Suite.</p>'
          '<p>Voir le <a href="#/actualites/n2">chantier</a>.</p>',
    ),
    SylvoraNews(
      id: 'n2',
      date: '2026-11-15',
      tag: 'Chantiers',
      title: 'Chantier le 13',
      summary: 'Les murets.',
    ),
    SylvoraNews(
      id: 'n3',
      date: '2026-11-01',
      tag: 'Résidences',
      title: 'L’appel des résidences',
    ),
  ],
  events: [
    SylvoraEvent(
      id: 'e1',
      date: '2026-12-03',
      end: '2026-12-10',
      title: 'Concert du solstice',
      type: 'Concert',
      place: 'Grande salle',
    ),
    SylvoraEvent(id: 'e0', date: '2026-11-19', title: 'Passé'),
  ],
);

/// A navigation message of the platform (the system back button, a url
/// opened).
Future<void> _platform(WidgetTester tester, MethodCall call) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    SystemChannels.navigation.codec.encodeMethodCall(call),
    (_) {},
  );
  await tester.pump();
}

void main() {
  // The font of the app, loaded once before the tests: a font file
  // arriving during a test changes its layout and leaves a frame
  // callback behind.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await funiUiFlutter.loadFonts(sylvoraFonts);
  });

  testWidgets('home, article, news filtered, home', (tester) async {
    // A phone.
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      funiUiFlutter.widget(
        const SylvoraApp(
          repository: SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          language: 'fr',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneWidget);
    expect(find.text('La grainothèque'), findsOneWidget);
    // The logo, an asset of funi_sylvora declared in the pubspec.
    final logo = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).keyName ==
              'packages/funi_sylvora/assets/logo.webp',
    );
    expect(logo, findsOneWidget);
    // The list builds what it shows: scroll to the second article.
    await tester.scrollUntilVisible(find.text('Chantier le 13'), 200);
    // Two articles only on the home screen.
    expect(find.text('L’appel des résidences'), findsNothing);

    final event = find.text('Concert du solstice');
    await tester.scrollUntilVisible(event, 200);
    expect(event, findsOneWidget);
    expect(find.text('Passé'), findsNothing);

    // The article.
    await tester.scrollUntilVisible(find.text('La grainothèque'), -200);
    await tester.tap(find.text('Lire l’article').first);
    await tester.pump();
    expect(find.text('Premier paragraphe.'), findsOneWidget);
    expect(find.text('Un titre'), findsOneWidget);
    expect(find.text('27 novembre 2026'), findsOneWidget);

    // A link of the article opens another one.
    await tester.scrollUntilVisible(find.text('Voir le chantier.'), 200);
    await tester.tapOnText(find.textRange.ofSubstring('chantier'));
    await tester.pump();
    expect(find.text('Chantier le 13'), findsOneWidget);
    expect(find.text('Premier paragraphe.'), findsNothing);

    // The news, then the seasonal ones.
    await tester.tap(find.text('Actus'));
    await tester.pump();
    expect(find.text('La grainothèque'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('L’appel des résidences'), 200);
    // The filter pill (before the chip of the article).
    await tester.scrollUntilVisible(find.text('Résidences').first, -200);
    await tester.tap(find.text('Résidences').first);
    await tester.pump();
    expect(find.text('L’appel des résidences'), findsOneWidget);
    expect(find.text('La grainothèque'), findsNothing);

    // A tab not ported yet, then home.
    await tester.tap(find.text('Agenda'));
    await tester.pump();
    expect(find.text('Pas encore porté'), findsOneWidget);
    await tester.tap(find.text('Accueil'));
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneWidget);
  });
  testWidgets('the menu: tiles, a tile to come, the about link', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // The demo content: the about card links to its first article.
    await tester.pumpWidget(
      funiUiFlutter.widget(
        const SylvoraApp(today: '2026-12-02', language: 'fr'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Menu'));
    await tester.pump();
    expect(find.text('À Sylvora'), findsOneWidget);
    await tester.tap(find.text('Les ateliers'));
    await tester.pump();
    expect(find.text('Pas encore porté'), findsOneWidget);

    await tester.tap(find.text('Menu'));
    await tester.pump();
    // A screen to come: grayed out, a tap does nothing.
    final rooms = find.text('Location de salles');
    await tester.scrollUntilVisible(rooms, 200);
    // Built is not on screen (the list builds ahead).
    await tester.ensureVisible(rooms);
    await tester.pump();
    await tester.tap(rooms);
    await tester.pump();
    expect(rooms, findsOneWidget);
    expect(find.text('Pas encore porté'), findsNothing);

    await tester.scrollUntilVisible(find.textContaining('est un lieu'), 200);
    await tester.tapOnText(
      find.textRange.ofSubstring('l’article de la grainothèque'),
    );
    await tester.pump();
    expect(find.text('27 novembre 2026'), findsOneWidget);
    expect(find.textContaining('salle des teintures'), findsOneWidget);
  });
  testWidgets('the url: opened at an article, updated on each screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // The url the app is opened with (the hash on the web).
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/actualites/n1';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    // The urls the app reports.
    final urls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method == 'routeInformationUpdated') {
          final arguments = call.arguments as Map<Object?, Object?>;
          urls.add((arguments['uri'] ?? arguments['location']).toString());
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );

    await tester.pumpWidget(
      funiUiFlutter.widget(
        const SylvoraApp(
          repository: SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          language: 'fr',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Premier paragraphe.'), findsOneWidget);

    await tester.tap(find.text('Menu'));
    await tester.pump();
    expect(urls.last, '/menu');
    await tester.tap(find.text('Actualités'));
    await tester.pump();
    expect(urls.last, '/actualites');

    // The system back button: home.
    await _platform(tester, const MethodCall('popRoute'));
    expect(find.text('Accès rapides'), findsOneWidget);
    expect(urls.last, '/');

    // A url opened (a browser back or forward, a link): its screen.
    await _platform(
      tester,
      const MethodCall('pushRouteInformation', {
        'location': '/actualites/n2',
        'state': null,
      }),
    );
    expect(find.text('Chantier le 13'), findsOneWidget);
    expect(find.text('Accès rapides'), findsNothing);
  });

  testWidgets('the language of the device, then the one of the menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = _MemoryLanguageStore();
    await tester.pumpWidget(
      funiUiFlutter.widget(
        SylvoraApp(
          repository: const SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          languageStore: store,
        ),
      ),
    );
    await tester.pump();
    // The test device is en_US.
    expect(find.text('Quick access'), findsOneWidget);
    expect(find.text('November 27, 2026'), findsOneWidget);
    await tester.tap(find.text('Menu'));
    await tester.pump();
    // The menu list is lazy: the language pills are built once in view.
    await tester.scrollUntilVisible(
      find.text('Français'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Français'));
    await tester.pump();
    expect(find.text('Langue'), findsOneWidget);
    expect(store.language, 'fr');
    await tester.tap(find.text('Accueil'));
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneWidget);
    expect(find.text('27 novembre 2026'), findsOneWidget);
  });

  testWidgets('the dark theme of the device, then light from the menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final store = _MemoryThemeStore();
    await tester.pumpWidget(
      funiUiFlutter.widget(
        SylvoraApp(
          repository: const SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          language: 'en',
          themeStore: store,
        ),
      ),
    );
    await tester.pump();
    Color? color(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    // The text of the dark palette.
    expect(color('Quick access'), const Color(0xFFE4E8E5));
    await tester.tap(find.text('Menu'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Light'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(store.themeMode, 'light');
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(color('Quick access'), const Color(0xFF20222A));
  });

  testWidgets('a wide window: the drawer, then a phone again', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      funiUiFlutter.widget(
        const SylvoraApp(
          repository: SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          language: 'fr',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneWidget);
    // The items of the drawer, no bottom bar: each tab once.
    expect(find.text('Actus'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
    // The logo of the bar and the one of the drawer.
    final logos = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).keyName ==
              'packages/funi_sylvora/assets/logo.webp',
    );
    expect(logos, findsNWidgets(2));

    await tester.tap(find.text('Agenda'));
    await tester.pump();
    expect(find.text('Pas encore porté'), findsOneWidget);
    // The visit card at the bottom of the drawer.
    await tester.tap(find.text('Comment venir'));
    await tester.pump();
    // Its heading, and the item of the drawer.
    expect(find.text('Venir'), findsNWidgets(2));

    // A phone: the bottom bar is back, the drawer gone.
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    await tester.pump();
    expect(find.text('Comment venir'), findsNothing);
    expect(logos, findsOneWidget);
    expect(find.text('Actus'), findsOneWidget);
    await tester.tap(find.text('Accueil'));
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneWidget);
  });
}

class _MemoryLanguageStore implements SylvoraLanguageStore {
  String? language;

  @override
  String? read() => language;

  @override
  void write(String? language) => this.language = language;
}

class _MemoryThemeStore implements SylvoraThemeStore {
  String? themeMode;

  @override
  String? read() => themeMode;

  @override
  void write(String? themeMode) => this.themeMode = themeMode;
}
