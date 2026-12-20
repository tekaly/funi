import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'backend.dart';
import 'source.dart';

/// The backend of the browser: one audio element per channel, never added
/// to the page.
class BrowserAudioBackend implements AudioBackend {
  /// A backend putting [assetPrefix] before the key of an asset to build
  /// its url.
  BrowserAudioBackend({this.assetPrefix = ''});

  /// Put before the key of an asset: empty in jaspr (the key is relative
  /// to the page), `assets/` in Flutter web.
  final String assetPrefix;

  /// The url of [source]: an asset's is [assetPrefix] then its key.
  String _urlOf(AudioSource source) => switch (source) {
    AudioUrlSource(:final url) => url.toString(),
    AudioAssetSource(:final key) => '$assetPrefix$key',
  };

  @override
  BrowserAudioChannel open(AudioSource source) =>
      BrowserAudioChannel._(_urlOf(source));
}

/// A channel of a [BrowserAudioBackend]: one audio element.
class BrowserAudioChannel implements AudioChannel {
  BrowserAudioChannel._(String url) : element = web.HTMLAudioElement() {
    element.preload = 'metadata';
    _subscriptions.addAll([
      _on('loadstart', (_) => _emit(AudioChannelEventKind.loading)),
      // Waiting for data while playing; the player's `playing` restores the
      // state once the data came.
      _on('waiting', (_) {
        // Before the metadata the loadstart tells it already.
        if (_metadataLoaded) {
          _emit(AudioChannelEventKind.loading);
        }
      }),
      _on('loadedmetadata', (_) => _loadedMetadata()),
      _on('durationchange', (_) => _durationChanged()),
      // A new source on the element: its metadata tell a new ready.
      _on('emptied', (_) => _metadataLoaded = false),
      _on('playing', (_) => _emit(AudioChannelEventKind.playing)),
      _on('pause', (_) {
        // At the end the browser pauses then tells ended: ended only. The
        // event is queued: after a pause then a play in the same task the
        // element plays again, and a paused would be stale.
        if (element.paused && !element.ended) {
          _emit(AudioChannelEventKind.paused);
        }
      }),
      _on('ended', (_) => _emit(AudioChannelEventKind.ended)),
      _on('error', (_) => _mediaError()),
    ]);
    element.src = url;
  }

  /// The element playing the sound, never in the page.
  final web.HTMLAudioElement element;

  final _controller = StreamController<AudioChannelEvent>.broadcast();
  final _subscriptions = <StreamSubscription<web.Event>>[];

  /// A seek asked before the metadata, applied once they are loaded.
  Duration? _pendingSeek;

  /// The duration of the last ready event, to tell a change only.
  Duration? _readyDuration;

  /// True once the metadata are loaded (the first ready is told).
  var _metadataLoaded = false;

  /// The position when closed.
  Duration? _closedPosition;

  /// The error of the element, once it has one.
  AudioException? _mediaFailure;

  var _closed = false;

  StreamSubscription<web.Event> _on(
    String type,
    void Function(web.Event event) onEvent,
  ) => web.EventStreamProvider<web.Event>(
    type,
  ).forTarget(element).listen(onEvent);

  void _emit(AudioChannelEventKind kind, {Duration? duration, Object? error}) {
    if (!_closed) {
      _controller.add(
        AudioChannelEvent(kind, duration: duration, error: error),
      );
    }
  }

  void _loadedMetadata() {
    final pending = _pendingSeek;
    if (pending != null) {
      _pendingSeek = null;
      // Kept by most browsers as the start position, applied here if not.
      final seconds = _seconds(pending);
      if ((element.currentTime - seconds).abs() > 0.001) {
        element.currentTime = seconds;
      }
    }
    _metadataLoaded = true;
    _emitReady();
  }

  /// The duration of the element, null when unknown: NaN or Infinity (a
  /// live stream).
  Duration? _elementDuration() {
    final seconds = element.duration;
    return seconds.isFinite ? _duration(seconds) : null;
  }

  void _emitReady() {
    final duration = _elementDuration();
    _readyDuration = duration;
    _emit(AudioChannelEventKind.ready, duration: duration);
  }

  /// A new duration once the metadata are known (a stream whose length is
  /// refined, as just_audio tells it): a second ready. Before the metadata,
  /// or while the element reloads, the ready of the metadata tells it.
  void _durationChanged() {
    if (_metadataLoaded &&
        element.readyState >= web.HTMLMediaElement.HAVE_METADATA &&
        _elementDuration() != _readyDuration) {
      _emitReady();
    }
  }

  void _mediaError() {
    _emit(AudioChannelEventKind.error, error: _mediaException());
  }

  /// The error of the element (a source not found): one instance, the
  /// event's and the one a play throws.
  AudioException _mediaException() => _mediaFailure ??= AudioException(
    'The sound cannot play: media error ${element.error?.code}',
  );

  @override
  Stream<AudioChannelEvent> get events => _controller.stream;

  @override
  Duration get position =>
      _closedPosition ?? _pendingSeek ?? _duration(element.currentTime);

  /// The element's: not paused, not ended. A play waiting for data counts.
  @override
  bool get isPlaying => !_closed && !element.paused && !element.ended;

  /// Calls the element's play at once (a play in a tap stays one), even
  /// before the sound is ready: the browser starts it once it is.
  ///
  /// A play cancelled by [pause] or [close] completes, with no error event.
  /// A play the browser refuses (autoplay) emits an error event then
  /// throws an [AudioException].
  @override
  Future<void> play() async {
    if (_closed) {
      throw AudioException('The channel is closed');
    }
    final playing = element.play();
    try {
      await playing.toDart;
    } on Object catch (error) {
      final name = _errorName(error);
      if (_closed || name == 'AbortError') {
        // Cancelled by a pause or the close.
        return;
      }
      if (element.error != null) {
        // A source not found: its error event tells it.
        throw _mediaException();
      }
      final exception = AudioException('The browser refused to play: $name');
      _emit(AudioChannelEventKind.error, error: exception);
      throw exception;
    }
  }

  @override
  Future<void> pause() async {
    if (!_closed) {
      element.pause();
    }
  }

  /// Moves to [position]; before the metadata are loaded the seek is kept
  /// and applied once they are.
  @override
  Future<void> seek(Duration position) async {
    if (_closed) {
      return;
    }
    final target = position < Duration.zero ? Duration.zero : position;
    final seconds = _seconds(target);
    if (element.readyState >= web.HTMLMediaElement.HAVE_METADATA) {
      // A seek kept before is replaced, not applied later.
      _pendingSeek = null;
      element.currentTime = seconds;
      return;
    }
    _pendingSeek = target;
    try {
      // Most browsers keep it as the start position.
      element.currentTime = seconds;
    } on Object {
      // Refused by some before the metadata: applied once they are loaded.
    }
  }

  /// Pauses, removes the source and loads nothing: the download stops.
  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closedPosition = position;
    _closed = true;
    element.pause();
    element.removeAttribute('src');
    element.load();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    await _controller.close();
  }
}

/// The name of a play's rejection: a `DOMException`'s, else its text.
String _errorName(Object error) => switch (error) {
  web.DOMException(:final name) => name,
  _ => '$error',
};

double _seconds(Duration duration) => duration.inMicroseconds / 1e6;

Duration _duration(double seconds) =>
    Duration(microseconds: (seconds * 1e6).round());
