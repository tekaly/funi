@TestOn('vm')
library;

import 'dart:convert';

import 'package:funi_site/funi_site.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

import '../tool/src/site_render.dart';

/// The head and the body of an html page.
typedef _Page = ({String head, String body});

_Page _split(String html) {
  final end = html.indexOf('</head>');
  return (head: html.substring(0, end), body: html.substring(end));
}

/// The json of the structured data of a head.
List<Object?> _jsonLd(String head) => [
  for (final match in RegExp(
    r'<script type="application/ld\+json">(.*?)</script>',
    dotAll: true,
  ).allMatches(head))
    jsonDecode(match[1]!),
];

void main() {
  late Map<String, String> files;
  setUpAll(() async {
    files = await renderSiteFiles(siteConfigDev);
  });

  test('the files of the site', () {
    expect(files.keys, [
      'index.html',
      'fr/index.html',
      '404.html',
      'sitemap.xml',
      'robots.txt',
    ]);
  });

  for (final lang in SiteLang.values) {
    group('the ${lang.code} page, as a search engine reads it', () {
      late _Page page;
      final copy = SiteCopy.of(lang);
      setUp(() => page = _split(files['${lang.path}index.html']!));

      test('its head', () {
        final head = page.head;
        expect(head, contains('<html lang="${lang.code}">'));
        // No closing slash: the form a host may rebase.
        expect(head, contains('<base href="/exp/funi_site/">'));
        expect('<title>'.allMatches(head), hasLength(1));
        expect(head, contains('<title>${copy.title}</title>'));
        expect(head, contains('<meta name="description" content="'));
        expect(head, contains('<meta name="robots" content="noindex"/>'));
        expect(
          head,
          contains(
            '<link rel="canonical" href="${siteConfigDev.pageUrl(lang)}"/>',
          ),
        );
        expect('rel="alternate" hreflang='.allMatches(head), hasLength(3));
        expect(head, contains('<meta property="og:locale" content="'));
        expect(head, contains('og/${lang.code}.png'));
        expect(_jsonLd(head), hasLength(2));
        expect(head, contains('<script src="main.client.dart.js" defer'));
        // The latin woff2 subsets of the first screen, preloaded; no TTF.
        expect(
          RegExp(
            r'href="([^"]*)" rel="preload"',
          ).allMatches(head).map((match) => match.group(1)!.split('/').last),
          [
            'Poppins-Regular.latin.woff2',
            'Poppins-SemiBold.latin.woff2',
            'Poppins-Bold.latin.woff2',
          ],
        );
        expect(page.head + page.body, contains('format("woff2")'));
        expect(page.head + page.body, isNot(contains('.ttf')));
        // Served with the page: no font host.
        expect(page.head + page.body, isNot(contains('fonts.g')));
        expect(head, contains('<link href="favicon.svg" rel="icon"'));
        expect(
          head,
          contains('<link href="apple-touch-icon.png" rel="apple-touch-icon"'),
        );
      });

      test('its headings, its text, its links: in the html', () {
        final body = page.body;
        expect('<h1 '.allMatches(body), hasLength(1));
        expect('<h2 '.allMatches(body), hasLength(5));
        // The steps, the features, the demos, the questions.
        expect(
          '<h3 '.allMatches(body),
          hasLength(3 + 6 + SiteDemo.values.length + 4),
        );
        // jaspr escapes these in a text (not the quotes).
        String html(String text) => text
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;');
        expect(body, contains(html(copy.heroTitle)));
        expect(body, contains(html(copy.questions.last.answer)));
        expect(body, contains(copy.tapped(0)));
        for (final demo in SiteDemo.values) {
          expect(body, contains('href="${demo.htmlUrl}"'));
          expect(body, contains('href="${demo.flutterUrl}"'));
        }
        expect(body, contains('href="${siteConfigDev.flutterPageUrl(lang)}"'));
        expect(body, contains('href="${legalNoticeUrl(lang)}"'));
        // The other language, relative to the base.
        expect(body, contains('href="${lang == SiteLang.en ? 'fr/' : './'}"'));
        expect(body, isNot(contains('href="#"')));
      });
    });
  }

  test('prod: its own host, indexed, stored under /funi/', () async {
    final prod = await renderSiteFiles(siteConfigProd);
    for (final lang in SiteLang.values) {
      final head = _split(prod['${lang.path}index.html']!).head;
      // Its host serves it as <base href="/"> at funi.wannahub.net.
      expect(head, contains('<base href="/funi/">'));
      expect(head, isNot(contains('noindex')));
      expect(
        head,
        contains(
          '<link rel="canonical" href="https://funi.wannahub.net/${lang.path}"/>',
        ),
      );
      // Nothing of the dev site.
      expect(head, isNot(contains(siteConfigDev.siteUrl.host)));
    }
    expect(_split(prod['404.html']!).head, contains('<base href="/funi/">'));
    expect(
      prod['robots.txt'],
      'User-agent: *\nAllow: /\n\n'
      'Sitemap: https://funi.wannahub.net/sitemap.xml\n',
    );
    expect(
      prod['sitemap.xml'],
      contains('<loc>https://funi.wannahub.net/fr/</loc>'),
    );
  });

  test('the 404 page: never indexed, no script', () {
    final page = _split(files['404.html']!);
    expect(page.head, contains('<meta name="robots" content="noindex"/>'));
    expect(page.head, contains('<title>${siteCopyEn.notFoundTitle}</title>'));
    expect(page.head, isNot(contains('main.client.dart.js')));
    expect(page.body, contains('href="fr/"'));
  });

  testComponents('the counter counts, the links are anchors', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        FuniSiteApp(
          lang: SiteLang.fr,
          config: siteConfigDev,
          renderer: SiteRenderer.jaspr,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Touché 0 fois'), findsOneComponent);
    await tester.click(
      find.ancestor(
        of: find.text('Touché 0 fois'),
        matching: find.byComponentPredicate(
          (component) =>
              component is DomComponent &&
              component.attributes?['role'] == 'button',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Touché 1 fois'), findsOneComponent);
    final anchors = find
        .byComponentPredicate(
          (component) => component is DomComponent && component.tag == 'a',
        )
        .evaluate();
    // The proof, two links per demo, the footer (3), the language (2).
    expect(anchors, hasLength(1 + 2 * SiteDemo.values.length + 3 + 1));
  });
}
