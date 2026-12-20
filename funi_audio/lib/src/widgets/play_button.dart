import 'dart:async';
import 'package:funi_ui/funi_ui_material.dart';

import '../session.dart';
import '../source.dart';
import 'glyphs.dart';

/// The play and pause button of a track, read from the player of the
/// [AudioSession] above.
///
/// It shows pause while the track loads or plays (a progress ring while it
/// loads). When the track cannot play it shows the play glyph on the error
/// container and "Can't play": a press retries.
class AudioPlayButton extends StatelessWidget {
  /// The button of [track], [size] wide and high.
  const AudioPlayButton({super.key, required this.track, this.size = 40});

  /// The track; the one of its player (the first given, filled in by the
  /// later ones) is the one drawn.
  final AudioTrack track;

  /// The width and height of the button.
  final double size;

  @override
  Widget build(BuildContext context) {
    final player = AudioSession.of(context).player(track);
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final title = player.track.title;
        final state = player.state;
        final failed = state == AudioPlaybackState.error;
        final Widget icon;
        if (state == AudioPlaybackState.loading) {
          icon = SizedBox(
            width: size * 0.5,
            height: size * 0.5,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: scheme.onPrimary,
            ),
          );
        } else {
          icon = audioGlyph(
            player.isActive ? audioPauseGlyphPath : audioPlayGlyphPath,
            size: size * 0.6,
            color: failed ? scheme.onErrorContainer : scheme.onPrimary,
          );
        }
        return IconButton.filled(
          onPressed: () => unawaited(player.toggle()),
          tooltip: failed
              ? "Can't play $title"
              : player.isActive
              ? 'Pause $title'
              : 'Play $title',
          style: IconButton.styleFrom(
            minimumSize: Size(size, size),
            padding: EdgeInsets.zero,
            backgroundColor: failed ? scheme.errorContainer : null,
            foregroundColor: failed ? scheme.onErrorContainer : null,
          ),
          icon: icon,
        );
      },
    );
  }
}
