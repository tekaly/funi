import 'package:funi_ui/funi_ui.dart';

import '../session.dart';
import '../source.dart';

/// The time as `m:ss`, `h:mm:ss` from one hour; the seconds are cut, not
/// rounded. A negative time is 0:00.
String formatAudioTime(Duration d) {
  final seconds = d.isNegative ? 0 : d.inSeconds;
  final h = seconds ~/ 3600;
  final m = seconds % 3600 ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// What an [AudioTimeText] shows.
enum AudioTimeTextMode {
  /// `0:12 / 1:05`: the position alone while the duration is unknown.
  positionAndDuration,

  /// `0:12`.
  position,

  /// `1:05`: `0:00` while it is unknown.
  duration,
}

/// The time of a track: where it is and how long it lasts, read from the
/// player of the [AudioSession] above.
class AudioTimeText extends StatelessWidget {
  /// The time of [track].
  const AudioTimeText({
    super.key,
    required this.track,
    this.mode = AudioTimeTextMode.positionAndDuration,
    this.style,
  });

  /// The track; the one of its player (the first given, filled in by the
  /// later ones) is the one drawn.
  final AudioTrack track;

  /// What is shown.
  final AudioTimeTextMode mode;

  /// The style of the text, the one around by default.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final player = AudioSession.of(context).player(track);
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final position = formatAudioTime(player.position);
        final duration = player.duration;
        final text = switch (mode) {
          AudioTimeTextMode.position => position,
          AudioTimeTextMode.duration => formatAudioTime(
            duration ?? Duration.zero,
          ),
          AudioTimeTextMode.positionAndDuration =>
            duration == null
                ? position
                : '$position / ${formatAudioTime(duration)}',
        };
        return Text(text, style: style);
      },
    );
  }
}
