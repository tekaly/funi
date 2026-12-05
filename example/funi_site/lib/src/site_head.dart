import 'package:funi_ui/funi_ui.dart';
import 'package:funi_ui/funi_ui_web.dart';

import 'site_config.dart';
import 'site_copy.dart';

/// The size of the share images (Open Graph): `og/<lang>.png`.
const siteShareImageWidth = 1200;

/// Its height.
const siteShareImageHeight = 630;

/// The head of the page of [lang] around [child]: its title and
/// description, its canonical url and the other language, the Open Graph
/// tags of link previews, the structured data (the page, its questions).
/// `noindex` while [SiteConfig.indexable] is false.
DocumentHead siteHead({
  required SiteLang lang,
  required SiteConfig config,
  required Widget child,
}) {
  final copy = SiteCopy.of(lang);
  final url = config.pageUrl(lang);
  return DocumentHead(
    title: copy.title,
    description: copy.description,
    canonical: url,
    alternates: {
      for (final other in SiteLang.values) other.code: config.pageUrl(other),
      'x-default': config.pageUrl(SiteLang.en),
    },
    robots: config.indexable ? null : 'noindex',
    meta: const {'twitter:card': 'summary_large_image'},
    properties: {
      'og:type': 'website',
      'og:site_name': 'funi',
      'og:title': copy.title,
      'og:description': copy.description,
      'og:url': '$url',
      'og:locale': lang.ogLocale,
      'og:locale:alternate': lang.other.ogLocale,
      'og:image': '${config.shareImageUrl(lang)}',
      'og:image:width': '$siteShareImageWidth',
      'og:image:height': '$siteShareImageHeight',
      'og:image:alt': copy.heroTitle,
    },
    jsonLd: [sitePageJsonLd(lang, config), siteQuestionsJsonLd(lang)],
    child: child,
  );
}

/// The head of the 404 page: its title, never indexed.
DocumentHead siteNotFoundHead({required Widget child}) => DocumentHead(
  title: siteCopyEn.notFoundTitle,
  robots: 'noindex',
  child: child,
);

/// The page of [lang] as schema.org data: a page about funi, by Tekartik.
Map<String, Object?> sitePageJsonLd(SiteLang lang, SiteConfig config) {
  final copy = SiteCopy.of(lang);
  return {
    '@context': 'https://schema.org',
    '@type': 'WebPage',
    'name': copy.title,
    'description': copy.description,
    'url': '${config.pageUrl(lang)}',
    'inLanguage': lang.code,
    'about': {
      '@type': 'SoftwareApplication',
      'name': 'funi',
      'applicationCategory': 'DeveloperApplication',
      'operatingSystem': 'Web, Android, iOS, Linux, macOS, Windows',
      'description': copy.heroText,
    },
    'publisher': {
      '@type': 'Organization',
      'name': 'Tekartik',
      'url': '$tekartikUrl',
    },
  };
}

/// The questions of the page of [lang] as schema.org data.
Map<String, Object?> siteQuestionsJsonLd(SiteLang lang) => {
  '@context': 'https://schema.org',
  '@type': 'FAQPage',
  'inLanguage': lang.code,
  'mainEntity': [
    for (final (:question, :answer) in SiteCopy.of(lang).questions)
      {
        '@type': 'Question',
        'name': question,
        'acceptedAnswer': {'@type': 'Answer', 'text': answer},
      },
  ],
};
