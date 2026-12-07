import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/url_launcher.dart';
import 'package:markdown/markdown.dart' as md;

/// Called when the respondent taps a link of a [MarkdownBody]: its [text],
/// its [href] and its [title] (empty when it has none), as flutter_markdown.
typedef MarkdownTapLinkCallback =
    void Function(String text, String? href, String title);

/// The url a link of a markdown text may open: an absolute `http`,
/// `https`, `mailto` or `tel` url, null for any other [href] (a
/// `javascript:` url, a relative path, a text that does not parse). A text
/// written by someone else then never runs code in the page.
Uri? markdownLinkUri(String? href) {
  var uri = Uri.tryParse(href?.trim() ?? '');
  if (uri == null) {
    return null;
  }
  return switch (uri.scheme.toLowerCase()) {
    'http' || 'https' => uri.host.isEmpty ? null : uri,
    'mailto' || 'tel' => uri.path.isEmpty ? null : uri,
    _ => null,
  };
}

/// The styles of a [MarkdownBody], as flutter_markdown's: a style per
/// element, the spaces and the boxes of the blocks.
class MarkdownStyleSheet {
  /// A paragraph, and the text of a list item or a quote.
  final TextStyle? p;

  /// A heading of level 1.
  final TextStyle? h1;

  /// A heading of level 2.
  final TextStyle? h2;

  /// A heading of level 3.
  final TextStyle? h3;

  /// A heading of level 4.
  final TextStyle? h4;

  /// A heading of level 5.
  final TextStyle? h5;

  /// A heading of level 6.
  final TextStyle? h6;

  /// `*emphasis*`, merged on the text around.
  final TextStyle? em;

  /// `**strong**`, merged on the text around.
  final TextStyle? strong;

  /// `~~deleted~~`, merged on the text around.
  final TextStyle? del;

  /// `` `code` ``, and the text of a code block.
  final TextStyle? code;

  /// A link, merged on the text around.
  final TextStyle? a;

  /// The bullet or the number of a list item ([p] when null).
  final TextStyle? listBullet;

  /// The space between two blocks.
  final double blockSpacing;

  /// The width of the bullet column of a list.
  final double listIndent;

  /// The box of a quote.
  final BoxDecoration? blockquoteDecoration;

  /// The space inside the box of a quote.
  final EdgeInsets blockquotePadding;

  /// The box of a code block.
  final BoxDecoration? codeblockDecoration;

  /// The space inside the box of a code block.
  final EdgeInsets codeblockPadding;

  /// A style sheet; each null style keeps the text of its parent.
  const MarkdownStyleSheet({
    this.p,
    this.h1,
    this.h2,
    this.h3,
    this.h4,
    this.h5,
    this.h6,
    this.em,
    this.strong,
    this.del,
    this.code,
    this.a,
    this.listBullet,
    this.blockSpacing = 8,
    this.listIndent = 24,
    this.blockquoteDecoration,
    this.blockquotePadding = const EdgeInsets.all(8),
    this.codeblockDecoration,
    this.codeblockPadding = const EdgeInsets.all(8),
  });

  /// The styles of [theme], as flutter_markdown's `fromTheme`: the body
  /// text in `bodyMedium`, the headings from `headlineSmall` down to
  /// `titleSmall`, the links in the primary color, underlined.
  factory MarkdownStyleSheet.fromTheme(ThemeData theme) {
    var text = theme.textTheme;
    var colors = theme.colorScheme;
    return MarkdownStyleSheet(
      p: text.bodyMedium,
      h1: text.headlineSmall,
      h2: text.titleLarge,
      h3: text.titleMedium,
      h4: text.titleSmall,
      h5: text.titleSmall,
      h6: text.titleSmall,
      em: const TextStyle(fontStyle: FontStyle.italic),
      strong: const TextStyle(fontWeight: FontWeight.w700),
      del: const TextStyle(decoration: TextDecoration.lineThrough),
      code: TextStyle(
        fontFamily: 'monospace',
        backgroundColor: colors.surfaceContainerHighest,
      ),
      a: TextStyle(color: colors.primary, decoration: TextDecoration.underline),
      blockquoteDecoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          left: BorderSide(color: colors.outlineVariant, width: 4),
        ),
      ),
      codeblockDecoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
    );
  }

  /// A copy with the given values replaced.
  MarkdownStyleSheet copyWith({
    TextStyle? p,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? h4,
    TextStyle? h5,
    TextStyle? h6,
    TextStyle? em,
    TextStyle? strong,
    TextStyle? del,
    TextStyle? code,
    TextStyle? a,
    TextStyle? listBullet,
    double? blockSpacing,
    double? listIndent,
    BoxDecoration? blockquoteDecoration,
    EdgeInsets? blockquotePadding,
    BoxDecoration? codeblockDecoration,
    EdgeInsets? codeblockPadding,
  }) => MarkdownStyleSheet(
    p: p ?? this.p,
    h1: h1 ?? this.h1,
    h2: h2 ?? this.h2,
    h3: h3 ?? this.h3,
    h4: h4 ?? this.h4,
    h5: h5 ?? this.h5,
    h6: h6 ?? this.h6,
    em: em ?? this.em,
    strong: strong ?? this.strong,
    del: del ?? this.del,
    code: code ?? this.code,
    a: a ?? this.a,
    listBullet: listBullet ?? this.listBullet,
    blockSpacing: blockSpacing ?? this.blockSpacing,
    listIndent: listIndent ?? this.listIndent,
    blockquoteDecoration: blockquoteDecoration ?? this.blockquoteDecoration,
    blockquotePadding: blockquotePadding ?? this.blockquotePadding,
    codeblockDecoration: codeblockDecoration ?? this.codeblockDecoration,
    codeblockPadding: codeblockPadding ?? this.codeblockPadding,
  );

  /// The style of the heading of [level] (1 to 6).
  TextStyle? heading(int level) => switch (level) {
    1 => h1,
    2 => h2,
    3 => h3,
    4 => h4,
    5 => h5,
    _ => h6,
  };
}

/// A markdown text drawn with funi widgets, as flutter_markdown's
/// `MarkdownBody`: a column of its blocks (paragraphs, headings, lists,
/// quotes, code blocks, rules), sized to its content, no scroll of its own.
///
/// CommonMark plus `~~strikethrough~~` and bare urls made links. Html in the
/// text is shown as text, an image as its alternative text. A link opens
/// only an `http`, `https`, `mailto` or `tel` url ([markdownLinkUri]), in
/// a new tab on the web ([launchUrl]) unless [onTapLink] says otherwise;
/// any other link is plain text.
class MarkdownBody extends StatefulWidget {
  /// The markdown text.
  final String data;

  /// The styles, those of the theme ([MarkdownStyleSheet.fromTheme]) when
  /// null.
  final MarkdownStyleSheet? styleSheet;

  /// Called when a link is tapped, in place of opening it; only for the
  /// links [markdownLinkUri] accepts.
  final MarkdownTapLinkCallback? onTapLink;

  /// Draws [data] with [styleSheet].
  const MarkdownBody({
    super.key,
    required this.data,
    this.styleSheet,
    this.onTapLink,
  });

  @override
  State<MarkdownBody> createState() => _MarkdownBodyState();
}

class _MarkdownBodyState extends State<MarkdownBody> {
  late List<md.Node> _nodes;

  /// The recognizers of the links, kept from a build to the next (a
  /// renderer keeps its own by identity).
  final _recognizers = <TapGestureRecognizer>[];
  var _recognizerCount = 0;

  @override
  void initState() {
    super.initState();
    _nodes = _parse(widget.data);
  }

  @override
  void didUpdateWidget(MarkdownBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _nodes = _parse(widget.data);
    }
  }

  @override
  void dispose() {
    for (var recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  static List<md.Node> _parse(String data) => md.Document(
    // Widgets, not html: the text as typed.
    encodeHtml: false,
    inlineSyntaxes: [md.StrikethroughSyntax(), md.AutolinkExtensionSyntax()],
  ).parse(data);

  @override
  Widget build(BuildContext context) {
    var styleSheet =
        widget.styleSheet ?? MarkdownStyleSheet.fromTheme(Theme.of(context));
    _recognizerCount = 0;
    var children = _Builder(this, styleSheet).blocks(_nodes);
    // Those of links gone.
    while (_recognizers.length > _recognizerCount) {
      _recognizers.removeLast().dispose();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: _spaced(children, styleSheet.blockSpacing),
    );
  }

  /// The recognizer of the next link of the build, opening [uri].
  TapGestureRecognizer _recognizer(String text, String href, String title) {
    TapGestureRecognizer recognizer;
    if (_recognizerCount < _recognizers.length) {
      recognizer = _recognizers[_recognizerCount];
    } else {
      recognizer = TapGestureRecognizer();
      _recognizers.add(recognizer);
    }
    _recognizerCount++;
    recognizer.onTap = () {
      var onTapLink = widget.onTapLink;
      if (onTapLink != null) {
        onTapLink(text, href, title);
      } else {
        var uri = markdownLinkUri(href);
        if (uri != null) {
          launchUrl(uri);
        }
      }
    };
    return recognizer;
  }
}

/// [children] with a space of [spacing] between each.
List<Widget> _spaced(List<Widget> children, double spacing) => [
  for (var i = 0; i < children.length; i++) ...[
    if (i > 0) SizedBox(height: spacing),
    children[i],
  ],
];

/// The inline elements, those drawn in a paragraph.
const _inlineTags = {'em', 'strong', 'del', 'code', 'a', 'br', 'img', 'span'};

bool _isInline(md.Node node) =>
    node is md.Text ||
    node is md.UnparsedContent ||
    (node is md.Element && _inlineTags.contains(node.tag));

/// Builds the widgets of the nodes of one build.
class _Builder {
  final _MarkdownBodyState state;
  final MarkdownStyleSheet styles;

  _Builder(this.state, this.styles);

  /// The blocks of [nodes]; a run of inline nodes (a tight list item) is a
  /// paragraph.
  List<Widget> blocks(List<md.Node> nodes) {
    var widgets = <Widget>[];
    var inline = <md.Node>[];
    void flush() {
      if (inline.isNotEmpty) {
        widgets.add(_paragraph(inline, styles.p));
        inline = [];
      }
    }

    for (var node in nodes) {
      if (_isInline(node)) {
        inline.add(node);
      } else {
        flush();
        var widget = _block(node as md.Element);
        if (widget != null) {
          widgets.add(widget);
        }
      }
    }
    flush();
    return widgets;
  }

  Widget? _block(md.Element element) {
    var children = element.children ?? const <md.Node>[];
    switch (element.tag) {
      case 'p':
        return _paragraph(children, styles.p);
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        var level = int.parse(element.tag.substring(1));
        return Semantics(
          headingLevel: level,
          child: _paragraph(children, styles.heading(level)),
        );
      case 'ul' || 'ol':
        return _list(element);
      case 'blockquote':
        return Container(
          decoration: styles.blockquoteDecoration,
          padding: styles.blockquotePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: _spaced(blocks(children), styles.blockSpacing),
          ),
        );
      case 'pre':
        var code = element.textContent;
        return Container(
          decoration: styles.codeblockDecoration,
          padding: styles.codeblockPadding,
          child: Text(
            code.endsWith('\n') ? code.substring(0, code.length - 1) : code,
            style: styles.p?.merge(styles.code) ?? styles.code,
          ),
        );
      case 'hr':
        return const Divider();
      default:
        // An element this version does not draw (a footnote): its text.
        var text = element.textContent.trim();
        return text.isEmpty ? null : Text(text, style: styles.p);
    }
  }

  Widget _list(md.Element list) {
    var ordered = list.tag == 'ol';
    var number = int.tryParse(list.attributes['start'] ?? '') ?? 1;
    var bulletStyle = styles.listBullet ?? styles.p;
    var items = <Widget>[];
    for (var item in list.children ?? const <md.Node>[]) {
      if (item is! md.Element || item.tag != 'li') {
        continue;
      }
      items.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: styles.listIndent,
              child: Text(ordered ? '${number++}.' : '•', style: bulletStyle),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: _spaced(
                  blocks(item.children ?? const <md.Node>[]),
                  styles.blockSpacing,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: _spaced(items, styles.blockSpacing / 2),
    );
  }

  Widget _paragraph(List<md.Node> nodes, TextStyle? style) =>
      Text.rich(TextSpan(children: spans(nodes)), style: style);

  /// The spans of the inline [nodes].
  List<InlineSpan> spans(List<md.Node> nodes) => [
    for (var node in nodes) ?_span(node),
  ];

  InlineSpan? _span(md.Node node) {
    if (node is! md.Element) {
      // A soft line break is a space, as in html.
      var text = node.textContent.replaceAll('\n', ' ');
      return text.isEmpty ? null : TextSpan(text: text);
    }
    var children = node.children ?? const <md.Node>[];
    switch (node.tag) {
      case 'em':
        return TextSpan(style: styles.em, children: spans(children));
      case 'strong':
        return TextSpan(style: styles.strong, children: spans(children));
      case 'del':
        return TextSpan(style: styles.del, children: spans(children));
      case 'code':
        return TextSpan(text: node.textContent, style: styles.code);
      case 'br':
        return const TextSpan(text: '\n');
      case 'img':
        var alt = node.attributes['alt'] ?? '';
        return alt.isEmpty ? null : TextSpan(text: alt);
      case 'a':
        var href = node.attributes['href'];
        if (markdownLinkUri(href) == null) {
          // Not a link it may open: its text.
          return TextSpan(children: spans(children));
        }
        var text = node.textContent;
        // The recognizer on the text of the span itself: its children
        // would not be links (a link holding an emphasis is drawn plain).
        return TextSpan(
          text: text,
          style: styles.a,
          recognizer: state._recognizer(
            text,
            href!,
            node.attributes['title'] ?? '',
          ),
        );
      default:
        return TextSpan(children: spans(children));
    }
  }
}
