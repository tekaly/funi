import 'package:funi_ui/funi_ui.dart';

import '../session.dart';
import '../source.dart';

/// Around the title of a row or of the bar, the target of a tap: 32 high
/// with a line of 20 (`bodyMedium`).
const audioTitlePadding = EdgeInsets.symmetric(vertical: 6);

/// Builds with the track of the player of [track]'s id, again only when the
/// player's track changes (a field filled in, an update): a view given
/// another instance of the track shows what the others show. A change of
/// the position or of the state builds nothing.
class PlayerTrackBuilder extends StatefulWidget {
  /// Builds [builder] with the track of [track]'s player.
  const PlayerTrackBuilder({
    super.key,
    required this.track,
    required this.builder,
  });

  /// The track given to the view.
  final AudioTrack track;

  /// Builds the part drawn from the track.
  final Widget Function(BuildContext context, AudioTrack latest) builder;

  @override
  State<PlayerTrackBuilder> createState() => _PlayerTrackBuilderState();
}

class _PlayerTrackBuilderState extends State<PlayerTrackBuilder> {
  AudioTrackPlayer? _player;

  /// The track of the last build.
  AudioTrack? _built;

  void _changed() {
    final player = _player;
    if (player != null && !identical(player.track, _built)) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _player?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // In build: the session and the track's id may change.
    final player = AudioSession.of(context).player(widget.track);
    if (!identical(player, _player)) {
      _player?.removeListener(_changed);
      _player = player..addListener(_changed);
    }
    final track = _built = player.track;
    return widget.builder(context, track);
  }
}
