import 'package:funi_ui/funi_ui_material.dart';

/// The tabs of the bottom bar (`primaryTabs`).
enum SylvoraTab {
  /// `/accueil`.
  home(Icons.home_outlined),

  /// `/actualites`.
  news(Icons.article_outlined),

  /// `/agenda`.
  agenda(Icons.calendar_today_outlined),

  /// `/le-lieu`: the garden, the workshops, the canteen.
  place(Icons.park),

  /// `/venir`: the opening hours, the way there.
  visit(Icons.place_outlined),

  /// `/menu`.
  menu(Icons.menu);

  const SylvoraTab(this.icon);

  /// The icon.
  final IconData icon;
}

/// The screens.
enum SylvoraPage {
  /// The home screen.
  home,

  /// The news.
  news,

  /// An article.
  newsDetail,

  /// The menu: every screen.
  menu,

  /// A screen not ported yet.
  placeholder,
}

/// Where the app is: a screen, its tab, its argument.
class SylvoraRoute {
  /// The home screen.
  const SylvoraRoute.home()
    : page = SylvoraPage.home,
      tab = SylvoraTab.home,
      id = '',
      title = '';

  /// The news.
  const SylvoraRoute.news()
    : page = SylvoraPage.news,
      tab = SylvoraTab.news,
      id = '',
      title = '';

  /// The article [id].
  const SylvoraRoute.newsDetail(this.id)
    : page = SylvoraPage.newsDetail,
      tab = SylvoraTab.news,
      title = '';

  /// The menu.
  const SylvoraRoute.menu()
    : page = SylvoraPage.menu,
      tab = SylvoraTab.menu,
      id = '',
      title = '';

  /// A screen not written yet, at `/<slug>`, of the [tab] (the menu by
  /// default).
  const SylvoraRoute.placeholder(
    this.title, {
    required String slug,
    this.tab = SylvoraTab.menu,
  }) : page = SylvoraPage.placeholder,
       id = slug;

  /// The agenda tab (not written yet).
  static const agenda = SylvoraRoute.placeholder(
    'Agenda',
    slug: 'agenda',
    tab: SylvoraTab.agenda,
  );

  /// The place tab: the garden, the workshops, the canteen (not written
  /// yet).
  static const place = SylvoraRoute.placeholder(
    'Le lieu',
    slug: 'le-lieu',
    tab: SylvoraTab.place,
  );

  /// The visit tab: the opening hours, the way there (not written yet).
  static const visit = SylvoraRoute.placeholder(
    'Venir',
    slug: 'venir',
    tab: SylvoraTab.visit,
  );

  /// The workshops (not written yet).
  static const workshops = SylvoraRoute.placeholder(
    'Les ateliers',
    slug: 'ateliers',
  );

  /// The artists in residence (not written yet).
  static const residencies = SylvoraRoute.placeholder(
    'Résidences',
    slug: 'residences',
  );

  /// Helping the place: volunteering, donating (not written yet).
  static const support = SylvoraRoute.placeholder(
    'Soutenir le lieu',
    slug: 'soutenir',
  );

  /// The notifications (not written yet).
  static const notifications = SylvoraRoute.placeholder(
    'Notifications',
    slug: 'notifications',
  );

  /// The screens not written yet.
  static const placeholders = [
    agenda,
    place,
    visit,
    workshops,
    residencies,
    support,
    notifications,
  ];

  /// The first screen of [tab].
  factory SylvoraRoute.tab(SylvoraTab tab) => switch (tab) {
    SylvoraTab.home => const SylvoraRoute.home(),
    SylvoraTab.news => const SylvoraRoute.news(),
    SylvoraTab.agenda => agenda,
    SylvoraTab.place => place,
    SylvoraTab.visit => visit,
    SylvoraTab.menu => const SylvoraRoute.menu(),
  };

  /// The route of a url path (`/actualites/42`), null when unknown.
  static SylvoraRoute? fromPath(String path) {
    final segments = Uri(path: path).pathSegments.where((s) => s.isNotEmpty);
    switch (segments.toList()) {
      case [] || ['accueil']:
        return const SylvoraRoute.home();
      case ['actualites']:
        return const SylvoraRoute.news();
      case ['actualites', final id] when _id.hasMatch(id):
        return SylvoraRoute.newsDetail(id);
      case ['menu']:
        return const SylvoraRoute.menu();
      case [final slug]:
        for (final route in placeholders) {
          if (route.id == slug) {
            return route;
          }
        }
    }
    return null;
  }

  /// The url path of the screen, `/` for the home.
  String get path => switch (page) {
    SylvoraPage.home => '/',
    SylvoraPage.news => '/actualites',
    SylvoraPage.newsDetail => '/actualites/$id',
    SylvoraPage.menu => '/menu',
    SylvoraPage.placeholder => '/$id',
  };

  /// The screen.
  final SylvoraPage page;

  /// The tab highlighted in the bottom bar.
  final SylvoraTab tab;

  /// The article of [SylvoraPage.newsDetail], the slug of
  /// [SylvoraPage.placeholder].
  final String id;

  /// The title of [SylvoraPage.placeholder].
  final String title;

  /// A key of the screen: a new screen starts at its top.
  String get key => '${page.name}/$id/$title';

  @override
  bool operator ==(Object other) => other is SylvoraRoute && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'SylvoraRoute($key)';
}

final _id = RegExp(r'^[A-Za-z0-9_-]+$');

/// The screen a link of the content opens: a url of the app (`#/<path>`,
/// `#/actualites/<id>`), null for any other link.
SylvoraRoute? sylvoraRouteOfLink(String? link) {
  if (link == null || !link.startsWith('#/')) {
    return null;
  }
  return SylvoraRoute.fromPath(Uri.parse(link.substring(1)).path);
}

/// The url of each route: its path (`/actualites/42`, `#/actualites/42` in
/// the hash url strategy); an unknown url opens the home screen.
class SylvoraRouteParser extends RouteInformationParser<SylvoraRoute> {
  /// Creates the parser.
  const SylvoraRouteParser();

  @override
  Future<SylvoraRoute> parseRouteInformation(
    RouteInformation routeInformation,
  ) => SynchronousFuture(
    SylvoraRoute.fromPath(routeInformation.uri.path) ??
        const SylvoraRoute.home(),
  );

  @override
  RouteInformation restoreRouteInformation(SylvoraRoute configuration) =>
      RouteInformation(uri: Uri(path: configuration.path));
}

/// Opens a screen.
abstract interface class SylvoraNavigator {
  /// Shows [route].
  void open(SylvoraRoute route);
}
