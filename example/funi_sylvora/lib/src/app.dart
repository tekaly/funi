import 'package:funi_ui/funi_ui_material.dart';

import 'demo.dart';
import 'format.dart';
import 'l10n.dart';
import 'model.dart';
import 'navigation.dart';
import 'repository.dart';
import 'screens/home.dart';
import 'screens/menu.dart';
import 'screens/news.dart';
import 'screens/news_detail.dart';
import 'screens/placeholder.dart';
import 'style.dart';
import 'widgets.dart';

/// The app of Sylvora, a fictional nature and culture place (a tiers-lieu):
/// its home, news and menu screens (funi phase 1), the other tabs as
/// placeholders. Each screen has its url (`#/actualites/42` on the web):
/// the app starts at the url it is opened with.
class SylvoraApp extends StatefulWidget {
  /// Creates the app, showing the demo content by default.
  const SylvoraApp({
    super.key,
    this.repository,
    this.today,
    this.language,
    this.languageStore,
    this.themeMode,
    this.themeStore,
  });

  /// Where the content is read ([sylvoraDemoContent] when null).
  final SylvoraRepository? repository;

  /// The day, `yyyy-mm-dd` (today when null): the past dates are hidden.
  final String? today;

  /// The language at start (`fr`, `en`), else the stored one, else the
  /// user's (the browser's, the device's).
  final String? language;

  /// Where the language chosen in the menu is kept (in memory when null).
  final SylvoraLanguageStore? languageStore;

  /// The theme at start (light, dark, or the platform's), else the stored
  /// one, else the platform's.
  final ThemeMode? themeMode;

  /// Where the theme chosen in the menu is kept (in memory when null).
  final SylvoraThemeStore? themeStore;

  @override
  State<SylvoraApp> createState() => _SylvoraAppState();
}

class _SylvoraAppState extends State<SylvoraApp> {
  late final _router = SylvoraRouterDelegate(
    (route, navigator) => SylvoraShell(
      repository:
          widget.repository ??
          const SylvoraMemoryRepository(sylvoraDemoContent),
      today: widget.today ?? isoDay(DateTime.now()),
      route: route,
      navigator: navigator,
      language: _language,
      onLanguage: _setLanguage,
      themeMode: _themeMode,
      onThemeMode: _setThemeMode,
    ),
  );

  /// The language chosen in the menu, null for the user's.
  late var _language = _supported(
    widget.language ?? widget.languageStore?.read(),
  );

  static String? _supported(String? language) =>
      sylvoraLanguages.containsKey(language) ? language : null;

  void _setLanguage(String? language) {
    setState(() => _language = _supported(language));
    widget.languageStore?.write(_language);
  }

  /// The theme chosen in the menu.
  late var _themeMode =
      widget.themeMode ??
      switch (widget.themeStore?.read()) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    widget.themeStore?.write(mode == ThemeMode.system ? null : mode.name);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Sylvora',
    debugShowCheckedModeBanner: false,
    theme: sylvoraTheme,
    darkTheme: sylvoraDarkTheme,
    themeMode: _themeMode,
    fonts: sylvoraFonts,
    locale: switch (_language) {
      final language? => Locale(language),
      null => null,
    },
    supportedLocales: SylvoraLocalizations.supportedLocales,
    localizationsDelegates: SylvoraLocalizations.localizationsDelegates,
    routeInformationParser: const SylvoraRouteParser(),
    routerDelegate: _router,
  );
}

/// Where the language chosen in the menu of the app is kept (the local
/// storage of the browser on the web): `fr`, `en`, null for the user's.
abstract interface class SylvoraLanguageStore {
  /// The language kept, null if none.
  String? read();

  /// Keeps [language], null to forget it.
  void write(String? language);
}

/// Where the theme chosen in the menu of the app is kept: `light`, `dark`,
/// null for the platform's.
abstract interface class SylvoraThemeStore {
  /// The theme kept, null if none.
  String? read();

  /// Keeps [themeMode], null to forget it.
  void write(String? themeMode);
}

/// Holds the screen shown and builds the app for it: the url follows it (a
/// new browser history entry per screen), a url opened sets it.
class SylvoraRouterDelegate extends RouterDelegate<SylvoraRoute>
    with ChangeNotifier
    implements SylvoraNavigator {
  /// Creates the delegate, at home.
  SylvoraRouterDelegate(this.builder);

  /// Builds the app on a route.
  final Widget Function(SylvoraRoute route, SylvoraNavigator navigator) builder;

  var _route = const SylvoraRoute.home();

  @override
  SylvoraRoute get currentConfiguration => _route;

  @override
  Future<void> setNewRoutePath(SylvoraRoute configuration) {
    _route = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  void open(SylvoraRoute route) {
    if (route != _route) {
      _route = route;
      notifyListeners();
    }
  }

  /// The system back button: from an article to the news, from another
  /// screen to the home, out of the app from the home.
  @override
  Future<bool> popRoute() {
    final page = _route.page;
    if (page == SylvoraPage.home) {
      return SynchronousFuture(false);
    }
    open(
      page == SylvoraPage.newsDetail
          ? const SylvoraRoute.news()
          : const SylvoraRoute.home(),
    );
    return SynchronousFuture(true);
  }

  @override
  Widget build(BuildContext context) => builder(_route, this);
}

/// The frame of every screen: the top bar, the screen of [route], the
/// bottom bar.
class SylvoraShell extends StatefulWidget {
  /// Creates the frame.
  const SylvoraShell({
    super.key,
    required this.repository,
    required this.today,
    required this.route,
    required this.navigator,
    this.language,
    this.onLanguage,
    this.themeMode = ThemeMode.system,
    this.onThemeMode,
  });

  /// Where the content is read.
  final SylvoraRepository repository;

  /// The day, `yyyy-mm-dd`.
  final String today;

  /// The screen shown.
  final SylvoraRoute route;

  /// Opens the other screens.
  final SylvoraNavigator navigator;

  /// The language chosen in the menu, null for the user's.
  final String? language;

  /// Chooses the language in the menu (null for the user's).
  final void Function(String? language)? onLanguage;

  /// The theme chosen in the menu.
  final ThemeMode themeMode;

  /// Chooses the theme in the menu.
  final void Function(ThemeMode themeMode)? onThemeMode;

  @override
  State<SylvoraShell> createState() => _SylvoraShellState();
}

class _SylvoraShellState extends State<SylvoraShell> {
  SylvoraContent? _content;
  Object? _error;
  var _loading = false;
  var _newsFilter = allNewsTags;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final content = await widget.repository.load();
      if (mounted) {
        setState(() => _content = content);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void open(SylvoraRoute route) => widget.navigator.open(route);

  @override
  Widget build(BuildContext context) {
    final appBar = _appBar();
    void onTab(SylvoraTab tab) => open(SylvoraRoute.tab(tab));
    if (MediaQuery.sizeOf(context).width < sylvoraWideWidth) {
      return Scaffold(
        backgroundColor: context.palette.background,
        appBar: appBar,
        body: _body(),
        bottomNavigationBar: SylvoraBottomBar(
          tab: widget.route.tab,
          onTab: onTab,
        ),
      );
    }
    // Wide: the drawer on the whole height, the bar over the screen only.
    return Scaffold(
      backgroundColor: context.palette.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SylvoraDrawer(tab: widget.route.tab, onTab: onTab),
          Expanded(
            child: Scaffold(
              backgroundColor: context.palette.background,
              appBar: appBar,
              body: _body(),
            ),
          ),
        ],
      ),
    );
  }

  AppBar _appBar() => AppBar(
    toolbarHeight: 74,
    centerTitle: false,
    backgroundColor: context.palette.bar,
    foregroundColor: context.palette.onBar,
    title: Row(
      children: [
        const SylvoraLogo(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sylvora',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.48,
                  color: context.palette.onBar,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.appSubtitle,
                style: const TextStyle(fontSize: 11, color: Color(0xFFE3F5E9)),
              ),
            ],
          ),
        ),
      ],
    ),
    actions: [
      TopBarButton(
        icon: Icons.refresh,
        label: context.l10n.refreshNews,
        onTap: _loading ? null : _load,
      ),
      const SizedBox(width: 12),
      TopBarButton(
        icon: Icons.notifications_outlined,
        label: context.l10n.notifications,
        onTap: () => open(SylvoraRoute.notifications),
      ),
      const SizedBox(width: 18),
    ],
  );

  Widget _body() {
    final content = _content;
    if (content == null) {
      final error = _error;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error == null ? context.l10n.loading : context.l10n.loadError,
                textAlign: TextAlign.center,
                style: context.texts.muted(15),
              ),
              if (error != null) ...[
                const SizedBox(height: 16),
                SylvoraButton(
                  label: context.l10n.retry,
                  kind: SylvoraButtonKind.primary,
                  onTap: _load,
                ),
              ],
            ],
          ),
        ),
      );
    }
    final route = widget.route;
    final key = ValueKey(route.key);
    return switch (route.page) {
      SylvoraPage.home => HomeScreen(
        key: key,
        content: content,
        today: widget.today,
        navigator: widget.navigator,
      ),
      SylvoraPage.news => NewsScreen(
        key: key,
        content: content,
        filter: _newsFilter,
        onFilter: (tag) => setState(() => _newsFilter = tag),
        navigator: widget.navigator,
      ),
      SylvoraPage.newsDetail => NewsDetailScreen(
        key: key,
        news: content.newsById(route.id),
        base: sylvoraMediaBase,
        navigator: widget.navigator,
      ),
      SylvoraPage.menu => MenuScreen(
        key: key,
        navigator: widget.navigator,
        language: widget.language,
        onLanguage: widget.onLanguage,
        themeMode: widget.themeMode,
        onThemeMode: widget.onThemeMode,
      ),
      SylvoraPage.placeholder => PlaceholderScreen(
        key: key,
        title: context.l10n.placeholderTitle(route),
      ),
    };
  }
}

/// The logo in the top bar (and larger, in the drawer).
class SylvoraLogo extends StatelessWidget {
  /// Creates the logo, [size] wide and high.
  const SylvoraLogo({super.key, this.size = 49});

  /// Its width and height.
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size / 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(size * 0.18),
    ),
    child: Image.asset(
      sylvoraLogoAsset,
      package: sylvoraPackage,
      fit: BoxFit.contain,
      semanticLabel: 'Sylvora',
    ),
  );
}

/// A square button of the top bar.
class TopBarButton extends StatelessWidget {
  /// Creates a top bar button.
  const TopBarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  /// The icon.
  final IconData icon;

  /// What it does, read by screen readers.
  final String label;

  /// Called on a tap, disabled when null.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SylvoraSurface(
    onTap: onTap,
    radius: 13,
    shadow: false,
    color: const Color(0x24FFFFFF),
    borderColor: const Color(0x47FFFFFF),
    padding: const EdgeInsets.all(9),
    child: Icon(
      icon,
      size: 21,
      color: context.palette.onBar,
      semanticLabel: label,
    ),
  );
}

/// The drawer of wide windows: the logo, one item per tab, and a card
/// to come and visit at its bottom.
class SylvoraDrawer extends StatelessWidget {
  /// Creates the drawer.
  const SylvoraDrawer({super.key, required this.tab, required this.onTab});

  /// The highlighted tab.
  final SylvoraTab tab;

  /// Opens a tab.
  final void Function(SylvoraTab tab) onTab;

  @override
  Widget build(BuildContext context) => Container(
    width: sylvoraDrawerWidth,
    decoration: BoxDecoration(
      color: context.palette.surface,
      border: Border(right: BorderSide(color: context.palette.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
            children: [
              const Center(child: SylvoraLogo(size: 92)),
              const SizedBox(height: 14),
              Text(
                'Sylvora',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: context.palette.primaryStrong,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.appSubtitle,
                textAlign: TextAlign.center,
                style: context.texts.muted(13),
              ),
              const SizedBox(height: 28),
              for (final item in SylvoraTab.values) ...[
                _DrawerItem(
                  tab: item,
                  selected: item == tab,
                  onTap: () => onTab(item),
                ),
                const SizedBox(height: 4),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: _DrawerVisitCard(onVisit: () => onTab(SylvoraTab.visit)),
        ),
      ],
    ),
  );
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final SylvoraTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(12);
    return Material(
      color: selected ? palette.primarySoft : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
          child: Row(
            children: [
              Icon(
                tab.icon,
                size: 22,
                color: selected ? palette.primary : palette.textSoft,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  context.l10n.tabLabel(tab),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? palette.primary : palette.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerVisitCard extends StatelessWidget {
  const _DrawerVisitCard({required this.onVisit});

  final VoidCallback onVisit;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.palette.warmSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.helpTitle,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.35,
            fontWeight: FontWeight.w700,
            color: context.palette.onWarmSoft,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SylvoraButton(
                label: context.l10n.helpVisit,
                leading: Icons.place_outlined,
                kind: SylvoraButtonKind.primary,
                onTap: onVisit,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// The bottom bar: one button per tab.
class SylvoraBottomBar extends StatelessWidget {
  /// Creates the bottom bar.
  const SylvoraBottomBar({super.key, required this.tab, required this.onTab});

  /// The highlighted tab.
  final SylvoraTab tab;

  /// Opens a tab.
  final void Function(SylvoraTab tab) onTab;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 7),
    decoration: BoxDecoration(
      color: context.palette.bar,
      border: Border(top: BorderSide(color: context.palette.barBorder)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x29003D1F),
          offset: Offset(0, -8),
          blurRadius: 21,
        ),
      ],
    ),
    child: Row(
      children: [
        for (final item in SylvoraTab.values)
          Expanded(
            child: _TabButton(
              tab: item,
              selected: item == tab,
              onTap: () => onTab(item),
            ),
          ),
      ],
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final SylvoraTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.palette.highlight : context.palette.onBar;
    final radius = BorderRadius.circular(10);
    return Material(
      color: selected ? const Color(0x14FFFFFF) : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(tab.icon, size: 21, color: color),
              const SizedBox(height: 5),
              Text(
                context.l10n.tabLabel(tab),
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10.7,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
