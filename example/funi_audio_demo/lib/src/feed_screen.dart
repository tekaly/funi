import 'package:funi_audio/funi_audio.dart';
import 'package:funi_ui/funi_ui_material.dart';

import 'route.dart';
import 'tracks.dart';

/// The feed (`/`): a row per track, a tap on a title opens its page, a
/// switch sets the rule of the session; the bar at the bottom.
class FeedScreen extends StatefulWidget {
  /// Creates the feed.
  const FeedScreen({super.key, required this.navigator});

  /// Opens the pages.
  final AudioDemoNavigator navigator;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  void _open(AudioTrack track) =>
      widget.navigator.open(AudioDemoRoute.track(track.id));

  @override
  Widget build(BuildContext context) {
    final session = AudioSession.of(context);
    return Scaffold(
      appBar: const AppBar(title: Text('funi_audio demo')),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 720),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  title: const Text('Pause the others'),
                  subtitle: const Text(
                    'On: a track that starts pauses the others. '
                    'Off: they play together.',
                  ),
                  value: session.policy == AudioPolicy.exclusive,
                  onChanged: (exclusive) => setState(
                    () => session.policy = exclusive
                        ? AudioPolicy.exclusive
                        : AudioPolicy.mix,
                  ),
                ),
                const Divider(height: 1),
                for (final track in demoTracks)
                  AudioTrackRow(track: track, onTap: () => _open(track)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AudioPlayerBar(onOpen: _open),
    );
  }
}
