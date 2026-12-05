import 'package:funi_sylvora/funi_sylvora.dart';
import 'package:funi_ui/funi_ui_material.dart' show RouteInformation, SizedBox;
import 'package:test/test.dart';

final _base = Uri.parse('https://example.test/app/');

void main() {
  test('news', () {
    final news = SylvoraNews.fromJson({
      'id': 'n1',
      'date': '2026-11-27',
      'tag': 'Actualité',
      'title': ' Livre ',
      'summary': 'Le résumé',
      'cover': './media/a.webp',
      'url': 'javascript:alert(1)',
    }, base: _base)!;
    expect(news.cover, 'https://example.test/app/media/a.webp');
    expect(news.url, isNull);
    expect(
      SylvoraNews.fromJson({'id': 'n2', 'title': 'x'}, base: _base),
      isNull,
    );
    expect(
      SylvoraNews.fromJson({
        'id': 'n3',
        'date': 'd',
        'title': ' ',
      }, base: _base),
      isNull,
    );
  });

  test('content', () {
    const content = SylvoraContent(
      news: [
        SylvoraNews(id: 'a', date: '2026-09-10', title: 'A', tag: 'Résidences'),
        SylvoraNews(id: 'b', date: '2026-11-01', title: 'B', tag: 'Actualité'),
        SylvoraNews(id: 'c', date: '2026-10-01', title: 'C', tag: 'Résidences'),
      ],
      events: [
        SylvoraEvent(id: 'e3', date: '2026-12-07', title: 'E3'),
        SylvoraEvent(id: 'e1', date: '2026-11-19', title: 'E1'),
        SylvoraEvent(
          id: 'e2',
          date: '2026-11-25',
          end: '2026-12-10',
          title: 'E2',
        ),
      ],
    );
    expect(content.sortedNews.map((news) => news.id), ['b', 'c', 'a']);
    expect(content.newsTags, ['Actualité', 'Résidences']);
    expect(content.upcomingEvents('2026-12-02').map((event) => event.id), [
      'e2',
      'e3',
    ]);
    expect(content.newsById('c')?.title, 'C');
    expect(content.newsById('z'), isNull);
  });

  test('french dates', () {
    expect(frDate('2026-11-27'), '27 novembre 2026');
    expect(frDate('2027-02-01'), '1 février 2027');
    expect(frDate('bad'), 'bad');
    expect(frWeekday('2026-12-03'), 'jeu');
    expect(frShortMonth('2026-12-03'), 'déc.');
    expect(dayOfMonth('2026-12-03'), '03');
    expect(isoDay(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('article blocks', () {
    expect(
      articleBlocks(
        '<p>Fruit d\'un travail&nbsp;de\nlonge haleine.&nbsp;</p>'
        '<h2>Titre <b>gras</b></h2><div>ligne 1<br>ligne 2</div>'
        '<figure><img src="./media/x.webp" alt="Une &quot;image&quot;">'
        '</figure><p>  </p><!-- note --><p>fin &amp; &#233;t&#xE9;</p>',
        base: _base,
      ),
      [
        ArticleParagraph.plain('Fruit d\'un travail de longe haleine.'),
        const ArticleHeading('Titre gras'),
        ArticleParagraph.plain('ligne 1\nligne 2'),
        const ArticleImage(
          'https://example.test/app/media/x.webp',
          alt: 'Une "image"',
        ),
        ArticleParagraph.plain('fin & été'),
      ],
    );
  });

  test('article runs: bold, italic, links, collapsed spaces', () {
    expect(
      articleBlocks(
        '<p> Lisez <strong>le <em>Petit</em></strong>  <em> guide </em>'
        'du <a href="#/actualites/grainotheque">jardin <b>Sylvora</b></a>'
        ' !<br> <i>Fin</i><br></p>',
        base: _base,
      ),
      const [
        ArticleParagraph([
          ArticleRun('Lisez '),
          ArticleRun('le ', bold: true),
          ArticleRun('Petit', bold: true, italic: true),
          // The space of a sequence takes the style of its first one.
          ArticleRun(' '),
          ArticleRun('guide ', italic: true),
          ArticleRun('du '),
          ArticleRun('jardin ', link: '#/actualites/grainotheque'),
          ArticleRun('Sylvora', bold: true, link: '#/actualites/grainotheque'),
          ArticleRun(' !\n'),
          ArticleRun('Fin', italic: true),
        ]),
      ],
    );
    expect(
      (articleBlocks('<p>a <b>b</b></p>', base: _base).single
              as ArticleParagraph)
          .text,
      'a b',
    );
  });

  test('the url of each route', () async {
    const routes = [
      SylvoraRoute.home(),
      SylvoraRoute.news(),
      SylvoraRoute.newsDetail('grainotheque'),
      SylvoraRoute.menu(),
      ...SylvoraRoute.placeholders,
    ];
    expect(routes.map((route) => route.path).toSet(), hasLength(routes.length));
    for (final route in routes) {
      expect(SylvoraRoute.fromPath(route.path), route, reason: route.path);
    }
    expect(SylvoraRoute.tab(SylvoraTab.agenda).path, '/agenda');
    expect(SylvoraRoute.fromPath('/accueil'), const SylvoraRoute.home());
    expect(SylvoraRoute.fromPath('/actualites/'), const SylvoraRoute.news());
    expect(SylvoraRoute.fromPath('/actualites/a/b'), isNull);
    expect(SylvoraRoute.fromPath('/actualites/a%20b'), isNull);
    expect(SylvoraRoute.fromPath('/nope'), isNull);

    const parser = SylvoraRouteParser();
    expect(
      await parser.parseRouteInformation(
        RouteInformation(uri: Uri.parse('/actualites/grainotheque?x=1')),
      ),
      const SylvoraRoute.newsDetail('grainotheque'),
    );
    // An unknown url opens the home screen.
    expect(
      await parser.parseRouteInformation(
        RouteInformation(uri: Uri.parse('/nope')),
      ),
      const SylvoraRoute.home(),
    );
    expect(
      parser.restoreRouteInformation(SylvoraRoute.residencies).uri.toString(),
      '/residences',
    );

    // The links of the content.
    expect(
      sylvoraRouteOfLink('#/actualites/grainotheque'),
      const SylvoraRoute.newsDetail('grainotheque'),
    );
    expect(sylvoraRouteOfLink('#/menu'), const SylvoraRoute.menu());
    expect(sylvoraRouteOfLink('https://example.test/#/menu'), isNull);
    expect(sylvoraRouteOfLink('#/nope'), isNull);
    expect(sylvoraRouteOfLink(null), isNull);
  });

  test('the router delegate', () async {
    final delegate = SylvoraRouterDelegate(
      (route, navigator) => const SizedBox(),
    );
    var notified = 0;
    void listener() => notified++;
    delegate.addListener(listener);
    expect(delegate.currentConfiguration, const SylvoraRoute.home());
    delegate.open(const SylvoraRoute.newsDetail('n1'));
    delegate.open(const SylvoraRoute.newsDetail('n1'));
    // A new screen notifies (the url follows), the same one does not.
    expect(notified, 1);
    // A url opened: no notification (the router rebuilds by itself).
    await delegate.setNewRoutePath(const SylvoraRoute.menu());
    expect(notified, 1);
    expect(delegate.currentConfiguration, const SylvoraRoute.menu());
    // The back button: article to news to home, then out.
    delegate.open(const SylvoraRoute.newsDetail('n1'));
    expect(await delegate.popRoute(), isTrue);
    expect(delegate.currentConfiguration, const SylvoraRoute.news());
    expect(await delegate.popRoute(), isTrue);
    expect(delegate.currentConfiguration, const SylvoraRoute.home());
    expect(await delegate.popRoute(), isFalse);
    delegate
      ..removeListener(listener)
      ..dispose();
  });

  test('demo content', () {
    const content = sylvoraDemoContent;
    final ids = content.news.map((news) => news.id).toSet();
    expect(ids, hasLength(content.news.length));
    for (final news in content.news) {
      expect(news.cover ?? sylvoraMediaUrl, startsWith(sylvoraMediaUrl));
      final blocks = articleBlocks(news.bodyHtml, base: sylvoraMediaBase);
      expect(blocks, isNotEmpty);
      // Every link of the demo opens one of its articles.
      for (final block in blocks.whereType<ArticleParagraph>()) {
        for (final run in block.runs) {
          if (run.link != null) {
            expect(ids, contains(sylvoraRouteOfLink(run.link)?.id));
          }
        }
      }
    }
    expect(content.home.banner, startsWith(sylvoraMediaUrl));
    // Something to show on the home screen until mid 2027.
    expect(content.upcomingEvents('2027-05-01'), isNotEmpty);
    expect(content.newsTags, contains('Résidences'));
  });
}
