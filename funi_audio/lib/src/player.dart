part of 'session.dart';

/// Where the playback of a track is.
enum AudioPlaybackState {
  /// Never played: no channel yet.
  idle,

  /// A play waits for the sound.
  loading,

  /// The sound plays.
  playing,

  /// The sound is paused.
  paused,

  /// The sound reached its end: the next play starts from 0.
  ended,

  /// The sound cannot play ([AudioTrackPlayer.error] says why): the next
  /// play retries.
  error,
}

/// The one playback of a track: every view of the track shows and drives
/// it. Given by [AudioSession.player], never created directly.
///
/// An app never calls [dispose]: the session does, when it is disposed
/// ([AudioSession.dispose]). If an app calls it anyway, the track stops and
/// its views stop updating.
class AudioTrackPlayer extends ChangeNotifier {
  AudioTrackPlayer._(this._session, this._track);

  final AudioSession _session;
  AudioTrack _track;
  var _state = AudioPlaybackState.idle;
  var _position = Duration.zero;
  Duration? _channelDuration;
  Object? _error;
  AudioChannel? _channel;
  StreamSubscription<AudioChannelEvent>? _events;
  Timer? _ticker;

  /// When it was last played, for the session's channel limit.
  var _lastPlayed = 0;

  /// Bumped by each play and pause: the failure of an older play is
  /// ignored.
  var _request = 0;
  var _trackChangeScheduled = false;
  var _disposed = false;

  /// The track of its id: the first given to [AudioSession.player], its
  /// missing fields filled by the later ones, or the one of
  /// [AudioSession.updateTrack].
  AudioTrack get track => _track;

  /// Where the playback is.
  AudioPlaybackState get state => _state;

  /// Where the sound is; notified at most every
  /// [AudioSession.positionInterval] while it plays.
  Duration get position => _position;

  /// The duration: the channel's once ready, else the track's or its
  /// waveform's; null when none is known.
  Duration? get duration =>
      _channelDuration ?? _track.duration ?? _track.waveform?.duration;

  /// Why it cannot play (a play refused, a source not found), null
  /// otherwise.
  Object? get error => _error;

  /// The rule when this track starts or another one does; null: the
  /// session's.
  AudioPolicy? policy;

  /// [policy], or the session's when null.
  AudioPolicy get effectivePolicy => policy ?? _session.policy;

  /// The part played, from 0 to 1; 0 while the duration is unknown or zero.
  double get fraction {
    final duration = this.duration;
    if (duration == null || duration <= Duration.zero) {
      return 0;
    }
    return (_position.inMicroseconds / duration.inMicroseconds).clamp(0.0, 1.0);
  }

  /// Whether it loads or plays: a play button then shows pause.
  bool get isActive =>
      _state == AudioPlaybackState.loading ||
      _state == AudioPlaybackState.playing;

  /// Plays the track, from 0 once ended; pauses the others unless this
  /// track or the other one mixes.
  ///
  /// The channel opens at the first play and its play is called at once,
  /// nothing awaited before: a play in a tap stays one (Safari refuses it
  /// otherwise). A play refused puts the player in error; the future
  /// completes all the same. An exception of a listener is no error of the
  /// sound: the future completes with it.
  Future<void> play() async {
    if (_disposed || _session._disposed || isActive) {
      return;
    }
    final request = ++_request;
    _lastPlayed = _session._nextPlay();
    var channel = _channel;
    if (channel == null) {
      // The players whose channel closes notify: outside the try below.
      _session._makeRoom(this);
    }
    // Only the calls of the backend and the channel: their failure is the
    // sound's, a listener's is not.
    Future<void>? seeking;
    final Future<void> playing;
    try {
      if (_state == AudioPlaybackState.ended) {
        _position = Duration.zero;
        if (channel != null) {
          seeking = channel.seek(Duration.zero);
        }
      }
      if (channel == null) {
        channel = _open();
        if (_position > Duration.zero) {
          seeking = channel.seek(_position);
        }
      }
      playing = channel.play();
    } on Object catch (error) {
      seeking?.ignore();
      _failPlay(request, channel, error);
      return;
    }
    // Handled even when a listener throws below.
    final played = Future.wait([?seeking, playing]).then<void>(
      (_) {},
      onError: (Object error) => _failPlay(request, channel, error),
    );
    _error = null;
    try {
      _set(state: AudioPlaybackState.loading);
    } finally {
      // The rule applies even when a listener throws.
      _session._started(this);
    }
    await played;
  }

  /// The play of [request] on [channel] failed: in error, unless a play or
  /// a pause came since or the channel changed.
  void _failPlay(int request, AudioChannel? channel, Object error) {
    if (request == _request && identical(channel, _channel)) {
      _fail(error);
    }
  }

  /// Pauses the track; a play waiting for the sound is cancelled.
  Future<void> pause() async {
    if (!isActive) {
      return;
    }
    _request++;
    _set(state: AudioPlaybackState.paused);
    final channel = _channel;
    if (channel == null) {
      return;
    }
    try {
      await channel.pause();
    } on Object catch (error) {
      if (identical(channel, _channel)) {
        _fail(error);
      }
      return;
    }
    if (identical(channel, _channel)) {
      _set(position: channel.position);
    }
  }

  /// Pauses the track when active, else plays it.
  Future<void> toggle() => isActive ? pause() : play();

  /// Moves to [position], clamped to the duration. Without a channel the
  /// position is kept for the next play: a seek opens nothing.
  Future<void> seek(Duration position) async {
    if (_disposed) {
      return;
    }
    final duration = this.duration;
    var target = position < Duration.zero ? Duration.zero : position;
    if (duration != null && target > duration) {
      target = duration;
    }
    // Moved back from the end: the next play starts there, not from 0.
    final leavesEnd =
        _state == AudioPlaybackState.ended &&
        (duration == null || target < duration);
    if (leavesEnd) {
      _state = AudioPlaybackState.paused;
    }
    if (leavesEnd || target != _position) {
      _position = target;
      notifyListeners();
    }
    final channel = _channel;
    if (channel == null) {
      return;
    }
    try {
      await channel.seek(target);
    } on Object catch (error) {
      if (identical(channel, _channel)) {
        _fail(error);
      }
    }
  }

  /// Moves to [fraction] of the duration (0 to 1, a tap on a waveform);
  /// nothing while the duration is unknown, nor for a fraction not finite
  /// (NaN, infinity).
  Future<void> seekFraction(double fraction) async {
    final duration = this.duration;
    if (duration == null || !fraction.isFinite) {
      return;
    }
    await seek(duration * fraction.clamp(0, 1));
  }

  /// Opens the channel and listens to it at once: its events are not
  /// replayed.
  AudioChannel _open() {
    final channel = _channel = _session.backend.open(_track.source);
    _events = channel.events.listen(
      (event) {
        if (identical(channel, _channel)) {
          _onEvent(channel, event);
        }
      },
      onError: (Object error) {
        if (identical(channel, _channel)) {
          _fail(error);
        }
      },
    );
    return channel;
  }

  void _onEvent(AudioChannel channel, AudioChannelEvent event) {
    switch (event.kind) {
      case AudioChannelEventKind.loading:
        // Waiting for data while playing; a pause asked before stays.
        if (_state == AudioPlaybackState.playing) {
          _set(state: AudioPlaybackState.loading);
        }
      case AudioChannelEventKind.ready:
        final duration = event.duration;
        if (duration != null && duration != _channelDuration) {
          _channelDuration = duration;
          notifyListeners();
        }
      case AudioChannelEventKind.playing:
        // Not asked: a start outside the app if the sound plays now, else
        // a stale one (told before a pause of the player, handled after
        // it). The event says what was, the channel what is.
        if (isActive) {
          _set(state: AudioPlaybackState.playing, position: channel.position);
        } else if (channel.isPlaying) {
          _startedOutside(channel);
        }
      case AudioChannelEventKind.paused:
        _set(
          state: isActive ? AudioPlaybackState.paused : null,
          position: channel.position,
        );
      case AudioChannelEventKind.ended:
        _set(state: AudioPlaybackState.ended, position: channel.position);
      case AudioChannelEventKind.error:
        _fail(event.error ?? AudioException('The sound cannot play'));
    }
  }

  /// [channel] plays while the player did not ask (a control outside the
  /// app, a media key): a start all the same, as [play] without its call.
  void _startedOutside(AudioChannel channel) {
    _request++;
    _lastPlayed = _session._nextPlay();
    _error = null;
    try {
      _set(state: AudioPlaybackState.playing, position: channel.position);
    } finally {
      // The rule applies even when a listener throws.
      _session._started(this);
    }
  }

  /// Sets [state] and [position] when given, notifies once if either
  /// changed; the position is read periodically only while playing.
  void _set({AudioPlaybackState? state, Duration? position}) {
    var changed = false;
    if (state != null && state != _state) {
      _state = state;
      changed = true;
      _updateTicker();
    }
    if (position != null && position != _position) {
      _position = position;
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }

  void _updateTicker() {
    if (_state == AudioPlaybackState.playing && _channel != null) {
      _ticker ??= Timer.periodic(_session.positionInterval, (_) {
        final channel = _channel;
        if (channel != null) {
          _set(position: channel.position);
        }
      });
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  /// In error: the channel closed (the next play opens a new one), the
  /// position kept.
  void _fail(Object error) {
    _error = error;
    _closeChannel();
    _state = AudioPlaybackState.error;
    _updateTicker();
    notifyListeners();
  }

  /// Closes the channel, its position kept for the next play; notifies
  /// nothing.
  void _closeChannel() {
    final channel = _channel;
    if (channel == null) {
      return;
    }
    _channel = null;
    unawaited(_events?.cancel());
    _events = null;
    _updateTicker();
    _position = channel.position;
    channel.close().ignore();
  }

  /// Closes the channel of a player not active, for the session's limit.
  void _release() {
    final position = _position;
    _closeChannel();
    if (_position != position) {
      notifyListeners();
    }
  }

  /// Fills the fields [track] has and the stored track lacks (artist,
  /// artwork, duration, waveform); a field already set is kept. A change
  /// notifies in a microtask.
  void _fill(AudioTrack track) {
    final current = _track;
    final artist = current.artist ?? track.artist;
    final artworkUrl = current.artworkUrl ?? track.artworkUrl;
    final duration = current.duration ?? track.duration;
    final waveform = current.waveform ?? track.waveform;
    if (artist == current.artist &&
        artworkUrl == current.artworkUrl &&
        duration == current.duration &&
        identical(waveform, current.waveform)) {
      return;
    }
    _track = AudioTrack(
      id: current.id,
      source: current.source,
      title: current.title,
      artist: artist,
      artworkUrl: artworkUrl,
      duration: duration,
      waveform: waveform,
    );
    _scheduleTrackChange();
  }

  /// Replaces the stored track by [track]; a change notifies in a
  /// microtask.
  ///
  /// A new source closes the open channel and starts over: position 0,
  /// idle, no error. A player playing stops (no restart); the next play
  /// opens a channel on the new source.
  void _replace(AudioTrack track) {
    final changed = !_sameTrack(_track, track);
    final newSource = track.source != _track.source;
    _track = track;
    if (newSource) {
      _request++;
      _closeChannel();
      _position = Duration.zero;
      _channelDuration = null;
      _error = null;
      _state = AudioPlaybackState.idle;
      _updateTicker();
    }
    if (changed) {
      _scheduleTrackChange();
    }
  }

  void _scheduleTrackChange() {
    if (!_trackChangeScheduled) {
      _trackChangeScheduled = true;
      scheduleMicrotask(() {
        _trackChangeScheduled = false;
        if (!_disposed) {
          notifyListeners();
        }
      });
    }
  }

  /// Stops the track for good: its channel closed, idle, nothing notified
  /// after; a play then does nothing.
  ///
  /// An app never calls it: the session does, when it is disposed
  /// ([AudioSession.dispose]). If an app calls it anyway, the track stops
  /// and its views stop updating.
  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _request++;
    _closeChannel();
    _error = null;
    _state = AudioPlaybackState.idle;
    super.dispose();
  }
}

/// Whether [a] and [b] show and play the same (a waveform by identity).
bool _sameTrack(AudioTrack a, AudioTrack b) =>
    identical(a, b) ||
    (a.id == b.id &&
        a.source == b.source &&
        a.title == b.title &&
        a.artist == b.artist &&
        a.artworkUrl == b.artworkUrl &&
        a.duration == b.duration &&
        identical(a.waveform, b.waveform));
