import 'dart:async';

import 'package:funi_audio/funi_audio_backend.dart';
import 'package:just_audio/just_audio.dart' as ja;

/// The native backend: one just_audio `AudioPlayer` per channel.
///
/// An url streams with http `Range` requests, an asset is read from the
/// bundle of the app (or of a package). No native player exists before a
/// channel opens.
class JustAudioBackend implements AudioBackend {
  /// A backend opening one `AudioPlayer` per channel.
  JustAudioBackend();

  @override
  AudioChannel open(AudioSource source) => _JustAudioChannel(source);
}

/// A channel: one `AudioPlayer`.
///
/// Its source loads at once. A play asked meanwhile starts once the sound
/// is ready (the channel keeps it, just_audio's own play is called then),
/// and so does a seek.
class _JustAudioChannel implements AudioChannel {
  _JustAudioChannel(AudioSource source) {
    scheduleMicrotask(() => _announce(AudioChannelEventKind.loading));
    _subscriptions.addAll([
      _player.playerStateStream.listen(_onState),
      _player.durationStream.listen(_onDuration),
      // Only the errors: a source that cannot play, a stream that breaks.
      _player.playbackEventStream.listen((_) {}, onError: _fail),
    ]);
    unawaited(_load(source));
  }

  final _player = ja.AudioPlayer();
  final _controller = StreamController<AudioChannelEvent>.broadcast();
  final _subscriptions = <StreamSubscription<void>>[];

  var _closed = false;
  var _ready = false;

  /// The duration told by the last ready event.
  Duration? _readyDuration;

  /// A play asked, waiting for the sound or playing: cleared by a pause,
  /// the end, a failure and the close.
  var _wantsPlay = false;

  /// A seek asked before the sound is ready, applied once it is.
  Duration? _pendingSeek;

  /// The position when closed.
  Duration? _closedPosition;

  /// The error of the sound, once it has one.
  AudioException? _failure;

  /// The last loading, playing, paused or ended told.
  AudioChannelEventKind? _last;

  /// Whether the sound plays as far as the events told.
  var _toldPlaying = false;

  void _emit(AudioChannelEvent event) {
    if (!_closed) {
      _controller.add(event);
    }
  }

  /// Tells a state of the playback, once while it lasts.
  void _announce(AudioChannelEventKind kind) {
    if (_last != kind) {
      _last = kind;
      _emit(AudioChannelEvent(kind));
    }
  }

  Future<void> _load(AudioSource source) async {
    // The seek and the play of the turn opening the channel come first: the
    // sound loads from the position asked.
    await Future<void>.value();
    if (_closed) {
      return;
    }
    final initialPosition = _pendingSeek;
    try {
      final duration = await _player.setAudioSource(
        _justAudioSource(source),
        initialPosition: initialPosition,
      );
      if (_closed) {
        return;
      }
      // Seeks asked while the sound loaded, or while the one before them
      // is applied: the last one wins. The pending seek stays (and is the
      // position) until nothing new came, with no await before _ready.
      var applied = initialPosition;
      while (true) {
        final seek = _pendingSeek;
        if (seek == null || seek == applied) {
          _pendingSeek = null;
          break;
        }
        applied = seek;
        await _player.seek(seek);
        if (_closed) {
          return;
        }
      }
      _ready = true;
      _readyDuration = duration ?? _player.duration;
      _emit(
        AudioChannelEvent(
          AudioChannelEventKind.ready,
          duration: _readyDuration,
        ),
      );
      if (_wantsPlay) {
        _startPlaying();
      }
    } on Object catch (error) {
      // Closed meanwhile: the interrupted load is no failure.
      _fail(error);
    }
  }

  void _onState(ja.PlayerState state) {
    if (_closed || !_ready) {
      return;
    }
    switch (state.processingState) {
      case ja.ProcessingState.idle:
        break;
      case ja.ProcessingState.loading:
      case ja.ProcessingState.buffering:
        _announce(AudioChannelEventKind.loading);
      case ja.ProcessingState.ready:
        if (state.playing) {
          if (!_toldPlaying || _last == AudioChannelEventKind.loading) {
            _toldPlaying = true;
            _announce(AudioChannelEventKind.playing);
          }
        } else if (_toldPlaying) {
          _toldPlaying = false;
          _announce(AudioChannelEventKind.paused);
        }
      case ja.ProcessingState.completed:
        if (_last != AudioChannelEventKind.ended) {
          _toldPlaying = false;
          _wantsPlay = false;
          _announce(AudioChannelEventKind.ended);
          // just_audio keeps playing true at the end: paused, the next
          // play (after a seek) starts the sound again.
          unawaited(_player.pause().then<void>((_) {}, onError: (Object _) {}));
        }
    }
  }

  /// The duration may come after the sound is ready (a stream): told then.
  void _onDuration(Duration? duration) {
    if (_ready && duration != null && duration != _readyDuration) {
      _readyDuration = duration;
      _emit(AudioChannelEvent(AudioChannelEventKind.ready, duration: duration));
    }
  }

  void _fail(Object error) {
    if (_closed || _failure != null) {
      return;
    }
    final failure = _failure = AudioException('The sound cannot play: $error');
    _wantsPlay = false;
    _emit(AudioChannelEvent(AudioChannelEventKind.error, error: failure));
  }

  /// Calls just_audio's play, never awaited to its end: its future
  /// completes when the playback stops.
  void _startPlaying() {
    unawaited(
      _player.play().then<void>(
        (_) {},
        onError: (Object error) {
          if (_wantsPlay) {
            _fail(error);
          }
        },
      ),
    );
  }

  @override
  Stream<AudioChannelEvent> get events => _controller.stream;

  @override
  Duration get position => _closedPosition ?? _pendingSeek ?? _player.position;

  /// Starts the sound, once it is ready if it is not yet. A sound that
  /// cannot load tells it by an error event, a play asked after that
  /// throws.
  @override
  Future<void> play() async {
    if (_closed) {
      throw AudioException('The channel is closed');
    }
    final failure = _failure;
    if (failure != null) {
      throw failure;
    }
    _wantsPlay = true;
    if (_ready) {
      _startPlaying();
    }
  }

  /// Pauses the sound, or cancels the play waiting for it.
  @override
  Future<void> pause() async {
    _wantsPlay = false;
    if (!_closed && _ready) {
      await _player.pause();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (_closed) {
      return;
    }
    final target = position < Duration.zero ? Duration.zero : position;
    if (_ready) {
      await _player.seek(target);
    } else {
      _pendingSeek = target;
    }
  }

  /// Stops the sound and frees the player (the download stops).
  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closedPosition = position;
    _closed = true;
    _wantsPlay = false;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    await _controller.close();
    try {
      await _player.dispose();
    } on Object {
      // Nothing left to free.
    }
  }
}

ja.AudioSource _justAudioSource(AudioSource source) => switch (source) {
  AudioUrlSource(:final url) => ja.AudioSource.uri(url),
  AudioAssetSource(:final key) => ja.AudioSource.asset(key),
};
