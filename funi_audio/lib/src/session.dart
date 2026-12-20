import 'dart:async';

import 'package:funi_ui/funi_ui.dart';

import 'backend.dart';
import 'source.dart';

part 'player.dart';

/// What happens to the others when a track starts.
enum AudioPolicy {
  /// The others playing are paused.
  exclusive,

  /// The others play on, and this track is not paused when another starts.
  mix,
}

/// The playbacks of the app, one per track id. Put it above the router, in
/// an [AudioScope]: a change of page keeps it.
class AudioSession {
  /// A session opening its channels with [backend] ([audioBackend] when
  /// null). When a track starts the others are paused, unless [policy] is
  /// [AudioPolicy.mix]. At most [maxOpenChannels] channels stay open; the
  /// position of a track playing is read every [positionInterval].
  AudioSession({
    AudioBackend? backend,
    this.policy = AudioPolicy.exclusive,
    this.maxOpenChannels = 4,
    this.positionInterval = const Duration(milliseconds: 250),
  }) : backend = backend ?? audioBackend;

  /// Opens the channels.
  final AudioBackend backend;

  /// The rule when a track starts, for the players without their own.
  AudioPolicy policy;

  /// How many channels stay open: opening one more closes the least
  /// recently played channel of a player not active.
  final int maxOpenChannels;

  /// How often the position of a track playing is read and notified.
  final Duration positionInterval;

  final _players = <String, AudioTrackPlayer>{};
  final _current = ValueNotifier<AudioTrackPlayer?>(null);
  var _plays = 0;
  var _disposed = false;

  /// The player of the id of [track], created at the first call.
  ///
  /// A later call keeps the player and its track, and only fills the
  /// fields it lacks (artist, artwork, duration, waveform) from [track]; a
  /// field already set (the title, the source included) is never replaced,
  /// so two views holding two instances of one id agree and never rebuild
  /// each other. When something was filled the player notifies in a
  /// microtask, never during the build calling this. To change a title or a
  /// source, use [updateTrack].
  ///
  /// Throws a [StateError] once the session is disposed.
  AudioTrackPlayer player(AudioTrack track) {
    if (_disposed) {
      throw StateError('The audio session is disposed');
    }
    final player = _players[track.id];
    if (player == null) {
      return _players[track.id] = AudioTrackPlayer._(this, track);
    }
    player._fill(track);
    return player;
  }

  /// Replaces the track of the player of [track]'s id, every field, the way
  /// to change a title or a source; the player notifies in a microtask.
  /// Does nothing when the id is unknown (no player is created).
  void updateTrack(AudioTrack track) {
    _players[track.id]?._replace(track);
  }

  /// The player of [id], null before [player] gave one.
  AudioTrackPlayer? playerOf(String id) => _players[id];

  /// The player started last (the bar shows it), null before any play.
  ValueListenable<AudioTrackPlayer?> get current => _current;

  /// Pauses every player.
  Future<void> pauseAll() async {
    await Future.wait([
      for (final player in List.of(_players.values)) player.pause(),
    ]);
  }

  /// Closes every channel and releases the players, nothing notified: each
  /// player is left idle, a play does nothing, [player] throws.
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    for (final player in List.of(_players.values)) {
      player.dispose();
    }
    _players.clear();
    _current.dispose();
  }

  /// The session of the nearest [AudioScope]; throws without one.
  static AudioSession of(BuildContext context) {
    final session = maybeOf(context);
    if (session == null) {
      throw StateError('No AudioScope above ${context.widget}.');
    }
    return session;
  }

  /// The session of the nearest [AudioScope], null without one.
  static AudioSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AudioScope>()?.session;

  /// Stamps a play: the most recent one has the highest.
  int _nextPlay() => ++_plays;

  /// Makes room for the channel [player] opens: at [maxOpenChannels], closes
  /// the least recently played channel of a player not active.
  void _makeRoom(AudioTrackPlayer player) {
    final open = [
      for (final other in _players.values)
        if (other._channel != null) other,
    ];
    while (open.length >= maxOpenChannels) {
      AudioTrackPlayer? oldest;
      for (final other in open) {
        if (!identical(other, player) &&
            !other.isActive &&
            (oldest == null || other._lastPlayed < oldest._lastPlayed)) {
          oldest = other;
        }
      }
      if (oldest == null) {
        break;
      }
      oldest._release();
      open.remove(oldest);
    }
  }

  /// [player] starts: the others active are paused, not awaited, unless
  /// one of the two mixes.
  void _started(AudioTrackPlayer player) {
    if (player.effectivePolicy == AudioPolicy.exclusive) {
      for (final other in List.of(_players.values)) {
        if (!identical(other, player) &&
            other.isActive &&
            other.effectivePolicy == AudioPolicy.exclusive) {
          unawaited(other.pause());
        }
      }
    }
    _current.value = player;
  }
}

/// Gives an [AudioSession] to the widgets below, read with
/// [AudioSession.of].
class AudioScope extends InheritedWidget {
  /// Gives [session] to [child].
  const AudioScope({super.key, required this.session, required super.child});

  /// The session of the widgets below.
  final AudioSession session;

  @override
  bool updateShouldNotify(AudioScope oldWidget) =>
      !identical(session, oldWidget.session);
}
