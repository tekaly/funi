import 'package:funi_ui/funi_ui_material.dart';

import '../l10n.dart';
import '../model.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';

/// The home screen: the banner, the quick accesses, the two
/// newest articles, the two next dates and the help card.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({
    super.key,
    required this.content,
    required this.today,
    required this.navigator,
  });

  /// The content.
  final SylvoraContent content;

  /// The day, `yyyy-mm-dd`: the past dates are not shown.
  final String today;

  /// Opens the other screens.
  final SylvoraNavigator navigator;

  @override
  Widget build(BuildContext context) {
    final banner = content.home.banner;
    final news = content.sortedNews.take(2).toList();
    final events = content.upcomingEvents(today).take(2).toList();
    final l10n = context.l10n;
    return ListView(
      padding: sylvoraListPadding(context, top: 16),
      children: [
        if (banner != null) ...[
          SylvoraSurface(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                banner,
                semanticLabel: content.home.alt,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 17),
        ],
        SectionHead(l10n.homeQuickAccess),
        TwoColumnGrid(
          children: [
            HomeTile(
              title: l10n.screenNews,
              subtitle: l10n.screenNewsSubtitle,
              icon: Icons.article_outlined,
              onTap: () => navigator.open(const SylvoraRoute.news()),
            ),
            HomeTile(
              title: l10n.screenCalendar,
              subtitle: l10n.screenCalendarSubtitle,
              icon: Icons.calendar_today_outlined,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.agenda)),
            ),
            HomeTile(
              title: l10n.screenPlace,
              subtitle: l10n.screenPlaceSubtitle,
              icon: Icons.park,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.place)),
            ),
            HomeTile(
              title: l10n.screenVisit,
              subtitle: l10n.screenVisitSubtitle,
              icon: Icons.place_outlined,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.visit)),
            ),
            HomeTile(
              title: l10n.screenWorkshops,
              subtitle: l10n.screenWorkshopsSubtitle,
              icon: Icons.build_outlined,
              onTap: () => navigator.open(SylvoraRoute.workshops),
            ),
            HomeTile(
              title: l10n.screenResidencies,
              subtitle: l10n.screenResidenciesSubtitle,
              icon: Icons.auto_awesome_outlined,
              onTap: () => navigator.open(SylvoraRoute.residencies),
            ),
          ],
        ),
        const SizedBox(height: 17),
        SectionHead(
          l10n.homeHeadlines,
          onSeeAll: () => navigator.open(const SylvoraRoute.news()),
        ),
        for (final item in news) ...[
          NewsCard(
            news: item,
            onOpen: () => navigator.open(SylvoraRoute.newsDetail(item.id)),
          ),
          const SizedBox(height: 17),
        ],
        SectionHead(
          l10n.homeNextDates,
          onSeeAll: () => navigator.open(SylvoraRoute.tab(SylvoraTab.agenda)),
        ),
        for (final event in events) ...[
          EventCard(event: event),
          const SizedBox(height: 17),
        ],
        HelpCard(navigator: navigator),
        const FooterNote(),
      ],
    );
  }
}

/// The green card at the end of the home screen.
class HelpCard extends StatelessWidget {
  /// Creates the help card.
  const HelpCard({super.key, required this.navigator});

  /// Opens the help and contact screens.
  final SylvoraNavigator navigator;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(23),
      // linear-gradient(125deg, #1b7147 0%, #2a8f5b 68%, #145a37 100%)
      gradient: LinearGradient(
        begin: const Alignment(-0.819, -0.574),
        end: const Alignment(0.819, 0.574),
        colors: [
          context.palette.heroStart,
          context.palette.heroMiddle,
          context.palette.heroEnd,
        ],
        stops: const [0, 0.68, 1],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x24005A2E),
          offset: Offset(0, 10),
          blurRadius: 19,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SylvoraChip(
          context.l10n.helpChip,
          icon: Icons.eco,
          background: const Color(0x29FFFFFF),
          foreground: Colors.white,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.helpTitle,
          style: context.texts.h1.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.helpText,
          style: const TextStyle(
            fontSize: 14.9,
            height: 1.45,
            color: Color(0xFFF0FBF4),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SylvoraButton(
              label: context.l10n.helpAgenda,
              leading: Icons.calendar_today_outlined,
              kind: SylvoraButtonKind.yellow,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.agenda)),
            ),
            SylvoraButton(
              label: context.l10n.helpVisit,
              leading: Icons.place_outlined,
              kind: SylvoraButtonKind.white,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.visit)),
            ),
          ],
        ),
      ],
    ),
  );
}
