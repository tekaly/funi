import 'default_backend.dart'
    if (dart.library.js_interop) 'default_backend_web.dart'
    as impl;
import 'source.dart';

/// What a channel tells about its sound.
enum AudioChannelEventKind {
  /// The sound is loading.
  loading,

  /// The sound is ready: the event carries its duration, null when
  /// unknown (a live stream).
  ready,

  /// The sound plays.
  playing,

  /// The sound is paused.
  paused,

  /// The sound reached its end: told alone, no [paused] before it.
  ended,

  /// The sound cannot play: the event carries the error.
  error,
}

/// One thing a channel tells.
class AudioChannelEvent {
  /// An event of [kind].
  const AudioChannelEvent(this.kind, {this.duration, this.error});

  /// What happened.
  final AudioChannelEventKind kind;

  /// The duration of the sound, with [AudioChannelEventKind.ready]; null
  /// when unknown (a live stream).
  final Duration? duration;

  /// The error, with [AudioChannelEventKind.error].
  final Object? error;

  @override
  String toString() =>
      'AudioChannelEvent($kind${duration == null ? '' : ', $duration'}'
      '${error == null ? '' : ', $error'})';
}

/// Opens channels: the native player of a platform.
abstract interface class AudioBackend {
  /// Opens a channel on [source]; it starts loading at once.
  ///
  /// Listen to its events before any await: none is replayed.
  AudioChannel open(AudioSource source);
}

/// One native player.
abstract interface class AudioChannel {
  /// What happens to the sound: a broadcast stream, without replay (listen
  /// at once after [AudioBackend.open]), done once closed.
  ///
  /// [AudioChannelEventKind.loading] (again when the data stalls), then
  /// [AudioChannelEventKind.ready] with the duration (again when the
  /// duration changes), then [AudioChannelEventKind.playing],
  /// [AudioChannelEventKind.paused] and [AudioChannelEventKind.ended] as
  /// they happen. An
  /// [AudioChannelEventKind.error] can come at any time: a refused play
  /// tells it before the loading starts.
  Stream<AudioChannelEvent> get events;

  /// Where the sound is.
  Duration get position;

  /// Whether the sound is playing now, as opposed to the last event told:
  /// a playing event handled after a pause is a stale one.
  ///
  /// False at once when [pause] or [close] is called, before any event
  /// they cause, and false once closed. Whether a play waiting for the
  /// sound counts is the backend's choice: the player reads it only after
  /// a pause or the end.
  bool get isPlaying;

  /// Starts the sound. A play before the sound is ready starts once it is.
  ///
  /// Called in the tap, at once after [AudioBackend.open]: the native play
  /// is called before any await (Safari refuses it otherwise). Throws an
  /// [AudioException] when refused, after an error event. A play cancelled
  /// by [pause] or [close] completes, with no error event.
  ///
  /// A refusal is told even when a [pause] follows the play at once: the
  /// error event and the exception all the same.
  Future<void> play();

  /// Pauses the sound, and cancels a play waiting for the sound: that play
  /// completes, no error event, nothing thrown.
  ///
  /// A play already refused stays refused: a pause right after it does not
  /// cancel its error event nor its exception.
  Future<void> pause();

  /// Moves to [position]. A seek before the sound is loaded is kept and
  /// applied once it is.
  Future<void> seek(Duration position);

  /// Stops the sound and frees the player (the download stops). Closing
  /// twice does nothing; no event after it.
  Future<void> close();
}

/// The backend of a session created without one: set by the app's main.
/// Default: the browser's on the web, the memory one on the VM.
AudioBackend audioBackend = impl.defaultAudioBackend();

/// The browser backend, null where there is none (the VM).
///
/// [assetPrefix] is put before the key of an asset to build its url.
AudioBackend? createBrowserAudioBackend({String assetPrefix = ''}) =>
    impl.createBrowserAudioBackend(assetPrefix: assetPrefix);
