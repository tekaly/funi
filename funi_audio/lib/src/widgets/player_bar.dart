import 'package:funi_ui/funi_ui_material.dart';

import '../session.dart';
import '../source.dart';
import 'play_button.dart';
import 'player_track.dart';
import 'time_text.dart';
import 'waveform_bars.dart';

/// The bar at the bottom of every page: the track started last, its play
/// button, title (a tap calls [onOpen]), a thin waveform and the position.
/// Nothing while no track has started.
///
/// Put it in `Scaffold.bottomNavigationBar` of each page, the session above
/// the router keeps the playback across pages.
class AudioPlayerBar extends StatelessWidget {
  /// The bar of the session above; [onOpen] opens a track (the app's
  /// route).
  const AudioPlayerBar({super.key, this.onOpen});

  /// Called with the track on a tap on the title, null for none.
  final void Function(AudioTrack track)? onOpen;

  @override
  Widget build(BuildContext context) {
    final session = AudioSession.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: session.current,
      builder: (context, _) {
        final player = session.current.value;
        if (player == null) {
          return const SizedBox.shrink();
        }
        final track = player.track;
        final onOpen = this.onOpen;
        return Material(
          color: theme.colorScheme.surfaceContainer,
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  AudioPlayButton(track: track, size: 40),
                  const SizedBox(width: 12),
                  Flexible(
                    child: PlayerTrackBuilder(
                      track: track,
                      builder: (context, latest) {
                        final title = Padding(
                          padding: audioTitlePadding,
                          child: Text(
                            latest.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        );
                        if (onOpen == null) {
                          return title;
                        }
                        return InkWell(
                          onTap: () => onOpen(player.track),
                          child: title,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AudioWaveformBars(
                      track: track,
                      height: 24,
                      barCount: 48,
                    ),
                  ),
                  const SizedBox(width: 12),
                  AudioTimeText(
                    track: track,
                    mode: AudioTimeTextMode.position,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
