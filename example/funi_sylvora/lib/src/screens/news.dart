import 'package:funi_ui/funi_ui_material.dart';

import '../l10n.dart';
import '../model.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';

/// The category of all the news (its label is a message).
const allNewsTags = 'Toutes';

/// The news screen: the articles, filtered by category.
class NewsScreen extends StatelessWidget {
  /// Creates the news screen.
  const NewsScreen({
    super.key,
    required this.content,
    required this.filter,
    required this.onFilter,
    required this.navigator,
  });

  /// The content.
  final SylvoraContent content;

  /// The selected category, [allNewsTags] for all.
  final String filter;

  /// Selects a category.
  final void Function(String tag) onFilter;

  /// Opens an article.
  final SylvoraNavigator navigator;

  @override
  Widget build(BuildContext context) {
    final news = [
      for (final item in content.sortedNews)
        if (filter == allNewsTags || item.tag == filter) item,
    ];
    final l10n = context.l10n;
    // The items, built when they come into view (a long feed builds only
    // its first cards).
    final items = <Widget Function()>[
      () => PageHeading(l10n.screenNews, description: l10n.newsDescription),
      () => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: context.palette.info,
          border: Border.all(color: context.palette.infoLine),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outlined, size: 18, color: context.palette.onInfo),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                l10n.newsDemoNotice,
                style: TextStyle(
                  fontSize: 13.1,
                  height: 1.45,
                  color: context.palette.onInfo,
                ),
              ),
            ),
          ],
        ),
      ),
      () => const SizedBox(height: 17),
      () => Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final tag in [allNewsTags, ...content.newsTags])
            FilterPill(
              label: tag == allNewsTags ? l10n.newsAllTags : tag,
              selected: tag == filter,
              onTap: () => onFilter(tag),
            ),
        ],
      ),
      () => const SizedBox(height: 17),
      if (news.isEmpty)
        () => EmptyNotice(l10n.newsNoResult, l10n.newsNoResultText),
      for (final item in news)
        () => Padding(
          padding: const EdgeInsets.only(bottom: 17),
          child: NewsCard(
            news: item,
            onOpen: () => navigator.open(SylvoraRoute.newsDetail(item.id)),
          ),
        ),
      () => const FooterNote(),
    ];
    return ListView.builder(
      padding: sylvoraListPadding(context, top: 21),
      itemCount: items.length,
      itemBuilder: (context, index) => items[index](),
    );
  }
}

/// A category filter.
class FilterPill extends StatelessWidget {
  /// Creates a filter pill.
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  /// The category.
  final String label;

  /// Whether it is the selected one.
  final bool selected;

  /// Selects it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SylvoraSurface(
      onTap: onTap,
      radius: 100,
      shadow: false,
      color: selected ? palette.primary : palette.surface,
      borderColor: selected ? palette.primary : palette.line,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 13),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? palette.onPrimary : palette.subtle,
        ),
      ),
    );
  }
}

/// A box saying there is nothing to show.
class EmptyNotice extends StatelessWidget {
  /// Creates an empty notice.
  const EmptyNotice(this.title, this.text, {super.key});

  /// The title.
  final String title;

  /// The explanation.
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
    decoration: BoxDecoration(
      color: context.palette.surface,
      border: Border.all(color: context.palette.lineStrong),
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: context.palette.textSoft,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: context.texts.muted(13.1),
        ),
      ],
    ),
  );
}
