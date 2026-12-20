import 'dart:async';
import 'dart:math' as math;

import 'package:funi_ui/funi_ui_material.dart';
import 'package:tekartik_audio_waveform/audio_waveform.dart';

import '../session.dart';
import '../source.dart';
import 'time_text.dart';

/// The height of the quietest bar, over the height of the strip: silence
/// still shows.
const _minimumBarHeight = 0.06;

/// The preview of a track as bars, the part played in the primary color.
///
/// A tap on a bar seeks to its start. With [draggable] a drag on the strip
/// seeks too, once, where it ends (the bars follow the pointer meanwhile);
/// without it the strip has no pan callback and html leaves the touch to
/// the page, so a feed can scroll over it.
///
/// A screen reader reads the strip as an image: "Seek <title>, 0:12 of
/// 1:05".
class AudioWaveformBars extends StatefulWidget {
  /// The bars of [track]: [barCount] of them in a strip [height] high,
  /// [gap] apart.
  const AudioWaveformBars({
    super.key,
    required this.track,
    this.height = 32,
    this.barCount = 64,
    this.gap = 1,
    this.draggable = true,
  });

  /// The track; the one of its player (the first given, filled in by the
  /// later ones) is the one drawn.
  final AudioTrack track;

  /// The height of the strip.
  final double height;

  /// How many bars, whatever the width.
  final int barCount;

  /// The space between two bars.
  final double gap;

  /// Whether a drag seeks.
  final bool draggable;

  @override
  State<AudioWaveformBars> createState() => _AudioWaveformBarsState();
}

class _AudioWaveformBarsState extends State<AudioWaveformBars> {
  /// The part shown played while dragging, null otherwise.
  double? _dragFraction;

  /// A drag may be followed by a click on the bar under the pointer.
  var _ignoreTaps = false;
  Timer? _tapGuard;

  AudioWaveform? _waveform;
  int? _columnsFor;
  List<double> _heights = const [];

  @override
  void dispose() {
    _tapGuard?.cancel();
    super.dispose();
  }

  /// The height of each bar over the height of the strip, computed once
  /// per waveform and bar count.
  List<double> _heightsOf(AudioWaveform? waveform, int count) {
    if (!identical(waveform, _waveform) || count != _columnsFor) {
      _waveform = waveform;
      _columnsFor = count;
      final peak = waveform?.peak ?? 0;
      final columns = waveform?.columns(count);
      _heights = [
        for (var i = 0; i < count; i++)
          if (columns == null || peak <= 0)
            _minimumBarHeight
          else
            math.max(columns[i].peak / peak, _minimumBarHeight),
      ];
    }
    return _heights;
  }

  /// Where [dx] is over the width of the strip, 0 to 1; null when the
  /// width is not known (no layout, as on the VM) or [dx] is not a number.
  double? _fractionAt(double dx) {
    final box = context.findRenderObject();
    final width = box is RenderBox ? box.size.width : null;
    if (width == null || !width.isFinite || width <= 0 || dx.isNaN) {
      return null;
    }
    return (dx / width).clamp(0.0, 1.0);
  }

  void _dragStarted(DragStartDetails details) {
    _tapGuard?.cancel();
    _ignoreTaps = true;
    _following(_fractionAt(details.localPosition.dx));
  }

  void _following(double? fraction) {
    if (fraction != null && fraction != _dragFraction) {
      setState(() => _dragFraction = fraction);
    }
  }

  void _dragEnded(AudioTrackPlayer player, DragEndDetails details) {
    final fraction = _fractionAt(details.localPosition.dx) ?? _dragFraction;
    _dragStopped();
    if (fraction != null) {
      unawaited(player.seekFraction(fraction));
    }
  }

  /// Clears the drag; taps stay ignored until the click of its pointer up
  /// is past.
  void _dragStopped() {
    if (_dragFraction != null) {
      setState(() => _dragFraction = null);
    }
    _tapGuard?.cancel();
    _tapGuard = Timer(Duration.zero, () => _ignoreTaps = false);
  }

  void _tapped(AudioTrackPlayer player, int index) {
    if (_ignoreTaps) {
      return;
    }
    unawaited(player.seekFraction(index / widget.barCount));
  }

  @override
  Widget build(BuildContext context) {
    final player = AudioSession.of(context).player(widget.track);
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final track = player.track;
        final count = widget.barCount;
        final heights = _heightsOf(track.waveform, count);
        final played = ((_dragFraction ?? player.fraction) * count).floor();
        final duration = player.duration;
        final time = formatAudioTime(player.position);
        final label =
            'Seek ${track.title}, $time'
            '${duration == null ? '' : ' of ${formatAudioTime(duration)}'}';
        final strip = SizedBox(
          height: widget.height,
          child: Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => _tapped(player, i),
                    // The whole height of the strip takes the tap, not
                    // only the bar.
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: widget.gap / 2),
                      child: SizedBox(
                        height: widget.height,
                        child: Align(
                          child: Container(
                            height: widget.height * heights[i],
                            color: i < played
                                ? scheme.primary
                                : scheme.outlineVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        final bars = Semantics(
          image: true,
          label: label,
          child: ExcludeSemantics(child: strip),
        );
        if (!widget.draggable) {
          return bars;
        }
        return GestureDetector(
          onPanStart: _dragStarted,
          onPanUpdate: (details) =>
              _following(_fractionAt(details.localPosition.dx)),
          onPanEnd: (details) => _dragEnded(player, details),
          onPanCancel: _dragStopped,
          child: bars,
        );
      },
    );
  }
}
