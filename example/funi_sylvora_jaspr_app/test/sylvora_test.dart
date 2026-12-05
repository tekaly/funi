// jaspr_test's component tester: the VM only (run_ci also runs chrome).
@TestOn('vm')
library;

import 'package:funi_sylvora/funi_sylvora.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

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
    ),
    SylvoraNews(
      id: 'n3',
      date: '2026-11-01',
      tag: 'Résidences',
      title: 'L’appel des résidences',
    ),
  ],
  events: [
    SylvoraEvent(id: 'e1', date: '2026-12-03', title: 'Concert du solstice'),
    SylvoraEvent(id: 'e0', date: '2026-11-19', title: 'Passé'),
  ],
);

/// The ink well around [text]: the html `role=button` element receiving
/// the click (jaspr_test does not bubble the events).
Finder _button(Finder text) => find
    .ancestor(
      of: text,
      matching: find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?['role'] == 'button',
      ),
    )
    .first;

/// The `role=link` element of a link of a rich text.
Finder _link(Finder text) => find
    .ancestor(
      of: text,
      matching: find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.attributes?['role'] == 'link',
      ),
    )
    .first;

void main() {
  testComponents('home, article, news filtered, home', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const SylvoraApp(
          repository: SylvoraMemoryRepository(_content),
          today: '2026-12-02',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneComponent);
    expect(find.text('La grainothèque'), findsOneComponent);
    expect(find.text('Chantier le 13'), findsOneComponent);
    // The logo, an asset of funi_sylvora at its key.
    expect([
      for (final element in find.tag('img').evaluate())
        (element.component as DomComponent).attributes?['src'],
    ], contains('packages/funi_sylvora/assets/logo.webp'));
    expect(find.text('L’appel des résidences'), findsNothing);
    expect(find.text('Concert du solstice'), findsOneComponent);
    expect(find.text('Passé'), findsNothing);

    // The article.
    await tester.click(_button(find.text('Lire l’article').first));
    expect(find.text('Premier paragraphe.'), findsOneComponent);
    expect(find.text('Un titre'), findsOneComponent);
    expect(find.text('27 novembre 2026'), findsOneComponent);

    // A link of the article opens another one.
    await tester.click(_link(find.text('chantier')));
    expect(find.text('Chantier le 13'), findsOneComponent);
    expect(find.text('Premier paragraphe.'), findsNothing);

    // The news, then the seasonal ones (the pill comes before the chip).
    await tester.click(_button(find.text('Actus')));
    expect(find.text('L’appel des résidences'), findsOneComponent);
    expect(find.text('La grainothèque'), findsOneComponent);
    await tester.click(_button(find.text('Résidences').first));
    expect(find.text('L’appel des résidences'), findsOneComponent);
    expect(find.text('La grainothèque'), findsNothing);

    // A tab not ported yet, then home.
    await tester.click(_button(find.text('Agenda')));
    expect(find.text('Pas encore porté'), findsOneComponent);
    await tester.click(_button(find.text('Accueil')));
    expect(find.text('Accès rapides'), findsOneComponent);
  });

  testComponents('the demo content by default', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(const SylvoraApp(today: '2026-12-02')),
    );
    await tester.pump();
    expect(find.text('La grainothèque ouvre au jardin'), findsOneComponent);
    expect(
      find.text('Chantier participatif : les murets du jardin'),
      findsOneComponent,
    );
  });
  testComponents('the menu: tiles, a tile to come, the about link', (
    tester,
  ) async {
    // The demo content: the about card links to its first article.
    tester.pumpComponent(
      funiUiJaspr.component(const SylvoraApp(today: '2026-12-02')),
    );
    await tester.pump();
    await tester.click(_button(find.text('Menu')));
    expect(find.text('À Sylvora'), findsOneComponent);
    await tester.click(_button(find.text('Les ateliers')));
    expect(find.text('Pas encore porté'), findsOneComponent);

    await tester.click(_button(find.text('Menu')));
    // A screen to come: grayed out, not a button.
    expect(find.text('Location de salles'), findsOneComponent);
    expect(
      find.ancestor(
        of: find.text('Location de salles'),
        matching: find.byComponentPredicate(
          (component) =>
              component is DomComponent &&
              component.attributes?['role'] == 'button',
        ),
      ),
      findsNothing,
    );

    await tester.click(_link(find.text('l’article de la grainothèque')));
    expect(find.text('27 novembre 2026'), findsOneComponent);
  });
  testComponents('opened at a url', (tester) async {
    // On the VM the location is given; in the browser, the hash says.
    tester.pumpComponent(
      funiUiJaspr.component(
        const SylvoraApp(
          repository: SylvoraMemoryRepository(_content),
          today: '2026-12-02',
        ),
        location: Uri.parse('/actualites/n1'),
      ),
    );
    await tester.pump();
    expect(find.text('Premier paragraphe.'), findsOneComponent);
    // Then the screens follow the taps.
    await tester.click(_button(find.text('Menu')));
    expect(find.text('À Sylvora'), findsOneComponent);
  });

  testComponents('an unknown url opens the home screen', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const SylvoraApp(
          repository: SylvoraMemoryRepository(_content),
          today: '2026-12-02',
        ),
        location: Uri.parse('/nope'),
      ),
    );
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneComponent);
  });

  testComponents('French first, then English from the menu', (tester) async {
    final store = _MemoryLanguageStore();
    tester.pumpComponent(
      funiUiJaspr.component(
        SylvoraApp(
          repository: const SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          languageStore: store,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Accès rapides'), findsOneComponent);
    await tester.click(_button(find.text('Menu')));
    await tester.click(_button(find.text('English')));
    expect(find.text('Language'), findsOneComponent);
    expect(store.language, 'en');
    await tester.click(_button(find.text('Home')));
    expect(find.text('Quick access'), findsOneComponent);
    expect(find.text('November 27, 2026'), findsOneComponent);
    await tester.click(_button(find.text('Read the article').first));
    expect(find.text('Premier paragraphe.'), findsOneComponent);
    expect(find.text('All the news'), findsOneComponent);
  });

  testComponents('the stored language', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        SylvoraApp(
          repository: const SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          languageStore: _MemoryLanguageStore()..language = 'en',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Quick access'), findsOneComponent);
  });

  testComponents('the stored dark theme, then light from the menu', (
    tester,
  ) async {
    final store = _MemoryThemeStore()..themeMode = 'dark';
    tester.pumpComponent(
      funiUiJaspr.component(
        SylvoraApp(
          repository: const SylvoraMemoryRepository(_content),
          today: '2026-12-02',
          themeStore: store,
        ),
      ),
    );
    await tester.pump();
    // The text of the dark palette.
    expect(_colored('#e4e8e5'), findsComponents);
    expect(_colored('#20222a'), findsNothing);
    await tester.click(_button(find.text('Menu')));
    expect(find.text('Thème'), findsOneComponent);
    await tester.click(_button(find.text('Clair')));
    expect(store.themeMode, 'light');
    expect(_colored('#20222a'), findsComponents);
    expect(_colored('#e4e8e5'), findsNothing);
    // Automatic: the platform's, light on the VM.
    await tester.click(_button(find.text('Automatique').last));
    expect(store.themeMode, isNull);
    expect(_colored('#20222a'), findsComponents);
  });
}

/// The elements whose css color is [css].
Finder _colored(String css) => find.byComponentPredicate(
  (component) =>
      component is DomComponent && component.styles?.properties['color'] == css,
);

class _MemoryThemeStore implements SylvoraThemeStore {
  String? themeMode;

  @override
  String? read() => themeMode;

  @override
  void write(String? themeMode) => this.themeMode = themeMode;
}

class _MemoryLanguageStore implements SylvoraLanguageStore {
  String? language;

  @override
  String? read() => language;

  @override
  void write(String? language) => this.language = language;
}
