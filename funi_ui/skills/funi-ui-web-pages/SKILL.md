---
name: funi-ui-web-pages
description: >-
  Use when a funi app or site built with package:funi_ui must be read by
  search engines, link previews and screen readers, or rendered on a
  server without moving at load: DocumentHead (funi_ui_web.dart: title,
  description, canonical, hreflang alternates, robots, Open Graph
  properties, JSON-LD), Semantics headings (h1 to h6) and labels, Link
  anchors (link.dart), image alt texts, ResponsiveGrid,
  responsiveGridColumns, ResponsiveRow and responsiveRowRuns
  (responsive.dart) in place of a layout computed
  from MediaQuery.sizeOf. Covers what each renderer does with them (the
  html document in jaspr, a Title only in Flutter). Not the server
  rendering itself: see the server skill of funi_ui_jaspr.
---

# funi_ui web pages

The html renderer writes real html: text, headings, anchors, images with
an `alt`, a `<head>`. A funi page can so be a web page a search engine
reads, as long as the widgets say what they are. Four tools, all no-ops
or near in Flutter, so the same code still runs as an app:

* `DocumentHead` (`package:funi_ui/funi_ui_web.dart`): the head of the page.
* `Semantics` (in `funi_ui.dart`): headings and labels.
* `Link` (`package:funi_ui/link.dart`): anchors.
* `ResponsiveGrid` and `ResponsiveRow`
  (`package:funi_ui/responsive.dart`): responsive layouts the browser
  computes, right before any script runs.

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_web.dart';
import 'package:funi_ui/link.dart';
import 'package:funi_ui/responsive.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DocumentHead(
      title: 'Oak table | My shop',
      description: 'A solid oak table, made to order in two sizes.',
      canonical: Uri.parse('https://example.com/tables/oak'),
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // The one <h1> of the page.
            Semantics(
              headingLevel: 1,
              child: Text('Oak table', style: text.displaySmall),
            ),
            const SizedBox(height: 24),
            ResponsiveGrid(
              minItemWidth: 280,
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final size in const ['160 cm', '200 cm'])
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Semantics(
                        headingLevel: 2,
                        child: Text(size, style: text.titleLarge),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Link(
              uri: Uri.parse('https://example.com/tables'),
              builder: (context, followLink) => followLink == null
                  ? const Text('Every table')
                  : InkWell(onTap: followLink, child: const Text('Every table')),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Guidelines

### Setup

* The packages are not on pub.dev: the shared package depends on `funi_ui`
  by git (`url: https://github.com/tekaly/funi`, `path: funi_ui`).
* What a crawler gets depends on how the page is served. A client app (an
  empty page and a script) shows these tags only once the script ran: fine
  for the tab title and for crawlers that run scripts. For a page that
  must be read without a script (most link previews), render it on a
  server with `funi_ui_jaspr` (its server skill): the same widgets, written
  as html, then hydrated.

### The head of the page

* `DocumentHead(title:, description:, canonical:, alternates:, robots:,
  meta:, properties:, jsonLd:, child:)` around the page (the screen of a
  route, or the `home`). Every field but `child` is optional.
* The deepest `DocumentHead` wins for the title, the description and each
  named meta; links and structured data add up. Put site wide defaults
  around the app and the page's own around each screen.
* `MaterialApp.title` is the title of the document until a `DocumentHead`
  gives one.
* `canonical` is an absolute `Uri`. `alternates` maps a language tag
  (`en`, `fr-CA`) or `x-default` to the absolute url of the same page in
  that language; list every language on every page, the page itself
  included.
* `robots: 'noindex'` for what must stay out of search results (a 404
  page, a staging site). Null: no robots meta.
* `meta` are `<meta name>` (`twitter:card`), `properties` are
  `<meta property>` (Open Graph: `og:title`, `og:image`, `og:url`,
  `og:type`). An `og:image` is an absolute url of a file the site serves.
* `jsonLd` is a list of schema.org objects (maps of json values), each
  written in its own `<script type="application/ld+json">`.
* Flutter: `DocumentHead` is a `Title` when `title` is given (the browser
  tab of Flutter web, the task switcher), the rest is ignored.

### Headings, labels, alt texts

* A `Text` is not a heading whatever its style: wrap it in
  `Semantics(headingLevel: 1..6, child: ...)`. html writes `<h1>` to
  `<h6>` looking exactly as the child (no margin, its font); Flutter a
  semantic header. `header: true` without a level is a level 2.
* One level 1 per page, the levels in order without a gap, as in any html
  document. An `AppBar` title is already the `<h1>` in html: a page with
  an `AppBar` starts its own headings at level 2, a page without one gives
  its title a level 1.
* `Semantics(label: ..., child: ...)` names what a text does not: an
  `aria-label` in html. An `IconButton` takes its name from `tooltip`.
* Give every meaningful image a `semanticLabel` (its `alt`); none for a
  decoration.

### Links

* What leads to another page is a `Link`, not an `onTap`: html writes an
  `<a href>` search engines follow and a visitor can open in a new tab.
  `followLink` is null there (the anchor takes the click): build
  `followLink == null ? child : InkWell(onTap: followLink, child: child)`.
* A uri with a path starting with `/` and no host, in a
  `MaterialApp.router` app, is a route of the app: its `href` is written
  in the url strategy and a click does not reload. The path strategy gives
  each screen a url a crawler can index; the hash strategy only one.

### No move at load

* A server does not know the width of the window: `MediaQuery.sizeOf`
  is 800 x 600 there, and the brightness light. A layout switched on the
  width (`width > 600 ? row : column`) is rendered for 800, then changes
  when the script starts on a phone.
* Use what css sizes by itself: `ResponsiveGrid(minItemWidth:, spacing:,
  runSpacing:, children:)` (as many columns as fit, each at least
  `minItemWidth`, the items of a row as tall as the tallest), `Wrap`,
  `Expanded` and `Flexible`, a `Container(constraints:
  BoxConstraints(maxWidth: 960))` in a `Center` for a text column.
* Never a `LayoutBuilder` in a page rendered on the server: the server
  has no box to measure and builds it for 800px (the html search
  engines read), and the page jumps when its script starts. It is
  for a client app only, and gives the width only.
* Columns of different widths (a narrow side column beside a wide
  main one on a desktop, one above the other on a phone):
  `ResponsiveRow(spacing:, runSpacing:, children: [ResponsiveRowChild(
  minWidth: 260, child: side), ResponsiveRowChild(minWidth: 360, flex: 2,
  child: main)])`. Css flex-wrap: side by side while their `minWidth`s
  and the spacing fit, the width left shared by `flex`; a child that no
  longer fits goes below, the full width. The order of the html is the
  order of the children (a screen reader, a phone: the first above).
* `responsiveGridColumns(width, minItemWidth:, spacing:)` tells the number
  of columns of a grid of that width, `responsiveRowRuns(width,
  minWidths:, flexes:, spacing:)` the runs and widths of a row, for a test
  or a page size.
* In Flutter an item of a `ResponsiveGrid` that moves to another row
  (a resize) loses its state: keep the state above the grid.
* Dark mode: the server renders the light theme; a page with a
  `darkTheme` switches when the script starts in a dark browser. Fonts:
  declare them (`MaterialApp.fonts`) so the first paint uses
  `@font-face` rules of the page.
* Give images their `width` and `height`: the box is reserved before the
  file arrives.

## Examples

### A head for every page of a site in two languages

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_web.dart';

const _site = 'https://example.com';

/// The url of the page [path] (`/`, `/about/`) in [language]: English at
/// the root, the others under their code.
Uri pageUrl(String language, String path) =>
    Uri.parse(language == 'en' ? '$_site$path' : '$_site/$language$path');

Widget pageHead({
  required String language,
  required String path,
  required String title,
  required String description,
  bool indexable = true,
  required Widget child,
}) {
  final url = pageUrl(language, path);
  return DocumentHead(
    title: title,
    description: description,
    canonical: url,
    alternates: {
      for (final other in const ['en', 'fr']) other: pageUrl(other, path),
      'x-default': pageUrl('en', path),
    },
    robots: indexable ? null : 'noindex',
    meta: const {'twitter:card': 'summary_large_image'},
    properties: {
      'og:type': 'website',
      'og:title': title,
      'og:description': description,
      'og:url': '$url',
      'og:image': '$_site/share.png',
    },
    jsonLd: [
      {
        '@context': 'https://schema.org',
        '@type': 'WebPage',
        'name': title,
        'description': description,
        'url': '$url',
        'inLanguage': language,
      },
    ],
    child: child,
  );
}
```

### A section with its heading, readable by a screen reader

```dart
import 'package:funi_ui/funi_ui_material.dart';

class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    required this.children,
    this.level = 2,
  });

  final String title;
  final int level;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        headingLevel: level,
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      const SizedBox(height: 12),
      ...children,
    ],
  );
}

/// Four marks out of five, read as one sentence.
Widget rating() => Semantics(
  label: 'Rated 4 out of 5',
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 5; i++)
        Icon(Icons.check, size: 18, color: i < 4 ? null : Colors.transparent),
    ],
  ),
);
```

### More examples

[references/examples.md](references/examples.md):
* a page laid out by the browser, and its columns in a test

## Common mistakes

* A page without any `<h1>` (or with only styled texts): no
  `Semantics(headingLevel:)`, and no `AppBar`.
* Two `<h1>`: an `AppBar` title and a `Semantics(headingLevel: 1)` in the
  body.
* Cards that are not links for a crawler: an `InkWell(onTap: () =>
  router.open(...))`. Wrap the card content in a `Link`.
* The page jumps when it loads on a phone: a layout computed from
  `MediaQuery.sizeOf(context)`; use `ResponsiveGrid`, `ResponsiveRow`,
  `Wrap` or flex children.
* A link preview shows no title or image: the page is a client app (the
  tags are written by the script), or `og:image` is a relative url.
* `canonical: Uri(path: '/about')`: search engines want an absolute url.
* The page jumps at load around a `LayoutBuilder`: the server built it
  for 800px. Pick the columns with `ResponsiveGrid` or `ResponsiveRow`
  (css).

## More

* [funi-ui-router](../funi-ui-router/SKILL.md): the urls of the screens
  and the url strategies; [funi-ui-l10n](../funi-ui-l10n/SKILL.md): the
  language of a page; [funi-ui-app](../funi-ui-app/SKILL.md): layout rules
  shared by both renderers.
* The server skill of `funi_ui_jaspr`: rendering the pages to html files.
* The README (a site rendered on a server) of
  https://github.com/tekaly/funi.
