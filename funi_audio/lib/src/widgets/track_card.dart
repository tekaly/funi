import 'package:funi_ui/funi_ui_material.dart';

import '../source.dart';
import 'latest_track.dart';
import 'play_button.dart';
import 'time_text.dart';
import 'waveform_bars.dart';

/// A track on its own page: the artwork (a plain box without one), the
/// title and artist, a big play button, a tall waveform and the time, the
/// position on the left and the duration on the right.
class AudioTrackCard extends StatelessWidget {
  /// The card of [track].
  const AudioTrackCard({super.key, required this.track});

  /// The track; the one of its player is the one drawn.
  final AudioTrack track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        LatestTrackBuilder(
          track: track,
          builder: (context, latest) {
            final artwork = latest.artworkUrl;
            final artist = latest.artist;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: artwork == null
                      ? Container(
                          width: 96,
                          height: 96,
                          color: theme.colorScheme.surfaceContainerHighest,
                        )
                      : Image.network(
                          artwork,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(latest.title, style: theme.textTheme.titleLarge),
                      if (artist != null)
                        Text(artist, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      AudioPlayButton(track: track, size: 56),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        AudioWaveformBars(track: track, height: 64, barCount: 120),
        const SizedBox(height: 4),
        Row(
          children: [
            AudioTimeText(
              track: track,
              mode: AudioTimeTextMode.position,
              style: theme.textTheme.bodySmall,
            ),
            const Spacer(),
            AudioTimeText(
              track: track,
              mode: AudioTimeTextMode.duration,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
