# funi_markdown

Markdown for [funi_ui](../funi_ui), as flutter_markdown: `MarkdownBody`
draws a markdown text with funi widgets, so the same text shows in a
Flutter app (`funi_ui_flutter`) and in an html page (`funi_ui_jaspr`).

One of the packages of [funi](https://github.com/tekaly/funi).
Experimental, not on pub.dev.

## Setup

```yaml
dependencies:
  funi_markdown:
    git:
      url: https://github.com/tekaly/funi
      path: funi_markdown
```

## Use

```dart
import 'package:funi_markdown/funi_markdown.dart';

MarkdownBody(
  data: '**Bienvenue** ! Voir [le programme](https://example.com/programme).',
  // The styles of the theme, the paragraphs larger.
  styleSheet: MarkdownStyleSheet.fromTheme(
    Theme.of(context),
  ).copyWith(p: Theme.of(context).textTheme.bodyLarge),
);
```

- **What it draws**: CommonMark (headings, paragraphs, `*emphasis*`,
  `**strong**`, `` `code` ``, links, bullet and numbered lists, nested,
  quotes, code blocks, rules) plus `~~strikethrough~~` and bare urls made
  links. A heading is a heading for screen readers and search engines
  (`<h1>`... in html). The parser is package:markdown, the one of
  flutter_markdown.
- **What it does not**: html in the text is shown as text (no element of
  it reaches the page), an image as its alternative text, no tables.
- **Links**: only an absolute `http`, `https`, `mailto` or `tel` url opens
  (`markdownLinkUri`); any other one (`javascript:`, a relative path) is
  plain text. A tap opens it with funi's `launchUrl`
  (`package:funi_ui/url_launcher.dart`: a new tab on the web, the browser
  of the device in Flutter), or calls `onTapLink` when given.
- **Layout**: a column of the blocks, sized to its content, no scroll of
  its own (put it in a `SingleChildScrollView` or a list). The text is not
  selectable in Flutter (no `SelectionArea` in funi), it is in html.
