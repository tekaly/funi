import 'package:funi_audio/funi_audio.dart';
import 'package:funi_ui/funi_ui_material.dart';

import 'route.dart';

/// The page of a track (`/t/<id>`): its card; the bar at the bottom.
class TrackScreen extends StatelessWidget {
  /// Creates the page of [track].
  const TrackScreen({super.key, required this.track, required this.navigator});

  /// The track shown.
  final AudioTrack track;

  /// Opens the pages.
  final AudioDemoNavigator navigator;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: 'Back to the feed',
        onPressed: () => navigator.open(const AudioDemoRoute.feed()),
      ),
      title: const Text('funi_audio demo'),
    ),
    body: SingleChildScrollView(
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 720),
          padding: const EdgeInsets.all(16),
          child: AudioTrackCard(track: track),
        ),
      ),
    ),
    bottomNavigationBar: AudioPlayerBar(
      onOpen: (track) => navigator.open(AudioDemoRoute.track(track.id)),
    ),
  );
}
