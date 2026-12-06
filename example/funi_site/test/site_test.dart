import 'dart:convert';
import 'dart:io';

import 'package:funi_site/funi_site.dart';
import 'package:funi_ui/funi_ui.dart';
import 'package:test/test.dart';

/// [code] without its doc comments, its whitespace runs as one space.
String _tokens(String code) => code
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('///'))
    .join(' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

void main() {
  group('copy', () {
    test('both languages say the same things', () {
      for (final lang in SiteLang.values) {
        final copy = SiteCopy.of(lang);
        expect(copy.lang, lang);
        expect(copy.steps, hasLength(3));
        expect(copy.features, hasLength(6));
        expect(copy.demos, hasLength(SiteDemo.values.length));
        expect(copy.questions, hasLength(4));
        for (final text in copy.texts) {
          expect(text.trim(), isNotEmpty);
          expect(text, isNot(contains('  ')), reason: text);
          expect(text, isNot(contains('→')), reason: text);
        }
      }
    });

    test('French: a no-break space before : ; ? !', () {
      for (final text in siteCopyFr.texts) {
        expect(RegExp('[^ ][:;?!]').hasMatch(text), isFalse, reason: text);
      }
      for (final text in siteCopyEn.texts) {
        expect(RegExp('[  ][:;?!]').hasMatch(text), isFalse, reason: text);
      }
    });

    test('a title and a description as search results show them', () {
      for (final lang in SiteLang.values) {
        final copy = SiteCopy.of(lang);
        expect(copy.title.length, lessThanOrEqualTo(60), reason: copy.title);
        expect(copy.description.length, inInclusiveRange(70, 160));
      }
    });

    test('the counter label', () {
      expect(siteCopyEn.tapped(0), 'Tapped 0 times');
      expect(siteCopyEn.tapped(1), 'Tapped 1 time');
      expect(siteCopyFr.tapped(2), 'Touché 2 fois');
    });
  });

  test('the code shown is the code of the counter', () {
    final source = File('lib/src/counter.dart').readAsStringSync();
    expect(_tokens(source), contains(_tokens(counterSource)));
    // It fits a phone: 38 characters a line at most.
    for (final line in counterSource.split('\n')) {
      expect(line.length, lessThanOrEqualTo(39), reason: line);
    }
  });

  group('config', () {
    test('urls', () {
      final config = siteConfigDev;
      expect(config.indexable, isFalse);
      expect(config.basePath, '/exp/funi_site/');
      expect(
        '${config.pageUrl(SiteLang.fr)}',
        'https://tkhostelio-dev.web.app/exp/funi_site/fr/',
      );
      expect(
        '${config.flutterPageUrl(SiteLang.fr)}',
        'https://tkhostelio-dev.web.app/exp/funi_site_flutter/?lang=fr',
      );
      expect(
        '${config.shareImageUrl(SiteLang.en)}',
        'https://tkhostelio-dev.web.app/exp/funi_site/og/en.png',
      );
      expect(
        '${SiteDemo.sylvora.htmlUrl}',
        'https://tkhostelio-dev.web.app/exp/funi_ui_jaspr_sylvora/',
      );
      // The playground: on prod.
      expect(
        '${SiteDemo.playground.htmlUrl}',
        'https://funi-playground.wannahub.net/',
      );
      expect(
        '${SiteDemo.playground.flutterUrl}',
        'https://funi-playground-flutter.wannahub.net/',
      );
      expect(
        '${legalNoticeUrl(SiteLang.fr)}',
        endsWith('/fr/mentions-legales/'),
      );
    });

    test('prod: its own host, stored under /funi/', () {
      final config = siteConfigProd;
      expect(config.indexable, isTrue);
      expect(config.basePath, '/funi/');
      expect('${config.siteUrl}', 'https://funi.wannahub.net/');
      expect('${config.pageUrl(SiteLang.fr)}', 'https://funi.wannahub.net/fr/');
      expect(
        '${config.shareImageUrl(SiteLang.fr)}',
        'https://funi.wannahub.net/og/fr.png',
      );
      expect(config.flutterUrl, siteConfigDev.flutterUrl);
    });

    test('languages', () {
      expect(SiteLang.of('fr-FR'), SiteLang.fr);
      expect(SiteLang.of('fr'), SiteLang.fr);
      expect(SiteLang.of('de'), SiteLang.en);
      expect(SiteLang.of(null), SiteLang.en);
      expect(SiteLang.fr.other, SiteLang.en);
    });
  });

  group('head', () {
    const child = SizedBox();
    test('the page of each language, its alternates', () {
      for (final lang in SiteLang.values) {
        final head = siteHead(lang: lang, config: siteConfigDev, child: child);
        final url = siteConfigDev.pageUrl(lang);
        expect(head.title, SiteCopy.of(lang).title);
        expect(head.canonical, url);
        expect(head.alternates.keys, ['en', 'fr', 'x-default']);
        expect(head.alternates['x-default'], siteConfigDev.siteUrl);
        expect(head.robots, 'noindex');
        expect(head.properties['og:url'], '$url');
        expect(head.properties['og:locale'], lang.ogLocale);
        expect(head.properties['og:image'], endsWith('og/${lang.code}.png'));
        // Structured data, json all the way.
        final data = jsonDecode(jsonEncode(head.jsonLd)) as List<Object?>;
        expect(data, hasLength(2));
        final questions = (data[1]! as Map)['mainEntity'] as List;
        expect(questions, hasLength(4));
      }
    });

    test('indexed once the site has its address', () {
      final config = SiteConfig(
        siteUrl: Uri.parse('https://funi.example/'),
        flutterUrl: Uri.parse('https://flutter.funi.example/'),
        indexable: true,
      );
      final head = siteHead(lang: SiteLang.en, config: config, child: child);
      expect(head.robots, isNull);
      expect(head.canonical, Uri.parse('https://funi.example/'));
    });

    test('the 404 page is never indexed', () {
      expect(siteNotFoundHead(child: child).robots, 'noindex');
    });
  });

  test('sitemap and robots.txt', () {
    final sitemap = siteSitemapXml(siteConfigDev);
    expect(
      sitemap,
      contains('<loc>https://tkhostelio-dev.web.app/exp/funi_site/fr/</loc>'),
    );
    expect('<url>'.allMatches(sitemap), hasLength(2));
    expect('hreflang="x-default"'.allMatches(sitemap), hasLength(2));
    expect(siteRobotsTxt(siteConfigDev), 'User-agent: *\nDisallow: /\n');
    final indexed = SiteConfig(
      siteUrl: Uri.parse('https://funi.example/'),
      flutterUrl: Uri.parse('https://flutter.funi.example/'),
      indexable: true,
    );
    expect(
      siteRobotsTxt(indexed),
      contains('Sitemap: https://funi.example/sitemap.xml'),
    );
  });
}
