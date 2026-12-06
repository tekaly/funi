# Sylvora: the phase 1 demo

Sylvora is a **fictional** nature and culture place, a tiers-lieu in an
old spinning mill by a river: a shared garden and its seed library,
workshops (wood, ceramics, repair), artists in residence, a canteen,
concerts and work days. Its app drives funi phase 1 (layout and content):
the home, the news list, a news article and the menu, written once in
`example/funi_sylvora` and run by `example/funi_sylvora_flutter_app` and
`example/funi_sylvora_jaspr_app` (one line each). Its name, colors (forest
greens, a sun yellow), texts, news, dates and images are its own, no real
place's, and every news screen says it is imaginary.

Live:

- jaspr: https://funi-sylvora.wannahub.net/ (dev build:
  https://tkhostelio-dev.web.app/exp/funi_ui_jaspr_sylvora/)
- Flutter (wasm): https://funi-sylvora-flutter.wannahub.net/ (dev build:
  https://tkhostelio-dev.web.app/exp/funi_ui_flutter_sylvora/)
- the images: https://tkhostelio-dev.web.app/exp/funi_sylvora_media/

## What it does

- **content**: bundled (`lib/src/demo.dart`, `sylvoraDemoContent`): five
  news (the seed library, the app poster, a year of work at the mill, a
  dry stone wall work day, the 2027 residencies; four tags, "Résidences"
  for the filter), five dates (a work day, a solstice concert, a ceramics
  course, a seed swap, the nature festival; until May 2027, so the home
  keeps two next dates); no server, nothing to configure for a local web run.
  `SylvoraRemoteRepository` reads the same model from json files
  (`content/news.json`, `events.json`, `home.json`) with `package:http`, for
  a real deployment;
- **images**: drawn for the demo, svg sources and their WebP rendering in
  `example/funi_sylvora/media` (see its README), served as a static
  folder (`dart run tool/build_media.dart` builds it in `build/media`, to
  host at the `sylvoraMediaUrl` of the apps); the logo, the frame of the
  app, is an asset of the package instead (`lib/assets/logo.webp`,
  `Image.asset`), bundled in both apps;
- **home**: the top bar (logo, name, refresh and notification buttons), the
  banner (the mill by the river), the six quick access tiles (Actualités,
  Calendrier, Le lieu, Venir, Les ateliers, Résidences; two columns, equal
  heights), "À la une" (the two latest news), "Les prochaines dates" (the next two dates),
  the green help card ("Envie de passer ?", gradient; to the agenda and
  the way there), the footer note;
- **news**: heading, the notice, the tag filter pills (from the tags of the
  news), the news cards (cover or icon, date, tag chip, title, summary,
  "Lire l'article"), a `ListView.builder` (the cards built as they come
  into view);
- **article**: back button, chip, date, title, summary, cover, divider, the
  body html turned into headings, paragraphs (`Text.rich`: bold, italic,
  links to the other screens of the app) and images (a small tokenizer in
  Dart, no html widget), "Toutes les actualités";
- **menu**: every section as list tiles (`ListTile`: an icon, a title, a
  subtitle, a chevron; "À Sylvora": news, agenda, the place, visit;
  "Activités": workshops, residencies, support the place, and "Location de
  salles" disabled, to come), the "À propos" card with a link to the seed
  library article;
- **theme**: light and dark (`SylvoraPalette`, a theme extension of the
  two `ThemeData`, its text styles and shadows read from the context:
  `context.palette`, `context.texts`), the brightness of the device by
  default, Automatique / Clair / Sombre in the menu (kept in the browser
  on jaspr);
- the bottom tab bar (Accueil, Actus, Agenda, Le lieu, Venir, Menu); the
  screens not written show "Pas encore porté";
- **wide windows** (840 px and more, Material's expanded width): a drawer
  on the whole height replaces the bottom bar (the logo, the six tabs, a
  "Comment venir" card at its bottom), the top bar over the screen only,
  the content of each screen at most 920 px wide and centered (by the
  padding of its list: the scroll bar stays at the edge); `MediaQuery`
  width, so a resize switches it (2026-12-04);
- **urls**: each screen has its own (`/`, `/actualites`,
  `/actualites/<id>`, `/menu`, `/agenda`, `/le-lieu`, `/venir`,
  `/ateliers`, `/residences`, `/soutenir`, `/notifications`; the path url
  strategy since 2026-12-04, hash urls before); the app opens at the url it is given, each screen pushes
  its url, the browser back and forward buttons move between screens, an
  unknown url opens the home (`SylvoraRouterDelegate`,
  `SylvoraRouteParser`, `MaterialApp.router`).

## Measured

- jaspr client build: 317 KB of js, 102 KB gzip with the rich text, the
  list tiles, the router, the assets, the lazy list and two languages
  (300 / 96 KB before the languages, 295 / 94 KB before the assets and the
  lazy list; 2026-12-02: 270 KB / 87 KB; the counter: 171 KB / 58
  KB; the http client is not in it, the app does not reach it); 203 KB
  transferred on the first load of the home, fonts and images included.
  The Flutter wasm build of the same code: 2.49 MB.
- Headless Chrome at 390px, both deployed sites (home, news, article): the
  same layout within a few pixels (Roboto both sides then, the bold text
  a little heavier in the browser; in Poppins since 2026-12-05); no
  console error.
- Tests: the flow home → article → news → "Résidences" filter → a
  placeholder tab → home, with flutter_test (390×844 phone) and jaspr_test;
  the drawer at 1280×800 then a phone again (flutter_test);
  the demo content rendered by default (jaspr) and checked (ids, image
  urls, article blocks, upcoming dates until May 2027).

## Gaps (each one a funi feature to come)

| A full app would have | the demo | funi phase |
|---|---|---|
| its own font | done: Poppins, served with the app (`MaterialApp.fonts`, `example/funi_demo_fonts`) | 4 (theme, fonts) |
| French and English | done: the language of the browser or the device, or the menu's choice (kept in the browser on jaspr); the news stay in French | 4 (localization, design.md §11) |
| bold and links inside a paragraph | done: bold, italic, links to the app's screens; external links plain text | 1 (rich text), 3 (Link) |
| a search field on the news | not shown | 2 (TextField, in funi since 2026-12-03) |
| external links, mailto, tel, pdf attachments, videos | not shown | 3 (Link), 4 (escape hatch) |
| urls, browser back | done (back and forward; hash urls at first, path urls since 2026-12-04); no page stack, the article has its own back button | 3 (Navigator pages) |
| desktop layout (max width, side navigation) | done 2026-12-04: from 840 px a drawer replaces the bottom bar, the content is centered | 4 (MediaQuery) |
| notification dot, unread count | not shown | 1 (Stack/Positioned, in funi since 2026-12-03) |
| decorative circles of the help card | not shown | 1 (Stack, in funi since 2026-12-03) |
| the other screens (agenda, the place, visit, workshops...) | placeholder (the menu is done) | 2, 3 |
