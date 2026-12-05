/// The blocks of an article: its html read as headings, paragraphs (runs
/// of bold, italic and linked text) and images.
library;

/// A block of an article.
sealed class ArticleBlock {
  const ArticleBlock();
}

/// A heading (`h1` to `h6`).
class ArticleHeading extends ArticleBlock {
  /// Creates a heading.
  const ArticleHeading(this.text);

  /// The text.
  final String text;

  @override
  bool operator ==(Object other) =>
      other is ArticleHeading && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'ArticleHeading($text)';
}

/// A run of a paragraph: text in one style.
class ArticleRun {
  /// Creates a run.
  const ArticleRun(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.link,
  });

  /// The text, its line breaks as `\n`.
  final String text;

  /// Whether it is bold (`strong`, `b`).
  final bool bold;

  /// Whether it is italic (`em`, `i`).
  final bool italic;

  /// The target of the link around it (its `href`), null when none.
  final String? link;

  /// Whether [other] has the same style.
  bool sameStyle(ArticleRun other) =>
      other.bold == bold && other.italic == italic && other.link == link;

  /// This style with [text].
  ArticleRun withText(String text) =>
      ArticleRun(text, bold: bold, italic: italic, link: link);

  @override
  bool operator ==(Object other) =>
      other is ArticleRun && other.text == text && sameStyle(other);

  @override
  int get hashCode => Object.hash(text, bold, italic, link);

  @override
  String toString() => [
    'ArticleRun($text',
    if (bold) ', bold',
    if (italic) ', italic',
    if (link != null) ', link: $link',
    ')',
  ].join();
}

/// A paragraph: runs of text, its line breaks as `\n`.
class ArticleParagraph extends ArticleBlock {
  /// Creates a paragraph.
  const ArticleParagraph(this.runs);

  /// A paragraph of plain text.
  ArticleParagraph.plain(String text) : runs = [ArticleRun(text)];

  /// The runs, two neighbors of different styles.
  final List<ArticleRun> runs;

  /// The text, without the styles.
  String get text => runs.map((run) => run.text).join();

  @override
  bool operator ==(Object other) =>
      other is ArticleParagraph && sameRuns(other.runs, runs);

  @override
  int get hashCode => Object.hashAll(runs);

  @override
  String toString() => 'ArticleParagraph($runs)';
}

/// Whether [a] and [b] are the same runs.
bool sameRuns(List<ArticleRun> a, List<ArticleRun> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// An image.
class ArticleImage extends ArticleBlock {
  /// Creates an image.
  const ArticleImage(this.src, {this.alt = ''});

  /// The absolute url.
  final String src;

  /// The description.
  final String alt;

  @override
  bool operator ==(Object other) =>
      other is ArticleImage && other.src == src && other.alt == alt;

  @override
  int get hashCode => Object.hash(src, alt);

  @override
  String toString() => 'ArticleImage($src)';
}

const _blockTags = {
  'p',
  'div',
  'figure',
  'figcaption',
  'blockquote',
  'li',
  'ul',
  'ol',
  'section',
  'article',
};

final _tag = RegExp(r'<(/?)([a-zA-Z][a-zA-Z0-9]*)([^>]*)>|<!--.*?-->');
final _attribute = RegExp(r'''([a-zA-Z-]+)\s*=\s*("([^"]*)"|'([^']*)')''');

/// Reads the blocks of [html], its relative image urls resolved against
/// [base] (the links are kept as written).
List<ArticleBlock> articleBlocks(String html, {required Uri base}) {
  final blocks = <ArticleBlock>[];
  var runs = <ArticleRun>[];
  var heading = false;
  var bold = 0;
  var italic = 0;
  final links = <String>[];

  void write(String text) {
    if (text.isNotEmpty) {
      runs.add(
        ArticleRun(
          text,
          bold: bold > 0,
          italic: italic > 0,
          link: links.isEmpty ? null : links.last,
        ),
      );
    }
  }

  void flush() {
    final value = _collapse(runs);
    runs = [];
    if (value.isNotEmpty) {
      blocks.add(
        heading
            ? ArticleHeading(value.map((run) => run.text).join())
            : ArticleParagraph(value),
      );
    }
    heading = false;
  }

  var index = 0;
  for (final match in _tag.allMatches(html)) {
    write(_decode(html.substring(index, match.start)));
    index = match.end;
    final name = match[2]?.toLowerCase();
    if (name == null) {
      continue; // a comment
    }
    final closing = match[1] == '/';
    if (name == 'br') {
      write('\n');
    } else if (name == 'strong' || name == 'b') {
      bold = closing ? (bold - 1).clamp(0, bold) : bold + 1;
    } else if (name == 'em' || name == 'i') {
      italic = closing ? (italic - 1).clamp(0, italic) : italic + 1;
    } else if (name == 'a') {
      if (closing) {
        if (links.isNotEmpty) {
          links.removeLast();
        }
      } else {
        links.add(_attributes(match[3] ?? '')['href'] ?? '');
      }
    } else if (name == 'img') {
      final attributes = _attributes(match[3] ?? '');
      final src = Uri.tryParse(attributes['src'] ?? '');
      if (src != null) {
        flush();
        final resolved = base.resolveUri(src);
        if (resolved.isScheme('https') || resolved.isScheme('http')) {
          blocks.add(
            ArticleImage(resolved.toString(), alt: attributes['alt'] ?? ''),
          );
        }
      }
    } else if (RegExp(r'^h[1-6]$').hasMatch(name)) {
      flush();
      heading = !closing;
    } else if (_blockTags.contains(name)) {
      flush();
    }
  }
  write(_decode(html.substring(index)));
  flush();
  return blocks;
}

Map<String, String> _attributes(String text) => {
  for (final match in _attribute.allMatches(text))
    match[1]!.toLowerCase(): _decode(match[3] ?? match[4] ?? ''),
};

bool _isSpace(String char) =>
    char == ' ' || char == '\t' || char == '\r' || char == '\f';

/// The runs with the html white space collapsed (a sequence of spaces is
/// one space, in the style of its first one, none at the start or the end
/// of a line), the line breaks kept, the neighbors of the same style
/// merged; the empty runs dropped.
List<ArticleRun> _collapse(List<ArticleRun> runs) {
  final collapsed = <ArticleRun>[];
  final buffer = StringBuffer();
  ArticleRun? style;
  void add(String text, ArticleRun from) {
    final current = style;
    if (current != null && !current.sameStyle(from)) {
      collapsed.add(current.withText(buffer.toString()));
      buffer.clear();
    }
    style = from;
    buffer.write(text);
  }

  ArticleRun? space;
  var lineStart = true;
  for (final run in runs) {
    for (final char in run.text.split('')) {
      if (char == '\n') {
        space = null;
        if (style != null) {
          add('\n', run);
        }
        lineStart = true;
      } else if (_isSpace(char)) {
        if (!lineStart) {
          space ??= run;
        }
      } else {
        if (space != null) {
          add(' ', space);
          space = null;
        }
        add(char, run);
        lineStart = false;
      }
    }
  }
  final last = style;
  if (last != null) {
    collapsed.add(last.withText(buffer.toString()));
  }
  // No line break at the end.
  while (collapsed.isNotEmpty) {
    final run = collapsed.removeLast();
    final text = run.text.replaceFirst(RegExp(r'\n+$'), '');
    if (text.isNotEmpty) {
      collapsed.add(run.withText(text));
      break;
    }
  }
  return collapsed;
}

final _entity = RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);');

const _entities = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
  'rsquo': '’',
  'lsquo': '‘',
  'ldquo': '“',
  'rdquo': '”',
  'laquo': '«',
  'raquo': '»',
  'hellip': '…',
  'ndash': '–',
  'mdash': '—',
  'euro': '€',
};

/// The text of html [text]: the entities decoded, the raw line breaks as
/// spaces (only `<br>` breaks a line).
String _decode(String text) =>
    text.replaceAll('\n', ' ').replaceAllMapped(_entity, (match) {
      final name = match[1]!;
      if (name.startsWith('#x')) {
        return String.fromCharCode(int.parse(name.substring(2), radix: 16));
      }
      if (name.startsWith('#')) {
        return String.fromCharCode(int.parse(name.substring(1)));
      }
      return _entities[name] ?? match[0]!;
    });
