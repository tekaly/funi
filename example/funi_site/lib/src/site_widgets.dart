import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/link.dart';
import 'package:funi_ui/responsive.dart';

import 'site_scope.dart';
import 'site_style.dart';

/// The wordmark: "funi", the dot of its `i` split in two, the blue of
/// Flutter and the orange of html: one app, two renderers.
class Wordmark extends StatelessWidget {
  /// Creates the wordmark, its letters [size] high.
  const Wordmark({super.key, this.size = 112});

  /// The font size of the letters.
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    final letters = style.wordmark(size);
    final dot = size * 0.16;
    return Semantics(
      label: 'funi',
      child: Padding(
        // The f rises above its line box.
        padding: EdgeInsets.only(top: size * 0.1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('fun', style: letters),
            SizedBox(width: size * 0.02),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RendererDot(style.flutterBlue, size: dot),
                    SizedBox(width: dot * 0.2),
                    RendererDot(style.htmlOrange, size: dot),
                  ],
                ),
                // A dotless i.
                Text('ı', style: letters),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A round dot of a renderer's color.
class RendererDot extends StatelessWidget {
  /// Creates a dot of [color].
  const RendererDot(this.color, {super.key, this.size = 10});

  /// Its color.
  final Color color;

  /// Its diameter.
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(size / 2),
    ),
  );
}

/// An underlined link: an `<a href>` in html (search engines follow it),
/// url_launcher's `Link` on Flutter.
class TextLink extends StatelessWidget {
  /// Creates a link to [uri].
  const TextLink(
    this.label,
    this.uri, {
    super.key,
    this.style,
    this.target = LinkTarget.defaultTarget,
  });

  /// Its text.
  final String label;

  /// Its page.
  final Uri uri;

  /// Its text style (the body by default).
  final TextStyle? style;

  /// Where the page opens.
  final LinkTarget target;

  @override
  Widget build(BuildContext context) {
    final site = SiteStyle.of(context);
    final text = Text(
      label,
      style: (style ?? site.body).copyWith(
        color: site.ink,
        decoration: TextDecoration.underline,
        decorationColor: site.ink2,
      ),
    );
    return Link(
      uri: uri,
      target: target,
      builder: (context, followLink) =>
          followLink == null ? text : InkWell(onTap: followLink, child: text),
    );
  }
}

/// The link to the other language: the page of its url (html), or the
/// language switched in place (Flutter).
class LanguageLink extends StatelessWidget {
  /// Creates the link.
  const LanguageLink({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SiteScope.of(context);
    final style = SiteStyle.of(context);
    final other = scope.lang.other;
    final label = scope.copy.otherLanguage;
    final onLanguage = scope.onLanguage;
    if (onLanguage != null) {
      return InkWell(
        onTap: () => onLanguage(other),
        child: Text(
          label,
          style: style.label.copyWith(decoration: TextDecoration.underline),
        ),
      );
    }
    // Relative to the <base href> of the site: `fr/`, `./`.
    return TextLink(
      label,
      Uri.parse(other.path.isEmpty ? './' : other.path),
      style: style.label,
    );
  }
}

/// A white card with a line around it.
class SiteCard extends StatelessWidget {
  /// Creates a card around [child].
  const SiteCard({super.key, required this.child});

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: style.card,
        border: Border.all(color: style.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

/// A block of code, ink on the sunk surface.
class CodeBlock extends StatelessWidget {
  /// Creates a block of [code].
  const CodeBlock(this.code, {super.key});

  /// The code, its lines short enough for a phone.
  final String code;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: style.sunk,
        border: Border.all(color: style.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A line per Text: no wrap inside a line on either side.
          for (final line in code.split('\n'))
            Text(line.isEmpty ? ' ' : line, style: style.code),
        ],
      ),
    );
  }
}

/// A line of code in the text.
class CodeChip extends StatelessWidget {
  /// Creates a chip of [code].
  const CodeChip(this.code, {super.key});

  /// The code.
  final String code;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: style.sunk,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(code, style: style.code),
    );
  }
}

/// A section of the page: its heading (an `<h2>`), an optional text, its
/// content.
class SiteSection extends StatelessWidget {
  /// Creates a section.
  const SiteSection({
    super.key,
    required this.title,
    this.text,
    required this.child,
  });

  /// The heading.
  final String title;

  /// A text under the heading.
  final String? text;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    final text = this.text;
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(headingLevel: 2, child: Text(title, style: style.h2)),
          if (text != null) ...[
            const SizedBox(height: 8),
            TextColumn(child: Text(text, style: style.body)),
          ],
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

/// The width of a line of text that reads well (about 70 characters).
const siteTextWidth = 680.0;

/// [child] no wider than [siteTextWidth], at the start.
class TextColumn extends StatelessWidget {
  /// Limits [child].
  const TextColumn({super.key, required this.child});

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(
        child: Container(
          constraints: const BoxConstraints(maxWidth: siteTextWidth),
          child: child,
        ),
      ),
    ],
  );
}

/// The narrowest a card gets: three in a row on a wide screen, two on a
/// tablet, one on a phone.
const siteCardMinWidth = 300.0;

/// Items in as many columns as fit, filling their rows, the items of a row
/// as tall as the tallest: a css grid, laid out the same before and after
/// the script (no layout shift once hydrated).
class ItemGrid extends StatelessWidget {
  /// Creates the grid of [children].
  const ItemGrid({
    super.key,
    required this.children,
    this.minItemWidth = siteCardMinWidth,
  });

  /// The items.
  final List<Widget> children;

  /// The narrowest an item gets (but alone on a phone).
  final double minItemWidth;

  @override
  Widget build(BuildContext context) => ResponsiveGrid(
    minItemWidth: minItemWidth,
    spacing: 16,
    runSpacing: 16,
    children: children,
  );
}
