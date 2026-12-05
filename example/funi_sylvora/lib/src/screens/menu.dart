import 'package:funi_ui/funi_ui_material.dart';

import '../article.dart';
import '../l10n.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';
import 'news.dart';

/// The text of the "About" card.
List<ArticleRun> sylvoraAbout(SylvoraLocalizations l10n) => [
  const ArticleRun('Sylvora', bold: true),
  ArticleRun(l10n.aboutPlace),
  ArticleRun(l10n.aboutFictional, italic: true),
  ArticleRun(l10n.aboutDemo),
  ArticleRun(l10n.aboutFirstArticle, link: '#/actualites/grainotheque'),
  ArticleRun(l10n.aboutEnd),
];

/// The menu: every screen of the app, as list tiles, and a word about the
/// demo.
class MenuScreen extends StatelessWidget {
  /// Creates the menu.
  const MenuScreen({
    super.key,
    required this.navigator,
    this.language,
    this.onLanguage,
    this.themeMode = ThemeMode.system,
    this.onThemeMode,
  });

  /// Opens the screens.
  final SylvoraNavigator navigator;

  /// The language chosen, null for the user's.
  final String? language;

  /// Chooses the language, no choice when null.
  final void Function(String? language)? onLanguage;

  /// The theme chosen.
  final ThemeMode themeMode;

  /// Chooses the theme (light, dark, the platform's), no choice when null.
  final void Function(ThemeMode themeMode)? onThemeMode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onLanguage = this.onLanguage;
    final onThemeMode = this.onThemeMode;
    return ListView(
      padding: sylvoraListPadding(context, top: 21),
      children: [
        PageHeading(l10n.tabMenu, description: l10n.menuDescription),
        SectionHead(l10n.menuPlace),
        MenuGroup(
          children: [
            MenuTile(
              icon: Icons.article_outlined,
              title: l10n.screenNews,
              subtitle: l10n.screenNewsSubtitle,
              onTap: () => navigator.open(const SylvoraRoute.news()),
            ),
            MenuTile(
              icon: Icons.calendar_today_outlined,
              title: l10n.screenAgenda,
              subtitle: l10n.screenCalendarSubtitle,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.agenda)),
            ),
            MenuTile(
              icon: Icons.park,
              title: l10n.screenPlace,
              subtitle: l10n.screenPlaceSubtitle,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.place)),
            ),
            MenuTile(
              icon: Icons.place_outlined,
              title: l10n.screenVisit,
              subtitle: l10n.screenVisitSubtitle,
              onTap: () => navigator.open(SylvoraRoute.tab(SylvoraTab.visit)),
            ),
          ],
        ),
        const SizedBox(height: 17),
        SectionHead(l10n.menuActivities),
        MenuGroup(
          children: [
            MenuTile(
              icon: Icons.build_outlined,
              title: l10n.screenWorkshops,
              subtitle: l10n.screenWorkshopsSubtitle,
              onTap: () => navigator.open(SylvoraRoute.workshops),
            ),
            MenuTile(
              icon: Icons.auto_awesome_outlined,
              title: l10n.screenResidencies,
              subtitle: l10n.screenResidenciesSubtitle,
              onTap: () => navigator.open(SylvoraRoute.residencies),
            ),
            MenuTile(
              icon: Icons.group_outlined,
              title: l10n.screenSupport,
              subtitle: l10n.screenSupportSubtitle,
              onTap: () => navigator.open(SylvoraRoute.support),
            ),
            MenuTile(
              icon: Icons.home_outlined,
              title: l10n.screenRooms,
              subtitle: l10n.screenRoomsSubtitle,
              onTap: null,
            ),
          ],
        ),
        const SizedBox(height: 17),
        if (onLanguage != null) ...[
          SectionHead(l10n.menuLanguage),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              FilterPill(
                label: l10n.languageAuto,
                selected: language == null,
                onTap: () => onLanguage(null),
              ),
              for (final MapEntry(key: code, value: name)
                  in sylvoraLanguages.entries)
                FilterPill(
                  label: name,
                  selected: language == code,
                  onTap: () => onLanguage(code),
                ),
            ],
          ),
          const SizedBox(height: 17),
        ],
        if (onThemeMode != null) ...[
          SectionHead(l10n.menuTheme),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final (mode, label) in [
                (ThemeMode.system, l10n.themeAuto),
                (ThemeMode.light, l10n.themeLight),
                (ThemeMode.dark, l10n.themeDark),
              ])
                FilterPill(
                  label: label,
                  selected: themeMode == mode,
                  onTap: () => onThemeMode(mode),
                ),
            ],
          ),
          const SizedBox(height: 17),
        ],
        SectionHead(l10n.menuAbout),
        SylvoraSurface(
          child: RichParagraph(
            runs: sylvoraAbout(l10n),
            navigator: navigator,
            style: context.texts.body,
          ),
        ),
        const SizedBox(height: 17),
        const FooterNote(),
      ],
    );
  }
}

/// A white card of menu tiles.
class MenuGroup extends StatelessWidget {
  /// Creates a group.
  const MenuGroup({super.key, required this.children});

  /// The tiles.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SylvoraSurface(
    padding: const EdgeInsets.all(6),
    child: Column(children: children),
  );
}

/// A tile of the menu: an icon, a title, a subtitle, a chevron; grayed out
/// without [onTap] (a screen to come).
class MenuTile extends StatelessWidget {
  /// Creates a menu tile.
  const MenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  /// The icon.
  final IconData icon;

  /// The title.
  final String title;

  /// The line below the title.
  final String subtitle;

  /// Opens the screen, null when not available yet.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    enabled: onTap != null,
    onTap: onTap,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.only(left: 12, right: 10),
    iconColor: context.palette.primary,
    leading: Icon(icon),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
  );
}
