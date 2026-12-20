/// The demo of funi_audio, written once against funi_ui: a feed of four
/// short sounds and a page per track, run by Flutter or by jaspr
/// (`funiUiFlutter.runApp(const AudioDemoApp())`).
library;

export 'src/app.dart' show AudioDemoApp;
export 'src/route.dart'
    show
        AudioDemoNavigator,
        AudioDemoRoute,
        AudioDemoRouteParser,
        AudioDemoRouterDelegate;
export 'src/tracks.dart' show demoTrackOf, demoTracks;
