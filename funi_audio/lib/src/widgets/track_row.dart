import 'package:funi_ui/funi_ui_material.dart';

import '../source.dart';
import 'play_button.dart';
import 'player_track.dart';
import 'time_text.dart';
import 'waveform_bars.dart';

/// A track in a feed: the play button, `title · artist` (a tap calls
/// [onTap]), the time, and the waveform below.
///
/// The waveform takes taps only: a finger on a row scrolls the feed.
class AudioTrackRow extends StatelessWidget {
  /// The row of [track]; [onTap] opens it (the app's route).
  const AudioTrackRow({super.key, required this.track, this.onTap});

  /// The track; the one of its player is the one drawn.
  final AudioTrack track;

  /// Called on a tap on the title, null for none.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // No padding above: the title's own padding makes its target 32 high
    // ([audioTitlePadding]), right above the strip.
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AudioPlayButton(track: track, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: PlayerTrackBuilder(
                        track: track,
                        builder: (context, latest) {
                          final artist = latest.artist;
                          final title = Padding(
                            padding: audioTitlePadding,
                            child: Text(
                              artist == null
                                  ? latest.title
                                  : '${latest.title} · $artist',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          );
                          if (onTap == null) {
                            return title;
                          }
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(onTap: onTap, child: title),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    AudioTimeText(
                      track: track,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                AudioWaveformBars(
                  track: track,
                  height: 32,
                  barCount: 64,
                  draggable: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
