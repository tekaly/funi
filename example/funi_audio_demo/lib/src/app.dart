import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart' show AudioBackend;
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_web.dart' show DocumentHead;

import 'feed_screen.dart';
import 'route.dart';
import 'track_screen.dart';
import 'tracks.dart';

/// The demo of funi_audio: a feed of four short sounds (`/`) and a page per
/// track (`/t/<id>`), the mini players of the package (row, card, bar) on
/// one session that a change of page keeps.
class AudioDemoApp extends StatefulWidget {
  /// Creates the demo, playing with [backend] ([audioBackend] when null:
  /// the one the app's main installed).
  const AudioDemoApp({super.key, this.backend});

  /// Opens the channels of the session, null for the global one.
  final AudioBackend? backend;

  @override
  State<AudioDemoApp> createState() => _AudioDemoAppState();
}

class _AudioDemoAppState extends State<AudioDemoApp> {
  late final _session = AudioSession(backend: widget.backend);

  late final _router = AudioDemoRouterDelegate(
    (route, navigator) => _Page(route: route, navigator: navigator),
  );

  @override
  void dispose() {
    _router.dispose();
    _session.dispose();
    super.dispose();
  }

  // The scope is above the router: a change of page keeps the playbacks.
  @override
  Widget build(BuildContext context) => AudioScope(
    session: _session,
    child: MaterialApp.router(
      title: 'funi_audio demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      routeInformationParser: const AudioDemoRouteParser(),
      routerDelegate: _router,
    ),
  );
}

/// The page of a route, its title in the browser tab.
class _Page extends StatelessWidget {
  const _Page({required this.route, required this.navigator});

  final AudioDemoRoute route;
  final AudioDemoNavigator navigator;

  @override
  Widget build(BuildContext context) {
    final track = switch (route.trackId) {
      final id? => demoTrackOf(id),
      null => null,
    };
    return DocumentHead(
      title: track == null
          ? 'funi_audio demo'
          : '${track.title} · funi_audio demo',
      description: 'Track players for funi, the same in Flutter and in html.',
      child: track == null
          ? FeedScreen(navigator: navigator)
          : TrackScreen(
              key: ValueKey(track.id),
              track: track,
              navigator: navigator,
            ),
    );
  }
}
