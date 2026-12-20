// The browser backend on a silent WAV made here, as a blob url: loaded, its
// duration, a seek, a play allowed or refused, a source not found, the
// close (`dart test -p chrome`).
//
// Each test of a play asserts the path the browser takes. `-p chrome` plays
// without a gesture (its autoplay flag, dart_test.yaml); `-p
// chrome_no_autoplay` refuses a play without one, as headless Chrome does.
@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_audio/src/browser_backend.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

/// A silent WAV of [duration], 16 bit mono at 8 kHz: its 44 byte header,
/// then zeros.
Uint8List _silentWav(Duration duration) {
  const sampleRate = 8000;
  final dataSize = duration.inMilliseconds * sampleRate ~/ 1000 * 2;
  final bytes = Uint8List(44 + dataSize);
  final data = ByteData.sublistView(bytes);
  void text(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes[offset + i] = value.codeUnitAt(i);
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + dataSize, Endian.little);
  text(8, 'WAVE');
  text(12, 'fmt ');
  data.setUint32(16, 16, Endian.little); // the size of the fmt chunk
  data.setUint16(20, 1, Endian.little); // PCM
  data.setUint16(22, 1, Endian.little); // mono
  data.setUint32(24, sampleRate, Endian.little);
  data.setUint32(28, sampleRate * 2, Endian.little); // bytes per second
  data.setUint16(32, 2, Endian.little); // bytes per frame
  data.setUint16(34, 16, Endian.little); // bits per sample
  text(36, 'data');
  data.setUint32(40, dataSize, Endian.little);
  return bytes;
}

/// A blob url of a silent WAV of [duration]; revoke it after use.
String _silentWavUrl(Duration duration) => web.URL.createObjectURL(
  web.Blob(
    <web.BlobPart>[_silentWav(duration).toJS].toJS,
    web.BlobPropertyBag(type: 'audio/wav'),
  ),
);

/// A silent WAV of [duration], its url revoked after the test.
AudioSource _silence(Duration duration) {
  final url = _silentWavUrl(duration);
  addTearDown(() => web.URL.revokeObjectURL(url));
  return AudioSource.url(Uri.parse(url));
}

const _twoSeconds = Duration(seconds: 2);
const _short = Duration(milliseconds: 300);

/// The events of a channel, listened to as soon as it opens.
class _Events {
  _Events(AudioChannel channel) {
    channel.events.listen(_add, onDone: () => done = true);
  }

  final list = <AudioChannelEvent>[];
  final _waiting = <(AudioChannelEventKind, Completer<AudioChannelEvent>)>[];

  /// True once the stream is closed.
  var done = false;

  List<AudioChannelEventKind> get kinds => [
    for (final event in list) event.kind,
  ];

  /// The error events received.
  List<AudioChannelEvent> get errors => [
    for (final event in list)
      if (event.kind == AudioChannelEventKind.error) event,
  ];

  void _add(AudioChannelEvent event) {
    list.add(event);
    for (final waiting in List.of(_waiting)) {
      if (waiting.$1 == event.kind) {
        _waiting.remove(waiting);
        waiting.$2.complete(event);
      }
    }
  }

  /// The first event of [kind], received or to come.
  Future<AudioChannelEvent> first(AudioChannelEventKind kind) {
    for (final event in list) {
      if (event.kind == kind) {
        return Future.value(event);
      }
    }
    final completer = Completer<AudioChannelEvent>();
    _waiting.add((kind, completer));
    return completer.future.timeout(const Duration(seconds: 10));
  }
}

/// Lets the browser deliver the events queued.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 200));

/// Whether this browser plays without a gesture, found before the tests.
late final bool _playAllowed;

Future<bool> _findPlayAllowed() async {
  final url = _silentWavUrl(_short);
  final element = web.HTMLAudioElement()..src = url;
  try {
    await element.play().toDart;
    return true;
  } on Object {
    return false;
  } finally {
    element
      ..pause()
      ..removeAttribute('src')
      ..load();
    web.URL.revokeObjectURL(url);
  }
}

/// The error of a play the browser refused.
final _refusal = isA<AudioException>().having(
  (error) => error.message,
  'message',
  startsWith('The browser refused to play: NotAllowedError'),
);

/// Waits until [condition] holds.
Future<void> _until(bool Function() condition) async {
  final stopwatch = Stopwatch()..start();
  while (!condition()) {
    if (stopwatch.elapsed > const Duration(seconds: 10)) {
      fail('Not reached in 10 s');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

/// A browser backend keeping the channels it opens.
class _KeepingBackend implements AudioBackend {
  final _browser = BrowserAudioBackend();

  /// Every channel opened.
  final channels = <BrowserAudioChannel>[];

  @override
  BrowserAudioChannel open(AudioSource source) {
    final channel = _browser.open(source);
    channels.add(channel);
    return channel;
  }
}

void main() {
  late BrowserAudioBackend backend;

  setUpAll(() async {
    _playAllowed = await _findPlayAllowed();
  });

  // Each platform runs its own path: a flag lost fails here, not silently.
  test(
    'chrome plays without a gesture (dart_test.yaml)',
    () => expect(_playAllowed, isTrue),
    testOn: 'chrome && !chrome_no_autoplay',
  );

  test(
    'chrome_no_autoplay refuses a play without a gesture',
    () => expect(_playAllowed, isFalse),
    testOn: 'chrome_no_autoplay',
  );

  setUp(() {
    backend = BrowserAudioBackend();
  });

  /// A channel on [source], its events listened to, closed after the test.
  (BrowserAudioChannel, _Events) open(AudioSource source) {
    final channel = backend.open(source);
    final events = _Events(channel);
    addTearDown(channel.close);
    return (channel, events);
  }

  test('ready with its duration', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    expect(channel.element.preload, 'metadata');
    expect(channel.element.isConnected, isFalse);
    final ready = await events.first(AudioChannelEventKind.ready);
    expect(ready.duration!.inMilliseconds, closeTo(2000, 50));
    expect(events.kinds, [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.ready,
    ]);
  });

  test('seek moves the position', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    await events.first(AudioChannelEventKind.ready);
    expect(channel.position, Duration.zero);
    await channel.seek(const Duration(seconds: 1));
    expect(channel.position.inMilliseconds, closeTo(1000, 1));
  });

  test('a seek before the sound is loaded is kept', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    await channel.seek(const Duration(seconds: 1));
    expect(channel.position, const Duration(seconds: 1));
    await events.first(AudioChannelEventKind.ready);
    await _settle();
    expect(channel.position.inMilliseconds, closeTo(1000, 1));
    expect(channel.element.currentTime, closeTo(1, 0.001));
  });

  test('play: playing, or refused with an AudioException', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    AudioException? refused;
    try {
      // Called before the sound is ready: it starts once it is.
      await channel.play();
    } on AudioException catch (error) {
      refused = error;
    }
    if (refused == null) {
      // Allowed: it plays.
      await events.first(AudioChannelEventKind.playing);
      expect(channel.element.paused, isFalse);
      expect(events.kinds, isNot(contains(AudioChannelEventKind.error)));
    } else {
      // Refused: an error event, the same error thrown.
      expect(refused, _refusal);
      await _settle();
      expect(events.errors, hasLength(1));
      expect(events.errors.single.error, same(refused));
      expect(events.kinds, isNot(contains(AudioChannelEventKind.playing)));
    }
    expect(refused == null, _playAllowed);
  });

  test('a play then a pause: playing then paused; refused: an error', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    if (_playAllowed) {
      await channel.play();
      await events.first(AudioChannelEventKind.playing);
      await channel.pause();
      await events.first(AudioChannelEventKind.paused);
      expect(events.kinds, [
        AudioChannelEventKind.loading,
        AudioChannelEventKind.ready,
        AudioChannelEventKind.playing,
        AudioChannelEventKind.paused,
      ]);
    } else {
      await expectLater(channel.play(), throwsA(_refusal));
      await channel.pause();
      await events.first(AudioChannelEventKind.ready);
      await _settle();
      // Never played: no paused either.
      expect(events.kinds, [
        AudioChannelEventKind.error,
        AudioChannelEventKind.loading,
        AudioChannelEventKind.ready,
      ]);
    }
    expect(channel.element.paused, isTrue);
  });

  test(
    'a pause while a play is pending: no error; refused: the refusal',
    () async {
      final (channel, events) = open(_silence(_twoSeconds));
      final playing = channel.play();
      await channel.pause();
      if (_playAllowed) {
        // The browser rejects the play it cancels: not an error.
        await playing;
      } else {
        // Refused at once, before the pause.
        await expectLater(playing, throwsA(_refusal));
      }
      await events.first(AudioChannelEventKind.ready);
      await _settle();
      expect(events.errors, hasLength(_playAllowed ? 0 : 1));
      expect(events.kinds, isNot(contains(AudioChannelEventKind.playing)));
      expect(channel.element.paused, isTrue);
    },
  );

  test('a pause then a play in the same task: no stale paused', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    if (!_playAllowed) {
      // Refused: nothing plays, so no pause event can be stale.
      await expectLater(channel.play(), throwsA(_refusal));
      await channel.pause();
      unawaited(channel.play().then<void>((_) {}, onError: (Object _) {}));
      await events.first(AudioChannelEventKind.ready);
      await _settle();
      expect(events.kinds, isNot(contains(AudioChannelEventKind.paused)));
      return;
    }
    await channel.play();
    await events.first(AudioChannelEventKind.playing);
    final before = events.list.length;
    // Same task: the pause event is queued after the play.
    final pausing = channel.pause();
    final playing = channel.play();
    await pausing;
    await playing;
    await _settle();
    expect(channel.element.paused, isFalse);
    expect(
      events.kinds.skip(before),
      isNot(contains(AudioChannelEventKind.paused)),
    );
    // A real pause after it is still told.
    await channel.pause();
    await events.first(AudioChannelEventKind.paused);
    expect(channel.element.paused, isTrue);
  });

  test('a new source on the element: its ready, no ready of an unknown '
      'duration', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    final first = await events.first(AudioChannelEventKind.ready);
    expect(first.duration!.inMilliseconds, closeTo(2000, 50));
    // The element empties (its duration is NaN: durationchange) then loads
    // the new sound: the ready of its metadata only.
    final second = _silentWavUrl(_short);
    addTearDown(() => web.URL.revokeObjectURL(second));
    channel.element.src = second;
    await _until(
      () =>
          events.kinds
              .where((kind) => kind == AudioChannelEventKind.ready)
              .length ==
          2,
    );
    await _settle();
    final readies = [
      for (final event in events.list)
        if (event.kind == AudioChannelEventKind.ready) event,
    ];
    expect(readies, hasLength(2));
    expect(readies.last.duration!.inMilliseconds, closeTo(300, 10));
  });

  test('a durationchange of the same duration tells nothing', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    await events.first(AudioChannelEventKind.ready);
    channel.element.dispatchEvent(web.Event('durationchange'));
    await _settle();
    expect(events.kinds, [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.ready,
    ]);
  });

  test('a waiting once the metadata are loaded: loading', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    await events.first(AudioChannelEventKind.ready);
    channel.element.dispatchEvent(web.Event('waiting'));
    await _settle();
    expect(events.kinds, [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.ready,
      AudioChannelEventKind.loading,
    ]);
  });

  test('isPlaying: the element now; a playing dispatched on the paused '
      'element is told, isPlaying stays false', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    await events.first(AudioChannelEventKind.ready);
    expect(channel.isPlaying, isFalse);
    if (_playAllowed) {
      await channel.play();
      expect(channel.isPlaying, isTrue);
      await events.first(AudioChannelEventKind.playing);
      await channel.pause();
      expect(channel.isPlaying, isFalse);
      await events.first(AudioChannelEventKind.paused);
    } else {
      await expectLater(channel.play(), throwsA(_refusal));
      expect(channel.isPlaying, isFalse);
    }
    // The events of the play and the pause told first.
    await _settle();
    final before = events.list.length;
    channel.element.dispatchEvent(web.Event('playing'));
    await _settle();
    expect(events.kinds.skip(before), [AudioChannelEventKind.playing]);
    expect(channel.isPlaying, isFalse);
    await channel.close();
    expect(channel.isPlaying, isFalse);
  });

  test('a close while a play is pending: nothing thrown', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    final playing = channel.play();
    await channel.close();
    // Allowed or refused: a play rejected after the close is no error.
    await playing;
    expect(events.errors, isEmpty);
  });

  test('the end: ended, no paused before; refused: an error', () async {
    final (channel, events) = open(_silence(_short));
    if (_playAllowed) {
      await channel.play();
      await events.first(AudioChannelEventKind.ended);
      await _settle();
      expect(events.kinds, [
        AudioChannelEventKind.loading,
        AudioChannelEventKind.ready,
        AudioChannelEventKind.playing,
        AudioChannelEventKind.ended,
      ]);
      expect(channel.position.inMilliseconds, closeTo(300, 10));
    } else {
      await expectLater(channel.play(), throwsA(_refusal));
      await events.first(AudioChannelEventKind.ready);
      await _settle();
      expect(events.errors, hasLength(1));
      expect(events.kinds, isNot(contains(AudioChannelEventKind.ended)));
      expect(channel.position, Duration.zero);
    }
  });

  test('a source not found: an error event', () async {
    final (channel, events) = open(
      AudioSource.url(Uri.parse('does_not_exist.mp3')),
    );
    final error = await events.first(AudioChannelEventKind.error);
    expect(error.error, isA<AudioException>());
    expect(
      (error.error! as AudioException).message,
      contains('media error ${web.MediaError.MEDIA_ERR_SRC_NOT_SUPPORTED}'),
    );
    expect(channel.element.error, isNotNull);
  });

  test('a play of a source not found: one error event, thrown', () async {
    final (channel, events) = open(
      AudioSource.url(Uri.parse('does_not_exist.mp3')),
    );
    Object? thrown;
    try {
      await channel.play();
    } on AudioException catch (error) {
      thrown = error;
    }
    await _until(() => channel.element.error != null);
    await _settle();
    if (_playAllowed) {
      expect(events.errors, hasLength(1));
      expect(thrown, same(events.errors.single.error));
    } else {
      // Refused at once, then the source's own error.
      expect(thrown, _refusal);
      expect(events.errors, hasLength(2));
      expect(events.errors.first.error, same(thrown));
      expect(
        (events.errors.last.error! as AudioException).message,
        contains('media error'),
      );
    }
  });

  test('an asset url: the prefix and the key', () {
    backend = BrowserAudioBackend(assetPrefix: 'assets/');
    final (channel, _) = open(const AudioSource.asset('a.mp3', package: 'p'));
    expect(channel.element.src, endsWith('/assets/packages/p/a.mp3'));
    final (own, _) = open(const AudioSource.asset('b.mp3'));
    expect(own.element.src, endsWith('/assets/b.mp3'));
  });

  test('close stops the download', () async {
    final (channel, events) = open(_silence(_twoSeconds));
    expect(channel.element.hasAttribute('src'), isTrue);
    await events.first(AudioChannelEventKind.loading);
    await channel.close();
    expect(channel.element.hasAttribute('src'), isFalse);
    expect(channel.element.paused, isTrue);
    // Nothing loads any more: the element empty once the load of no
    // source is past (no source at once, empty at the next stable state).
    await _until(
      () => channel.element.networkState == web.HTMLMediaElement.NETWORK_EMPTY,
    );
    expect(events.done, isTrue);
    final count = events.list.length;
    // Idempotent, and nothing told after.
    await channel.close();
    await channel.pause();
    await channel.seek(const Duration(seconds: 1));
    await _settle();
    expect(events.list, hasLength(count));
    await expectLater(channel.play(), throwsA(isA<AudioException>()));
  });

  test('the default backend in a browser', () {
    expect(audioBackend, isA<BrowserAudioBackend>());
    final created = createBrowserAudioBackend(assetPrefix: 'assets/');
    expect(created, isA<BrowserAudioBackend>());
    expect((created! as BrowserAudioBackend).assetPrefix, 'assets/');
  });

  group('a player', () {
    late _KeepingBackend backend;
    late AudioSession session;

    setUp(() {
      backend = _KeepingBackend();
      session = AudioSession(backend: backend);
      addTearDown(session.dispose);
    });

    /// Waits until [player] is in [state].
    Future<void> reach(AudioTrackPlayer player, AudioPlaybackState state) {
      final completer = Completer<void>();
      void listener() {
        if (player.state == state && !completer.isCompleted) {
          completer.complete();
        }
      }

      player.addListener(listener);
      listener();
      return completer.future
          .timeout(const Duration(seconds: 10))
          .whenComplete(() => player.removeListener(listener));
    }

    AudioTrackPlayer silence(Duration duration) => session.player(
      AudioTrack(id: 'a', source: _silence(duration), title: 'A'),
    );

    test('a play: playing; refused: in error, the next play retries', () async {
      final player = silence(_twoSeconds);
      await player.play();
      if (_playAllowed) {
        await reach(player, AudioPlaybackState.playing);
        expect(player.error, isNull);
        expect(backend.channels, hasLength(1));
        return;
      }
      await reach(player, AudioPlaybackState.error);
      expect(player.error, _refusal);
      // The channel closed: the retry opens another one.
      expect(backend.channels.single.element.hasAttribute('src'), isFalse);
      await player.play();
      await reach(player, AudioPlaybackState.error);
      expect(backend.channels, hasLength(2));
    });

    test(
      'played, paused, played to its end: ended; refused: in error',
      () async {
        final player = silence(_short);
        await player.play();
        if (!_playAllowed) {
          await reach(player, AudioPlaybackState.error);
          expect(player.error, _refusal);
          expect(player.position, Duration.zero);
          return;
        }
        await reach(player, AudioPlaybackState.playing);
        await player.pause();
        expect(player.state, AudioPlaybackState.paused);
        await player.play();
        await reach(player, AudioPlaybackState.ended);
        await _settle();
        expect(player.state, AudioPlaybackState.ended);
        expect(player.duration!.inMilliseconds, closeTo(300, 10));
        expect(player.fraction, closeTo(1, 0.05));
        expect(backend.channels, hasLength(1));
      },
    );

    test('a playing dispatched on a paused element: ignored, the other track '
        'keeps playing; refused: in error', () async {
      final a = silence(_twoSeconds);
      final b = session.player(
        AudioTrack(id: 'b', source: _silence(_twoSeconds), title: 'B'),
      );
      await a.play();
      if (!_playAllowed) {
        await reach(a, AudioPlaybackState.error);
        // Its channel closed: its element is not heard any more.
        backend.channels.single.element.dispatchEvent(web.Event('playing'));
        await _settle();
        expect(a.state, AudioPlaybackState.error);
        return;
      }
      await reach(a, AudioPlaybackState.playing);
      // The play of b pauses a.
      await b.play();
      await reach(b, AudioPlaybackState.playing);
      expect(a.state, AudioPlaybackState.paused);

      // A playing of a queued before that pause, handled after it.
      backend.channels.first.element.dispatchEvent(web.Event('playing'));
      await _settle();
      expect(a.state, AudioPlaybackState.paused);
      expect(b.state, AudioPlaybackState.playing);
      expect(session.current.value, same(b));
      expect(backend.channels.last.element.paused, isFalse);
    });

    test('a play then a pause before ready: paused, nothing plays', () async {
      final player = silence(_twoSeconds);
      unawaited(player.play());
      await player.pause();
      await _settle();
      await _settle();
      if (_playAllowed) {
        expect(player.state, AudioPlaybackState.paused);
        expect(player.error, isNull);
      } else {
        // Refused before the pause: its error event puts the player in error.
        expect(player.state, AudioPlaybackState.error);
        expect(player.error, _refusal);
      }
      expect(backend.channels.single.element.paused, isTrue);
    });
  });
}
