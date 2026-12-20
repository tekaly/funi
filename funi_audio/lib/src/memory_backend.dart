import 'dart:async';

import 'backend.dart';
import 'source.dart';

/// A backend for tests and the VM: the duration of each source is given,
/// the position moves only through [advance], a play can be refused.
class MemoryAudioBackend implements AudioBackend {
  /// A backend knowing the [durations] of its sources, [defaultDuration] for
  /// the others. A channel is ready [readyDelay] after it opens.
  MemoryAudioBackend({
    this.durations = const {},
    this.defaultDuration = const Duration(seconds: 30),
    this.readyDelay = Duration.zero,
  });

  /// The duration of each source.
  final Map<AudioSource, Duration> durations;

  /// The duration of a source not in [durations].
  final Duration defaultDuration;

  /// How long a channel takes to be ready.
  final Duration readyDelay;

  /// When true a play is refused: an error event, then an exception. A play
  /// waiting for the sound is cancelled with it.
  bool refusePlay = false;

  final _channels = <MemoryAudioChannel>[];

  /// Every channel opened, closed ones included.
  List<MemoryAudioChannel> get channels => List.unmodifiable(_channels);

  /// The channels not closed.
  List<MemoryAudioChannel> get openChannels =>
      List.unmodifiable(_channels.where((channel) => !channel.closed));

  @override
  MemoryAudioChannel open(AudioSource source) {
    final channel = MemoryAudioChannel._(
      this,
      source,
      durations[source] ?? defaultDuration,
    );
    _channels.add(channel);
    return channel;
  }

  /// Moves the clock: every channel playing moves its position by
  /// [elapsed], and ends at its duration.
  void advance(Duration elapsed) {
    for (final channel in openChannels) {
      channel._advance(elapsed);
    }
  }
}

/// A channel of a [MemoryAudioBackend].
class MemoryAudioChannel implements AudioChannel {
  MemoryAudioChannel._(this._backend, this.source, this._duration) {
    scheduleMicrotask(
      () => _emit(const AudioChannelEvent(AudioChannelEventKind.loading)),
    );
    _readyTimer = Timer(_backend.readyDelay, _becomeReady);
  }

  final MemoryAudioBackend _backend;
  final Duration _duration;
  final _controller = StreamController<AudioChannelEvent>.broadcast();
  late final Timer _readyTimer;
  var _ready = false;
  var _wantsPlay = false;
  var _position = Duration.zero;

  /// The source the channel was opened on.
  final AudioSource source;

  /// True while the sound plays.
  bool get playing => _playing;
  var _playing = false;

  /// True once closed.
  bool get closed => _closed;
  var _closed = false;

  /// How many times [play] was called.
  int get playCalls => _playCalls;
  var _playCalls = 0;

  /// Tells [event] as is, the channel unchanged: a late or a stale event,
  /// as a real backend may tell, for tests. Nothing once closed.
  void tell(AudioChannelEvent event) => _emit(event);

  @override
  Stream<AudioChannelEvent> get events => _controller.stream;

  @override
  Duration get position => _position;

  /// [playing]: false once closed.
  @override
  bool get isPlaying => _playing;

  void _emit(AudioChannelEvent event) {
    if (!_closed) {
      _controller.add(event);
    }
  }

  void _becomeReady() {
    if (_closed) {
      return;
    }
    _ready = true;
    _emit(AudioChannelEvent(AudioChannelEventKind.ready, duration: _duration));
    if (_wantsPlay) {
      _start();
    }
  }

  void _start() {
    _wantsPlay = false;
    if (_position >= _duration) {
      _position = Duration.zero;
    }
    _playing = true;
    _emit(const AudioChannelEvent(AudioChannelEventKind.playing));
  }

  void _advance(Duration elapsed) {
    if (!_playing) {
      return;
    }
    _position += elapsed;
    if (_position >= _duration) {
      _position = _duration;
      _playing = false;
      _emit(const AudioChannelEvent(AudioChannelEventKind.ended));
    }
  }

  @override
  Future<void> play() async {
    _playCalls++;
    if (_closed) {
      throw AudioException('The channel is closed');
    }
    if (_backend.refusePlay) {
      // Nothing plays: a play waiting for the sound is refused too.
      _wantsPlay = false;
      final error = AudioException('The play was refused');
      _emit(AudioChannelEvent(AudioChannelEventKind.error, error: error));
      throw error;
    }
    if (_ready) {
      if (!_playing) {
        _start();
      }
    } else {
      _wantsPlay = true;
    }
  }

  @override
  Future<void> pause() async {
    _wantsPlay = false;
    if (_playing) {
      _playing = false;
      _emit(const AudioChannelEvent(AudioChannelEventKind.paused));
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (position < Duration.zero) {
      _position = Duration.zero;
    } else if (position > _duration) {
      _position = _duration;
    } else {
      _position = position;
    }
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _playing = false;
    _wantsPlay = false;
    _readyTimer.cancel();
    await _controller.close();
  }
}
