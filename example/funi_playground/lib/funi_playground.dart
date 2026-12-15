/// The funi playground: every funi widget, its colors and text styles,
/// theme presets in light and dark, two languages; written once against
/// funi_ui (`funiUiFlutter.runApp(const PlaygroundApp())`,
/// `funiUiJaspr.runApp(const PlaygroundApp())`).
library;

export 'src/app.dart' show PlaygroundApp;
export 'src/catalog.dart'
    show PlaygroundDemo, PlaygroundGroup, playgroundDemo, playgroundDemos;
export 'src/l10n.dart' show PlaygroundLocalizations, playgroundLanguages;
export 'src/parity.dart' show PlaygroundParity;
export 'src/routes.dart'
    show PlaygroundRoute, PlaygroundRouteParser, PlaygroundTab;
export 'src/settings.dart'
    show
        PlaygroundSettings,
        PlaygroundSettingsController,
        PlaygroundSettingsStore;
export 'src/themes.dart'
    show
        PlaygroundPreset,
        PlaygroundTokens,
        playgroundFonts,
        playgroundPreset,
        playgroundPresets;
