import 'package:funi_ui/funi_ui_material.dart';

import 'article.dart';
import 'format.dart';
import 'l10n.dart';
import 'model.dart';
import 'navigation.dart';
import 'style.dart';

/// A white rounded surface with the border and the shadow of the cards,
/// tappable when [onTap] is set (the ink below the child).
class SylvoraSurface extends StatelessWidget {
  /// Creates a surface.
  const SylvoraSurface({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 17,
    this.padding = const EdgeInsets.all(17),
    this.color,
    this.borderColor,
    this.shadow = true,
    this.minHeight,
  });

  /// The content.
  final Widget child;

  /// Called on a tap.
  final VoidCallback? onTap;

  /// The corners.
  final double radius;

  /// The space around [child].
  final EdgeInsets padding;

  /// The background, the surface of the palette by default.
  final Color? color;

  /// The border, the line of the palette by default.
  final Color? borderColor;

  /// Whether it casts the card shadow.
  final bool shadow;

  /// The minimum height.
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final palette = context.palette;
    final minHeight = this.minHeight;
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadow ? sylvoraShadow(context.palette) : null,
      ),
      child: Material(
        color: color ?? palette.surface,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Container(
            padding: padding,
            constraints: minHeight == null
                ? null
                : BoxConstraints(minHeight: minHeight),
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(color: borderColor ?? palette.line),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The kinds of buttons.
enum SylvoraButtonKind {
  /// Green, white text.
  primary,

  /// White, green text and border.
  outline,

  /// Light grey.
  neutral,

  /// Yellow (the help of the home screen).
  yellow,

  /// White, dark green text.
  white,

  /// Green text only.
  link,
}

/// A button: a label and an optional icon.
class SylvoraButton extends StatelessWidget {
  /// Creates a button.
  const SylvoraButton({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = SylvoraButtonKind.outline,
    this.leading,
    this.trailing,
    this.small = false,
  });

  /// The text.
  final String label;

  /// Called on a tap.
  final VoidCallback? onTap;

  /// The look.
  final SylvoraButtonKind kind;

  /// The icon before the label.
  final IconData? leading;

  /// The icon after the label.
  final IconData? trailing;

  /// The small size.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (background, foreground, border) = switch (kind) {
      SylvoraButtonKind.primary => (palette.primary, palette.onPrimary, null),
      SylvoraButtonKind.outline => (
        palette.surface,
        palette.primary,
        palette.outline,
      ),
      SylvoraButtonKind.neutral => (palette.neutral, palette.text, null),
      SylvoraButtonKind.yellow => (
        palette.highlight,
        palette.onHighlight,
        null,
      ),
      SylvoraButtonKind.white => (
        Colors.white,
        SylvoraPalette.light.primaryStrong,
        null,
      ),
      SylvoraButtonKind.link => (Colors.transparent, palette.primary, null),
    };
    final link = kind == SylvoraButtonKind.link;
    final fontSize = link ? 13.4 : (small ? 12.5 : 13.8);
    final iconSize = small || link ? 16.0 : 18.0;
    final radius = BorderRadius.circular(link ? 6 : 12);
    final leading = this.leading;
    final trailing = this.trailing;
    return Material(
      color: background,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: link ? 0 : (small ? 35 : 43)),
          padding: link
              ? const EdgeInsets.symmetric(vertical: 4, horizontal: 2)
              : (small
                    ? const EdgeInsets.symmetric(vertical: 7, horizontal: 11)
                    : const EdgeInsets.symmetric(vertical: 10, horizontal: 15)),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: border == null ? null : Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[
                Icon(leading, size: iconSize, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                    height: 1.2,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 6),
                Icon(trailing, size: iconSize, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded label, green for the categories of the news.
class SylvoraChip extends StatelessWidget {
  /// Creates a chip.
  const SylvoraChip(
    this.label, {
    super.key,
    this.background,
    this.foreground,
    this.icon,
  }) : _green = false;

  /// A green chip.
  const SylvoraChip.green(this.label, {super.key})
    : background = null,
      foreground = null,
      icon = null,
      _green = true;

  /// The text.
  final String label;

  /// The background, the neutral chip of the palette by default.
  final Color? background;

  /// The text color, the one of the neutral chip by default.
  final Color? foreground;

  /// The icon before the text.
  final IconData? icon;

  final bool _green;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final palette = context.palette;
    final background =
        this.background ?? (_green ? palette.primarySoft : palette.chip);
    final foreground =
        this.foreground ?? (_green ? palette.primaryStrong : palette.chipText);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.4,
                fontWeight: FontWeight.w800,
                color: foreground,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The head of a section: its title and a "Tout voir" link.
class SectionHead extends StatelessWidget {
  /// Creates a section head.
  const SectionHead(this.title, {super.key, this.onSeeAll});

  /// The title.
  final String title;

  /// Called by the "Tout voir" link, none when null.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final onSeeAll = this.onSeeAll;
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: context.texts.sectionTitle)),
          if (onSeeAll != null)
            SylvoraButton(
              label: context.l10n.seeAll,
              trailing: Icons.arrow_forward,
              kind: SylvoraButtonKind.link,
              onTap: onSeeAll,
            ),
        ],
      ),
    );
  }
}

/// A square of [background] with a centered icon.
class IconSquare extends StatelessWidget {
  /// Creates an icon square.
  const IconSquare(
    this.icon, {
    super.key,
    this.size = 38,
    this.iconSize = 23,
    this.radius = 12,
    this.background,
    this.foreground,
  });

  /// The icon.
  final IconData icon;

  /// The side of the square.
  final double size;

  /// The size of the icon.
  final double iconSize;

  /// The corners.
  final double radius;

  /// The background, the soft primary of the palette by default.
  final Color? background;

  /// The icon color, the primary of the palette by default.
  final Color? foreground;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? context.palette.primarySoft,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Center(
      child: Icon(
        icon,
        size: iconSize,
        color: foreground ?? context.palette.primary,
      ),
    ),
  );
}

/// A quick access tile of the home screen.
class HomeTile extends StatelessWidget {
  /// Creates a tile.
  const HomeTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  /// The title.
  final String title;

  /// The line below the title.
  final String subtitle;

  /// The icon.
  final IconData icon;

  /// Called on a tap.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SylvoraSurface(
    onTap: onTap,
    minHeight: 118,
    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconSquare(icon),
        const SizedBox(height: 11),
        Text(
          title,
          style: TextStyle(
            fontSize: 14.7,
            fontWeight: FontWeight.w700,
            height: 1.45,
            color: context.palette.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12.2,
            height: 1.4,
            color: context.palette.muted,
          ),
        ),
      ],
    ),
  );
}

/// A grid of two columns, the cells of a row as tall as the tallest
/// on a phone.
class TwoColumnGrid extends StatelessWidget {
  /// Creates a grid.
  const TwoColumnGrid({super.key, required this.children, this.gap = 11});

  /// The cells.
  final List<Widget> children;

  /// The gap between the cells.
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i += 2) ...[
        if (i > 0) SizedBox(height: gap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              SizedBox(width: gap),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// The icon of a news article without cover, by category.
IconData newsIcon(String tag) => switch (tag) {
  'Résidences' => Icons.auto_awesome_outlined,
  'Jardin' => Icons.eco,
  'Chantiers' => Icons.build_outlined,
  _ => Icons.campaign_outlined,
};

/// A news article in a list: its cover or icon, date,
/// category, title, summary and a "Lire l'article" button.
class NewsCard extends StatelessWidget {
  /// Creates a news card.
  const NewsCard({super.key, required this.news, required this.onOpen});

  /// The article.
  final SylvoraNews news;

  /// Opens the article.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final cover = news.cover;
    return SylvoraSurface(
      radius: 15,
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cover != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Container(
                width: 92,
                height: 88,
                color: context.palette.placeholder,
                child: Image.network(
                  cover,
                  fit: BoxFit.contain,
                  semanticLabel: context.l10n.coverLabel(news.title),
                ),
              ),
            )
          else
            IconSquare(
              newsIcon(news.tag),
              size: 47,
              iconSize: 24,
              radius: 14,
              background: context.palette.primarySoft,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      longDate(news.date, context.l10n.localeName),
                      style: context.texts.muted(11.8),
                    ),
                    SylvoraChip.green(
                      news.tag.isEmpty ? context.l10n.newsDefaultTag : news.tag,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(news.title, style: context.texts.cardTitle),
                const SizedBox(height: 5),
                if (news.summary.isNotEmpty) ...[
                  Text(news.summary, style: context.texts.muted(13)),
                  const SizedBox(height: 9),
                ],
                SylvoraButton(
                  label: context.l10n.readArticle,
                  trailing: Icons.arrow_forward,
                  small: true,
                  onTap: onOpen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A date of the calendar: its day block, kind, status, title
/// and place.
class EventCard extends StatelessWidget {
  /// Creates an event card.
  const EventCard({super.key, required this.event});

  /// The event.
  final SylvoraEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = l10n.localeName;
    final palette = context.palette;
    final (chipBackground, chipForeground) = switch (event.type) {
      'Échéance' => (palette.primarySoft, palette.primaryStrong),
      'Formation' => (palette.warmSoft, palette.onWarmSoft),
      _ => (palette.chip, palette.chipText),
    };
    final details = [
      if (event.place.isNotEmpty) event.place else l10n.eventPlaceUnknown,
      if (event.time.isNotEmpty) timeOfDay(event.time, language),
      if (event.end.isNotEmpty && event.end != event.date)
        l10n.eventUntil(longDate(event.end, language)),
    ].join(' · ');
    return SylvoraSurface(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 65,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
              color: context.palette.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  shortWeekday(event.date, language),
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w800,
                    color: context.palette.primary,
                  ),
                ),
                Text(
                  dayOfMonth(event.date),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.4,
                    height: 1.18,
                    color: context.palette.primary,
                  ),
                ),
                Text(
                  shortMonth(event.date, language),
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w800,
                    color: context.palette.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 9,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (event.type.isNotEmpty)
                      SylvoraChip(
                        event.type,
                        background: chipBackground,
                        foreground: chipForeground,
                      ),
                    if (event.status.isNotEmpty) SylvoraChip(event.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(event.title, style: context.texts.cardTitle),
                const SizedBox(height: 5),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2, right: 4),
                      child: Icon(
                        Icons.place_outlined,
                        size: 14,
                        color: context.palette.muted,
                      ),
                    ),
                    Expanded(
                      child: Text(details, style: context.texts.muted(12.8)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The title of a screen, with a back button when
/// [onBack] is set.
class PageHeading extends StatelessWidget {
  /// Creates a page heading.
  const PageHeading(this.title, {super.key, this.description, this.onBack});

  /// The title.
  final String title;

  /// The line below the title.
  final String? description;

  /// Goes back, no back button when null.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final description = this.description;
    final onBack = this.onBack;
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null) ...[
            Row(
              children: [
                SylvoraSurface(
                  onTap: onBack,
                  radius: 12,
                  padding: const EdgeInsets.all(5),
                  shadow: false,
                  child: Icon(
                    Icons.arrow_back,
                    size: 22,
                    color: context.palette.primary,
                    semanticLabel: context.l10n.back,
                  ),
                ),
                const SizedBox(width: 9),
                Text(
                  'Sylvora',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.92,
                    color: context.palette.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(title, style: context.texts.h1),
          if (description != null) ...[
            const SizedBox(height: 6),
            Text(description, style: context.texts.muted(14.1)),
          ],
        ],
      ),
    );
  }
}

/// The note at the bottom of every screen.
class FooterNote extends StatelessWidget {
  /// Creates the footer note.
  const FooterNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(context.l10n.footer, style: context.texts.muted(12)),
  );
}

/// A paragraph of runs: bold, italic, and links to the screens of the app
/// (`#/actualites/<id>`, green and underlined, opened on a tap); the other
/// links are plain text (funi cannot open an external url yet).
class RichParagraph extends StatefulWidget {
  /// Creates a paragraph.
  const RichParagraph({
    super.key,
    required this.runs,
    required this.navigator,
    this.style,
  });

  /// The text.
  final List<ArticleRun> runs;

  /// Opens the linked articles.
  final SylvoraNavigator navigator;

  /// The style of the paragraph.
  final TextStyle? style;

  @override
  State<RichParagraph> createState() => _RichParagraphState();
}

class _RichParagraphState extends State<RichParagraph> {
  /// The recognizer of each link run, by index: created with the runs,
  /// disposed with them (as in Flutter).
  var _links = <int, TapGestureRecognizer>{};

  void _createLinks() {
    final runs = widget.runs;
    _links = {
      for (var i = 0; i < runs.length; i++)
        if (sylvoraRouteOfLink(runs[i].link) case final route?)
          i: TapGestureRecognizer()..onTap = () => widget.navigator.open(route),
    };
  }

  void _disposeLinks() {
    for (final link in _links.values) {
      link.dispose();
    }
  }

  @override
  void initState() {
    super.initState();
    _createLinks();
  }

  @override
  void didUpdateWidget(RichParagraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!sameRuns(oldWidget.runs, widget.runs)) {
      _disposeLinks();
      _createLinks();
    }
  }

  @override
  void dispose() {
    _disposeLinks();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final runs = widget.runs;
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < runs.length; i++)
            TextSpan(
              text: runs[i].text,
              style: _style(runs[i], link: _links.containsKey(i)),
              recognizer: _links[i],
            ),
        ],
      ),
      style: widget.style,
    );
  }

  TextStyle? _style(ArticleRun run, {required bool link}) {
    if (!run.bold && !run.italic && !link) {
      return null;
    }
    return TextStyle(
      fontWeight: run.bold ? FontWeight.w700 : (link ? FontWeight.w600 : null),
      fontStyle: run.italic ? FontStyle.italic : null,
      color: link ? context.palette.primary : null,
      decoration: link ? TextDecoration.underline : null,
    );
  }
}
