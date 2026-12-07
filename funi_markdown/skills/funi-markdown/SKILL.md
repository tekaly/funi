---
name: funi-markdown
description: >-
  Use when a funi app (package:funi_ui, rendered by Flutter or jaspr) has
  to show a markdown text (a welcome, a description, an information, a
  page written by a user): MarkdownBody (data, styleSheet, onTapLink),
  MarkdownStyleSheet (fromTheme, copyWith, p, h1-h6, em, strong, del,
  code, a, blockSpacing, listIndent, quote and code block boxes),
  markdownLinkUri (the urls a link may open), and funi's launchUrl
  (package:funi_ui/url_launcher.dart). Covers what it draws (CommonMark,
  strikethrough, bare urls), what it shows as text (html, images) and the
  links it refuses (javascript:, relative).
---

# funi_markdown

The funi twin of flutter_markdown's `MarkdownBody`: a markdown text as
funi widgets, the same in Flutter and in html.

```dart
import 'package:funi_markdown/funi_markdown.dart';
import 'package:funi_ui/funi_ui_material.dart';

class Welcome extends StatelessWidget {
  const Welcome({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return MarkdownBody(
      data: text,
      styleSheet: MarkdownStyleSheet.fromTheme(
        theme,
      ).copyWith(p: theme.textTheme.bodyLarge),
    );
  }
}
```

## The api

- `MarkdownBody({required String data, MarkdownStyleSheet? styleSheet,
  MarkdownTapLinkCallback? onTapLink})`: a `Column` of the blocks
  (stretched, sized to its content). Parses `data` again only when it
  changes.
- `MarkdownStyleSheet.fromTheme(ThemeData)`: `p` in `bodyMedium`, `h1`
  `headlineSmall`, `h2` `titleLarge`, `h3` `titleMedium`, `h4`-`h6`
  `titleSmall`, links in the primary color underlined, code in monospace
  on `surfaceContainerHighest`, quotes with a left bar. `copyWith` to
  change some; `listBullet` falls back to `p`.
- `MarkdownTapLinkCallback = void Function(String text, String? href,
  String title)`: called in place of opening the link.
- `markdownLinkUri(String? href)`: the `Uri` a link opens, null for
  anything but an absolute `http`, `https`, `mailto` or `tel` url.
- funi's `launchUrl(Uri, {String? webOnlyWindowName})` (funi_ui, as
  url_launcher's): a new tab without access to the page on the web
  (`mailto:`/`tel:` in the page), url_launcher in Flutter, refuses
  `javascript:`; in memory on the VM (`FuniMemoryPlatformServices
  .launchedUrls` in tests).

## Rules

- A text written by someone else is safe to show: html is text, never
  elements; only the urls of `markdownLinkUri` become links.
- A link's emphasis is dropped (`[**x**](url)` is a plain link): funi's
  `TextSpan` recognizer covers its own text only.
- No tables, no images (their alt text), no footnotes (their text), no
  selection in Flutter.
- Tests: draw it with `funiUiJaspr.component(...)` under jaspr_test on the
  VM (`test/markdown_body_test.dart`): headings are `h1`..`h6`, a link is
  a `span` with `role=link`.
