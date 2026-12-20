import 'package:funi_ui/funi_ui.dart';

import '../session.dart';
import '../source.dart';

/// Builds with the track of the player of [track]'s id, again each time the
/// player notifies (a field filled in included): a view given another
/// instance of the track shows what the others show.
class LatestTrackBuilder extends StatelessWidget {
  /// Builds [builder] with the track of [track]'s player.
  const LatestTrackBuilder({
    super.key,
    required this.track,
    required this.builder,
  });

  /// The track given to the view.
  final AudioTrack track;

  /// Builds the part drawn from the track.
  final Widget Function(BuildContext context, AudioTrack latest) builder;

  @override
  Widget build(BuildContext context) {
    final player = AudioSession.of(context).player(track);
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) => builder(context, player.track),
    );
  }
}
