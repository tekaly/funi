import 'package:funi_ui/funi_ui_material.dart';

import 'catalog.dart';
import 'demos/material.dart';
import 'l10n.dart';
import 'pages/colors.dart';
import 'pages/home.dart';
import 'pages/settings.dart';
import 'pages/typography.dart';
import 'pages/widget_page.dart';
import 'parity.dart';
import 'routes.dart';
import 'scope.dart';
import 'settings.dart';
import 'themes.dart';

/// The funi playground: every funi widget on its own page (with its url,
/// `#/widgets/list-tile` on the web), the colors and the text styles of the
/// theme, theme presets in light and dark, English and French.
///
/// The app is a `ListenableBuilder` of its settings: a choice rebuilds the
/// `MaterialApp.router` with its theme, dark theme, theme mode and locale.
class PlaygroundApp extends StatefulWidget {
  /// Creates the app.
  const PlaygroundApp({
    super.key,
    this.store,
    this.settings,
    this.renderer,
    this.parity,
  });

  /// Where the settings are kept (in memory when null).
  final PlaygroundSettingsStore? store;

  /// The settings at start, else the stored ones.
  final PlaygroundSettings? settings;

  /// The name of the renderer, shown on the home (`funiUiJaspr.name`).
  final String? renderer;

  /// The parity mode (`?parity` in the url, `PlaygroundParity.fromUri`):
  /// its settings (nothing read from nor written to [store]), the boxes of
  /// each page printed for `tool/parity.dart`. Off when null.
  final PlaygroundParity? parity;

  @override
  State<PlaygroundApp> createState() => _PlaygroundAppState();
}

class _PlaygroundAppState extends State<PlaygroundApp> {
  late final _settings = PlaygroundSettingsController(
    store: widget.parity == null ? widget.store : null,
    initial: widget.parity?.settings ?? widget.settings,
  );
  final _fabTaps = ValueNotifier(0);
  late final _router = PlaygroundRouterDelegate(
    (route, navigator) => PlaygroundScope(
      settings: _settings,
      fabTaps: _fabTaps,
      navigator: navigator,
      renderer: widget.renderer,
      child: ParityHost(
        parity: widget.parity,
        route: route.path,
        child: PlaygroundShell(route: route),
      ),
    ),
  );

  @override
  void dispose() {
    _router.dispose();
    _settings.dispose();
    _fabTaps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _settings,
    builder: (context, child) {
      final settings = _settings.value;
      final preset = playgroundPreset(settings.preset);
      final language = settings.language;
      return MaterialApp.router(
        title: 'funi playground',
        debugShowCheckedModeBanner: false,
        theme: preset.light,
        darkTheme: preset.dark,
        themeMode: settings.themeMode,
        fonts: playgroundFonts,
        locale: language == null ? null : Locale(language),
        supportedLocales: PlaygroundLocalizations.supportedLocales,
        localizationsDelegates: PlaygroundLocalizations.localizationsDelegates,
        routeInformationParser: const PlaygroundRouteParser(),
        routerDelegate: _router,
      );
    },
  );
}

/// The frame of every screen: the app bar (a back button on a widget
/// page), the screen of [route], the bottom bar.
class PlaygroundShell extends StatelessWidget {
  /// Creates the frame.
  const PlaygroundShell({super.key, required this.route});

  /// The screen shown.
  final PlaygroundRoute route;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scope = PlaygroundScope.of(context);
    final demoId = route.demo;
    final demo = demoId == null ? null : playgroundDemo(demoId);
    final title = demo?.title ?? l10n.tabLabel(route.tab);
    return Scaffold(
      backgroundColor: scheme.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        title: Row(
          children: [
            if (demo != null) ...[
              Material(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => scope.navigator.open(PlaygroundRoute.home),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.arrow_back,
                      color: scheme.onSurface,
                      semanticLabel: l10n.back,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
      body: switch (demo) {
        final demo? => WidgetPage(demo, key: ValueKey(demo.id)),
        null => switch (route.tab) {
          PlaygroundTab.widgets => const HomePage(),
          PlaygroundTab.colors => const ColorsPage(),
          PlaygroundTab.typography => const TypographyPage(),
          PlaygroundTab.settings => const SettingsPage(),
        },
      },
      floatingActionButton: demo?.id == scaffoldDemoId
          ? FloatingActionButton(
              tooltip: l10n.add,
              onPressed: () => scope.fabTaps.value++,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: PlaygroundBottomBar(
        tab: route.tab,
        onTab: (tab) => scope.navigator.open(PlaygroundRoute.tab(tab)),
      ),
    );
  }
}

/// The icon of [tab] in the bottom bar.
IconData playgroundTabIcon(PlaygroundTab tab) => switch (tab) {
  PlaygroundTab.widgets => Icons.home_outlined,
  PlaygroundTab.colors => Icons.auto_awesome_outlined,
  PlaygroundTab.typography => Icons.article_outlined,
  PlaygroundTab.settings => Icons.build_outlined,
};

/// The bottom bar: one button per tab, as a Material navigation bar.
class PlaygroundBottomBar extends StatelessWidget {
  /// Creates the bar.
  const PlaygroundBottomBar({
    super.key,
    required this.tab,
    required this.onTab,
  });

  /// The highlighted tab.
  final PlaygroundTab tab;

  /// Opens a tab.
  final void Function(PlaygroundTab tab) onTab;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          for (final item in PlaygroundTab.values)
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
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final PlaygroundTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final radius = BorderRadius.circular(16);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 18),
              decoration: BoxDecoration(
                color: selected
                    ? scheme.secondaryContainer
                    : scheme.secondaryContainer.withAlpha(0),
                borderRadius: radius,
              ),
              child: Icon(playgroundTabIcon(tab), size: 22, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.tabLabel(tab),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium.copyWith(
                color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
