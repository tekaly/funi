/// The Flutter renderer of funi_ui: `funiUiFlutter.runApp(const MyApp())`
/// runs a funi app with Flutter (every platform, hot reload, DevTools).
library;

export 'package:funi_ui/funi_ui_renderer.dart' show FuniUrlStrategy;

export 'src/funi_ui_flutter.dart' show FuniUiFlutter, FuniWidget, funiUiFlutter;
export 'src/values.dart'
    show
        flutterButtonStyleOrNull,
        flutterLocale,
        flutterThemeData,
        funiBoxConstraints,
        funiButtonStyleOrNull,
        funiLocale,
        funiThemeData;
