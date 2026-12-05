import 'package:funi_ui/funi_ui_material.dart';

import '../article.dart';
import '../format.dart';
import '../l10n.dart';
import '../model.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';
import 'news.dart';

/// The article screen.
class NewsDetailScreen extends StatelessWidget {
  /// Creates the article screen.
  const NewsDetailScreen({
    super.key,
    required this.news,
    required this.base,
    required this.navigator,
  });

  /// The article, null if not found.
  final SylvoraNews? news;

  /// The site, the relative urls of the article are resolved against it.
  final Uri base;

  /// Goes back to the news.
  final SylvoraNavigator navigator;

  @override
  Widget build(BuildContext context) {
    final news = this.news;
    final l10n = context.l10n;
    final heading = PageHeading(
      l10n.screenNews,
      onBack: () => navigator.open(const SylvoraRoute.news()),
    );
    if (news == null) {
      return ListView(
        padding: sylvoraListPadding(context, top: 21),
        children: [
          heading,
          EmptyNotice(l10n.articleNotFound, l10n.articleNotFoundText),
        ],
      );
    }
    final cover = news.cover;
    final blocks = news.bodyHtml.isEmpty
        ? [ArticleParagraph.plain(news.summary)]
        : articleBlocks(news.bodyHtml, base: base);
    return ListView(
      padding: sylvoraListPadding(context, top: 21),
      children: [
        heading,
        SylvoraSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SylvoraChip.green(
                news.tag.isEmpty ? l10n.newsDefaultTag : news.tag,
              ),
              const SizedBox(height: 12),
              Text(
                longDate(news.date, l10n.localeName),
                style: context.texts.muted(16),
              ),
              const SizedBox(height: 11),
              Text(
                news.title,
                style: TextStyle(
                  fontSize: 26.4,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: -0.79,
                  color: context.palette.text,
                ),
              ),
              const SizedBox(height: 11),
              if (news.summary.isNotEmpty)
                Text(
                  news.summary,
                  style: context.texts.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (cover != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        cover,
                        semanticLabel: l10n.coverLabel(news.title),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Divider(height: 1, color: context.palette.line),
              const SizedBox(height: 8),
              for (final block in blocks) _block(block, context.palette),
              const SizedBox(height: 18),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  SylvoraButton(
                    label: l10n.articleAllNews,
                    kind: SylvoraButtonKind.neutral,
                    onTap: () => navigator.open(const SylvoraRoute.news()),
                  ),
                ],
              ),
            ],
          ),
        ),
        const FooterNote(),
      ],
    );
  }

  Widget _block(ArticleBlock block, SylvoraPalette palette) => switch (block) {
    ArticleHeading(:final text) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 9),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 21.6,
          fontWeight: FontWeight.w700,
          height: 1.25,
          color: palette.text,
        ),
      ),
    ),
    ArticleParagraph(:final runs) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: RichParagraph(
        runs: runs,
        navigator: navigator,
        style: TextStyle(fontSize: 15.4, height: 1.7, color: palette.text),
      ),
    ),
    ArticleImage(:final src, :final alt) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(src, semanticLabel: alt),
        ),
      ),
    ),
  };
}
