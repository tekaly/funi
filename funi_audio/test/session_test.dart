// The session and its players on the memory backend: one player per id,
// the rule pausing the others, the channels, the position; AudioScope
// through the jaspr renderer on the VM.
@TestOn('vm')
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

const _ms100 = Duration(milliseconds: 100);
const _ms250 = Duration(milliseconds: 250);

AudioSource _source(String id) =>
    AudioSource.url(Uri.parse('https://example.com/$id.mp3'));

AudioTrack _track(
  String id, {
  String? title,
  Duration? duration,
  AudioWaveform? waveform,
}) => AudioTrack(
  id: id,
  source: _source(id),
  title: title ?? 'Track $id',
  duration: duration,
  waveform: waveform,
);

/// The states [player] goes through, each change once.
List<AudioPlaybackState> _states(AudioTrackPlayer player) {
  final states = <AudioPlaybackState>[];
  player.addListener(() {
    if (states.isEmpty || states.last != player.state) {
      states.add(player.state);
    }
  });
  return states;
}

/// A waveform of [seconds] seconds of silence (1000 frames a second).
AudioWaveform _waveform(int seconds) => AudioWaveform(
  sampleRate: 1000,
  channels: 1,
  frames: seconds * 1000,
  blockFrames: 1000,
  mins: [Float32List(seconds)],
  maxs: [Float32List(seconds)],
  rmss: [Float32List(seconds)],
);

/// A backend whose channels tell only what the test makes them tell, even
/// once closed (a late event).
class _ScriptedBackend implements AudioBackend {
  /// Every channel opened.
  final channels = <_ScriptedChannel>[];

  @override
  _ScriptedChannel open(AudioSource source) {
    final channel = _ScriptedChannel();
    channels.add(channel);
    return channel;
  }
}

/// A channel of a [_ScriptedBackend]: its play, pause and seek tell nothing.
class _ScriptedChannel implements AudioChannel {
  final _controller = StreamController<AudioChannelEvent>.broadcast();

  /// True once closed; [tell] still works.
  var closed = false;

  /// Tells an event of [kind].
  void tell(AudioChannelEventKind kind) =>
      _controller.add(AudioChannelEvent(kind));

  @override
  Stream<AudioChannelEvent> get events => _controller.stream;

  @override
  var position = Duration.zero;

  @override
  var isPlaying = false;

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> seek(Duration position) async => this.position = position;

  @override
  Future<void> close() async => closed = true;
}

void main() {
  group('AudioSession', () {
    test('the backend: audioBackend by default', () {
      final session = AudioSession();
      addTearDown(session.dispose);
      expect(session.backend, same(audioBackend));
      expect(session.policy, AudioPolicy.exclusive);
    });

    test('one player per id', () {
      final session = AudioSession(backend: MemoryAudioBackend());
      addTearDown(session.dispose);
      final a = session.player(_track('a'));
      expect(identical(session.player(_track('a')), a), isTrue);
      expect(session.playerOf('a'), same(a));
      expect(session.playerOf('b'), isNull);
      final b = session.player(_track('b'));
      expect(identical(b, a), isFalse);
      expect(session.playerOf('b'), same(b));
    });

    test('a known id: missing fields filled, set ones kept', () {
      fakeAsync((async) {
        final session = AudioSession(backend: MemoryAudioBackend());
        final player = session.player(_track('a'));
        var notified = 0;
        player.addListener(() => notified++);

        final waveform = AudioWaveform.empty();
        expect(session.player(_track('a', waveform: waveform)), same(player));
        expect(player.track.waveform, same(waveform));
        expect(notified, 0);
        async.flushMicrotasks();
        expect(notified, 1);

        // Another title and waveform: the set ones are kept.
        session.player(
          _track('a', title: 'Other', waveform: AudioWaveform.empty()),
        );
        async.flushMicrotasks();
        expect(player.track.title, 'Track a');
        expect(player.track.waveform, same(waveform));
        expect(notified, 1);

        // Two fills in one build: one notification.
        session
          ..player(_track('a', duration: const Duration(seconds: 3)))
          ..player(_track('a', duration: const Duration(seconds: 4)));
        async.flushMicrotasks();
        expect(notified, 2);
        expect(player.duration, const Duration(seconds: 3));
        session.dispose();
      });
    });

    test('two instances of one id: no notification loop', () {
      fakeAsync((async) {
        final session = AudioSession(backend: MemoryAudioBackend());
        final player = session.player(
          _track('a', waveform: AudioWaveform.empty()),
        );
        var notified = 0;
        player.addListener(() => notified++);
        for (var i = 0; i < 10; i++) {
          session
            ..player(_track('a', title: 'One', waveform: AudioWaveform.empty()))
            ..player(
              _track('a', title: 'Two', waveform: AudioWaveform.empty()),
            );
          async.flushMicrotasks();
        }
        expect(notified, 0);

        // Without a waveform at first: the first fill is the only change.
        final second = session.player(_track('b'));
        var notifiedSecond = 0;
        second.addListener(() => notifiedSecond++);
        for (var i = 0; i < 10; i++) {
          session
            ..player(_track('b', title: 'One', waveform: AudioWaveform.empty()))
            ..player(
              _track('b', title: 'Two', waveform: AudioWaveform.empty()),
            );
          async.flushMicrotasks();
        }
        expect(notifiedSecond, 1);
        expect(second.track.title, 'Track b');
        session.dispose();
      });
    });

    test('updateTrack replaces and notifies; unknown id: nothing', () {
      fakeAsync((async) {
        final session = AudioSession(backend: MemoryAudioBackend());
        final player = session.player(_track('a'));
        var notified = 0;
        player.addListener(() => notified++);

        final replacement = _track('a', title: 'New title');
        session.updateTrack(replacement);
        expect(player.track, same(replacement));
        expect(notified, 0);
        async.flushMicrotasks();
        expect(notified, 1);

        // The same values again: nothing to notify.
        session.updateTrack(_track('a', title: 'New title'));
        async.flushMicrotasks();
        expect(notified, 1);

        session.updateTrack(_track('zzz'));
        expect(session.playerOf('zzz'), isNull);
        session.dispose();
      });
    });

    test('updateTrack with a new source: the open channel closed, the next '
        'play on the new source', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        unawaited(player.play());
        async.elapse(Duration.zero);
        backend.advance(const Duration(seconds: 2));
        async.elapse(_ms250);
        expect(player.state, AudioPlaybackState.playing);
        expect(player.position, isNot(Duration.zero));
        final old = backend.channels.single;

        session.updateTrack(
          AudioTrack(id: 'a', source: _source('b'), title: 'Other sound'),
        );
        async.flushMicrotasks();
        expect(old.closed, isTrue);
        expect(player.state, AudioPlaybackState.idle);
        expect(player.position, Duration.zero);
        expect(player.error, isNull);
        expect(session.current.value, same(player));
        expect(backend.openChannels, isEmpty);

        unawaited(player.play());
        async.elapse(Duration.zero);
        expect(backend.channels, hasLength(2));
        expect(backend.openChannels.single.source, _source('b'));
        expect(player.state, AudioPlaybackState.playing);
        session.dispose();
      });
    });

    test('updateTrack without a source change keeps the channel', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        unawaited(player.play());
        async.elapse(Duration.zero);
        final channel = backend.channels.single;

        session.updateTrack(_track('a', title: 'New title'));
        async.flushMicrotasks();
        expect(channel.closed, isFalse);
        expect(player.state, AudioPlaybackState.playing);
        expect(player.track.title, 'New title');
        session.dispose();
      });
    });

    test('play calls the channel in the tap', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        // No elapse, no microtask: the channel was opened and played.
        expect(backend.channels.single.playCalls, 1);
        expect(a.state, AudioPlaybackState.loading);
        expect(a.isActive, isTrue);

        async.elapse(Duration.zero);
        final channelA = backend.channels.single;
        expect(channelA.playing, isTrue);
        expect(a.state, AudioPlaybackState.playing);

        // b in the tap too, a paused without waiting.
        unawaited(b.play());
        expect(backend.channels.last.playCalls, 1);
        expect(channelA.playing, isFalse);
        expect(a.state, AudioPlaybackState.paused);
        session.dispose();
      });
    });

    test('no channel before the first play', () {
      final backend = MemoryAudioBackend();
      final session = AudioSession(backend: backend);
      addTearDown(session.dispose);
      for (var i = 0; i < 50; i++) {
        final player = session.player(
          _track('$i', duration: const Duration(seconds: 10)),
        );
        expect(player.state, AudioPlaybackState.idle);
        expect(player.duration, const Duration(seconds: 10));
        expect(player.fraction, 0);
      }
      expect(backend.channels, isEmpty);
    });

    test('play: loading, then playing; the position every 250 ms', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(readyDelay: _ms100);
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        final states = _states(player);
        expect(async.periodicTimerCount, 0);

        unawaited(player.play());
        expect(player.state, AudioPlaybackState.loading);
        async.elapse(const Duration(milliseconds: 50));
        expect(player.state, AudioPlaybackState.loading);
        expect(player.duration, isNull);
        async.elapse(_ms100);
        expect(states, [
          AudioPlaybackState.loading,
          AudioPlaybackState.playing,
        ]);
        expect(player.duration, const Duration(seconds: 30));
        expect(async.periodicTimerCount, 1);

        // The position unchanged: no notification.
        var notified = 0;
        player.addListener(() => notified++);
        async.elapse(const Duration(milliseconds: 500));
        expect(notified, 0);

        backend.advance(const Duration(seconds: 1));
        async.elapse(_ms250);
        expect(player.position, const Duration(seconds: 1));
        expect(notified, 1);
        expect(player.fraction, closeTo(1 / 30, 1e-9));

        // Paused: the timer stops.
        unawaited(player.toggle());
        expect(player.state, AudioPlaybackState.paused);
        async.elapse(_ms250);
        expect(async.periodicTimerCount, 0);
        unawaited(player.toggle());
        async.elapse(Duration.zero);
        expect(player.state, AudioPlaybackState.playing);
        expect(async.periodicTimerCount, 1);
        session.dispose();
        expect(async.periodicTimerCount, 0);
      });
    });

    test('exclusive: starting b pauses a', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        async.elapse(Duration.zero);
        unawaited(b.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.paused);
        expect(b.state, AudioPlaybackState.playing);
        expect(backend.channels.map((channel) => channel.playing), [
          false,
          true,
        ]);
        expect(async.periodicTimerCount, 1);
        session.dispose();
      });
    });

    test('a mix track is not paused, and pauses nobody', () {
      fakeAsync((async) {
        final session = AudioSession(backend: MemoryAudioBackend());
        final a = session.player(_track('a'))..policy = AudioPolicy.mix;
        final b = session.player(_track('b'));
        expect(a.effectivePolicy, AudioPolicy.mix);
        expect(b.effectivePolicy, AudioPolicy.exclusive);

        // b, exclusive, starts: a, mix, plays on.
        unawaited(a.play());
        async.elapse(Duration.zero);
        unawaited(b.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.playing);
        expect(b.state, AudioPlaybackState.playing);

        // a, mix, starts: b plays on.
        unawaited(a.pause());
        async.elapse(Duration.zero);
        unawaited(a.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.playing);
        expect(b.state, AudioPlaybackState.playing);
        session.dispose();
      });
    });

    test('the session mix policy: none paused', () {
      fakeAsync((async) {
        final session = AudioSession(
          backend: MemoryAudioBackend(),
          policy: AudioPolicy.mix,
        );
        final a = session.player(_track('a'))..policy = AudioPolicy.exclusive;
        final b = session.player(_track('b'));
        final c = session.player(_track('c'));
        unawaited(a.play());
        async.elapse(Duration.zero);
        unawaited(b.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.playing);
        expect(b.state, AudioPlaybackState.playing);

        // The session policy read at each start.
        session.policy = AudioPolicy.exclusive;
        unawaited(c.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.paused);
        expect(b.state, AudioPlaybackState.paused);
        expect(c.state, AudioPlaybackState.playing);
        session.dispose();
      });
    });

    test('current: the last started; null at first', () {
      fakeAsync((async) {
        final session = AudioSession(backend: MemoryAudioBackend());
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        expect(session.current.value, isNull);
        var notified = 0;
        session.current.addListener(() => notified++);
        unawaited(a.play());
        expect(session.current.value, same(a));
        unawaited(b.play());
        expect(session.current.value, same(b));
        unawaited(b.pause());
        expect(session.current.value, same(b));
        unawaited(a.play());
        expect(session.current.value, same(a));
        expect(notified, 3);
        session.dispose();
      });
    });

    test('play then pause before ready: paused, the channel not playing', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(readyDelay: _ms100);
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        unawaited(player.play());
        unawaited(player.pause());
        async.elapse(const Duration(milliseconds: 200));
        final channel = backend.channels.single;
        expect(player.state, AudioPlaybackState.paused);
        expect(channel.playing, isFalse);
        expect(channel.playCalls, 1);
        expect(async.periodicTimerCount, 0);
        session.dispose();
      });
    });

    test('a refused play: error, then a retry plays', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend()..refusePlay = true;
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        var completed = false;
        unawaited(player.play().then((_) => completed = true));
        async.elapse(Duration.zero);
        // The future completes, the error is in the state.
        expect(completed, isTrue);
        expect(player.state, AudioPlaybackState.error);
        expect(player.error, isA<AudioException>());
        expect(player.isActive, isFalse);
        expect(backend.openChannels, isEmpty);

        backend.refusePlay = false;
        unawaited(player.play());
        expect(player.error, isNull);
        async.elapse(Duration.zero);
        expect(player.state, AudioPlaybackState.playing);
        expect(backend.openChannels.single.playing, isTrue);
        session.dispose();
      });
    });

    test('ended, then play starts from 0', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(
          durations: {_source('a'): const Duration(seconds: 2)},
        );
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        unawaited(player.play());
        async.elapse(Duration.zero);
        backend.advance(const Duration(seconds: 2));
        async.elapse(Duration.zero);
        expect(player.state, AudioPlaybackState.ended);
        expect(player.position, const Duration(seconds: 2));
        expect(player.fraction, 1);
        expect(player.isActive, isFalse);
        expect(async.periodicTimerCount, 0);

        unawaited(player.play());
        expect(player.position, Duration.zero);
        async.elapse(Duration.zero);
        expect(player.state, AudioPlaybackState.playing);
        expect(backend.channels.single.position, Duration.zero);
        backend.advance(const Duration(seconds: 1));
        async.elapse(_ms250);
        expect(player.position, const Duration(seconds: 1));
        session.dispose();
      });
    });

    test('ended, then a playing of its channel: stale while the channel is '
        'done, a start from 0 once it plays', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(
          durations: {_source('a'): const Duration(seconds: 2)},
        );
        final session = AudioSession(backend: backend);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        async.elapse(Duration.zero);
        backend.advance(const Duration(seconds: 2));
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.ended);
        // Another track played and paused since: the current one.
        unawaited(b.play());
        async.elapse(Duration.zero);
        unawaited(b.pause());
        async.elapse(Duration.zero);
        expect(session.current.value, same(b));

        final channel = backend.channels.first;
        channel.tell(const AudioChannelEvent(AudioChannelEventKind.playing));
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.ended);
        expect(a.position, const Duration(seconds: 2));
        expect(session.current.value, same(b));

        // Started outside the app: from 0.
        unawaited(channel.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.playing);
        expect(a.position, Duration.zero);
        expect(session.current.value, same(a));
        expect(async.periodicTimerCount, 1);
        session.dispose();
      });
    });

    test('ended, then a seek back: paused there, played from there', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(
          durations: {_source('a'): const Duration(seconds: 2)},
        );
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        unawaited(player.play());
        async.elapse(Duration.zero);
        backend.advance(const Duration(seconds: 2));
        async.elapse(Duration.zero);
        expect(player.state, AudioPlaybackState.ended);

        unawaited(player.seek(const Duration(seconds: 1)));
        expect(player.state, AudioPlaybackState.paused);
        expect(player.position, const Duration(seconds: 1));
        unawaited(player.play());
        async.elapse(Duration.zero);
        expect(player.state, AudioPlaybackState.playing);
        expect(backend.channels.single.position, const Duration(seconds: 1));
        session.dispose();
      });
    });

    test('beyond 4 channels the least recently used inactive one closes, '
        'its position kept', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final players = [
          for (var i = 1; i <= 5; i++) session.player(_track('$i')),
        ];
        for (final player in players) {
          unawaited(player.play());
          async.elapse(Duration.zero);
          if (player == players.first) {
            unawaited(player.seek(const Duration(seconds: 3)));
          }
          unawaited(player.pause());
          async.elapse(Duration.zero);
        }
        expect(backend.channels, hasLength(5));
        expect(backend.channels.first.closed, isTrue);
        expect(backend.openChannels, hasLength(4));
        final first = players.first;
        expect(first.state, AudioPlaybackState.paused);
        expect(first.position, const Duration(seconds: 3));

        // Played again: a new channel, seeked to where it was; track 2's
        // closes.
        unawaited(first.play());
        final reopened = backend.channels.last;
        expect(backend.channels, hasLength(6));
        expect(reopened.source, _source('1'));
        expect(reopened.position, const Duration(seconds: 3));
        expect(backend.channels[1].closed, isTrue);
        expect(backend.openChannels, hasLength(4));
        async.elapse(Duration.zero);
        expect(first.state, AudioPlaybackState.playing);
        expect(first.position, const Duration(seconds: 3));
        session.dispose();
      });
    });

    test('beyond the limit, an active channel stays open', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(
          backend: backend,
          policy: AudioPolicy.mix,
          maxOpenChannels: 2,
        );
        for (final id in ['a', 'b', 'c']) {
          unawaited(session.player(_track(id)).play());
          async.elapse(Duration.zero);
        }
        expect(backend.openChannels, hasLength(3));
        session.dispose();
      });
    });

    test('seek clamped; seekFraction ignored without a duration', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(
          durations: {_source('b'): const Duration(seconds: 10)},
        );
        final session = AudioSession(backend: backend);
        final a = session.player(_track('a'));
        unawaited(a.seekFraction(0.5));
        async.flushMicrotasks();
        expect(a.duration, isNull);
        expect(a.position, Duration.zero);
        expect(a.fraction, 0);

        final b = session.player(
          _track('b', duration: const Duration(seconds: 10)),
        );
        unawaited(b.seek(const Duration(seconds: 20)));
        expect(b.position, const Duration(seconds: 10));
        expect(b.fraction, 1);
        unawaited(b.seek(const Duration(seconds: -1)));
        expect(b.position, Duration.zero);
        unawaited(b.seekFraction(0.5));
        expect(b.position, const Duration(seconds: 5));
        expect(b.fraction, 0.5);
        // A seek opens nothing.
        expect(backend.channels, isEmpty);

        // With a channel: clamped the same, the channel moved.
        unawaited(b.play());
        async.elapse(Duration.zero);
        expect(backend.channels.single.position, const Duration(seconds: 5));
        unawaited(b.seek(const Duration(seconds: 20)));
        expect(b.position, const Duration(seconds: 10));
        expect(backend.channels.single.position, const Duration(seconds: 10));
        session.dispose();
      });
    });

    test('seekFraction ignores a fraction not finite', () {
      fakeAsync((async) {
        final session = AudioSession(backend: MemoryAudioBackend());
        final player = session.player(
          _track('a', duration: const Duration(seconds: 10)),
        );
        unawaited(player.seek(const Duration(seconds: 4)));
        for (final fraction in [
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ]) {
          Object? thrown;
          unawaited(
            player.seekFraction(fraction).catchError((Object error) {
              thrown = error;
            }),
          );
          async.flushMicrotasks();
          expect(thrown, isNull, reason: '$fraction');
          expect(
            player.position,
            const Duration(seconds: 4),
            reason: '$fraction',
          );
        }
        session.dispose();
      });
    });

    test('a seek while a play waits for the sound: played from there', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(readyDelay: _ms100);
        final session = AudioSession(backend: backend);
        final player = session.player(
          _track('a', duration: const Duration(seconds: 10)),
        );
        unawaited(player.play());
        unawaited(player.seek(const Duration(seconds: 4)));
        expect(player.state, AudioPlaybackState.loading);
        expect(player.position, const Duration(seconds: 4));
        final channel = backend.channels.single;
        expect(channel.position, const Duration(seconds: 4));

        async.elapse(_ms100);
        expect(player.state, AudioPlaybackState.playing);
        expect(player.position, const Duration(seconds: 4));
        backend.advance(const Duration(seconds: 1));
        async.elapse(_ms250);
        expect(player.position, const Duration(seconds: 5));
        session.dispose();
      });
    });

    test('a listener throwing in play: its error reaches the caller, the '
        'sound plays', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final other = session.player(_track('b'));
        unawaited(other.play());
        async.elapse(Duration.zero);
        final player = session.player(_track('a'));
        final failure = StateError('A listener failed');
        var thrown = false;
        player.addListener(() {
          if (!thrown && player.state == AudioPlaybackState.loading) {
            thrown = true;
            throw failure;
          }
        });
        Object? caught;
        unawaited(
          player.play().catchError((Object error) {
            caught = error;
          }),
        );
        async.elapse(Duration.zero);
        expect(caught, same(failure));
        expect(player.error, isNull);
        expect(player.state, AudioPlaybackState.playing);
        expect(backend.openChannels.last.playing, isTrue);
        // The rule applied all the same.
        expect(session.current.value, same(player));
        expect(other.state, AudioPlaybackState.paused);
        session.dispose();
      });
    });

    test('a channel started from outside: playing, current, the others '
        'paused', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        async.elapse(Duration.zero);
        unawaited(a.pause());
        async.elapse(Duration.zero);
        unawaited(b.play());
        async.elapse(Duration.zero);
        expect(session.current.value, same(b));

        // A control outside the app (the browser's, a media key) starts a.
        unawaited(backend.channels.first.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.playing);
        expect(session.current.value, same(a));
        expect(b.state, AudioPlaybackState.paused);
        expect(backend.channels.last.playing, isFalse);
        // The ticker of a only.
        expect(async.periodicTimerCount, 1);
        backend.advance(const Duration(seconds: 1));
        async.elapse(_ms250);
        expect(a.position, const Duration(seconds: 1));
        session.dispose();
      });
    });

    test('a channel started from outside under mix: the others keep '
        'playing', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend, policy: AudioPolicy.mix);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        async.elapse(Duration.zero);
        unawaited(a.pause());
        async.elapse(Duration.zero);
        unawaited(b.play());
        async.elapse(Duration.zero);

        unawaited(backend.channels.first.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.playing);
        expect(session.current.value, same(a));
        expect(b.state, AudioPlaybackState.playing);
        expect(backend.channels.last.playing, isTrue);
        expect(async.periodicTimerCount, 2);
        session.dispose();
      });
    });

    test('a pause in the turn of the play, the channel ready: never '
        'playing', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        unawaited(player.play());
        async.elapse(Duration.zero);
        unawaited(player.pause());
        async.elapse(Duration.zero);
        final states = _states(player);

        // The ready channel starts at once: its playing event comes after
        // the pause.
        unawaited(player.play());
        unawaited(player.pause());
        async.elapse(Duration.zero);
        expect(states, [AudioPlaybackState.loading, AudioPlaybackState.paused]);
        expect(backend.channels.single.playing, isFalse);
        session.dispose();
      });
    });

    test('a stale playing after our pause: the other track keeps playing', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        async.elapse(Duration.zero);
        // The play of b pauses a.
        unawaited(b.play());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.paused);
        expect(b.state, AudioPlaybackState.playing);

        // A playing of a queued before that pause (a browser task), told
        // now: a's channel is paused.
        backend.channels.first.tell(
          const AudioChannelEvent(AudioChannelEventKind.playing),
        );
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.paused);
        expect(b.state, AudioPlaybackState.playing);
        expect(session.current.value, same(b));
        expect(backend.channels.last.playing, isTrue);
        expect(async.periodicTimerCount, 1);
        session.dispose();
      });
    });

    test('a late event of a channel the limit closed: ignored', () {
      fakeAsync((async) {
        final backend = _ScriptedBackend();
        final session = AudioSession(backend: backend, maxOpenChannels: 1);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        final first = backend.channels.single;
        first.tell(AudioChannelEventKind.playing);
        async.flushMicrotasks();
        unawaited(a.pause());
        async.flushMicrotasks();
        expect(a.state, AudioPlaybackState.paused);

        // Told in the turn its channel closes, and after.
        first.tell(AudioChannelEventKind.playing);
        unawaited(b.play());
        expect(first.closed, isTrue);
        first
          ..tell(AudioChannelEventKind.ended)
          ..tell(AudioChannelEventKind.error);
        async.flushMicrotasks();
        expect(a.state, AudioPlaybackState.paused);
        expect(a.error, isNull);
        expect(b.state, AudioPlaybackState.loading);
        session.dispose();
      });
    });

    test('duration: the track\'s, its waveform\'s, then the channel\'s', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(
          durations: {_source('a'): const Duration(seconds: 12)},
        );
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a', waveform: _waveform(11)));
        expect(player.duration, const Duration(seconds: 11));
        session.player(
          _track(
            'a',
            duration: const Duration(seconds: 10),
            waveform: _waveform(11),
          ),
        );
        expect(player.duration, const Duration(seconds: 10));
        unawaited(player.play());
        async.elapse(Duration.zero);
        expect(player.duration, const Duration(seconds: 12));
        session.dispose();
      });
    });

    test('pauseAll pauses every player', () {
      fakeAsync((async) {
        final session = AudioSession(
          backend: MemoryAudioBackend(),
          policy: AudioPolicy.mix,
        );
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        unawaited(b.play());
        async.elapse(Duration.zero);
        unawaited(session.pauseAll());
        async.elapse(Duration.zero);
        expect(a.state, AudioPlaybackState.paused);
        expect(b.state, AudioPlaybackState.paused);
        session.dispose();
      });
    });

    test('dispose closes every channel', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend, policy: AudioPolicy.mix);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        unawaited(b.play());
        async.elapse(Duration.zero);
        expect(backend.openChannels, hasLength(2));
        expect(async.periodicTimerCount, 2);
        session.dispose();
        expect(backend.openChannels, isEmpty);
        expect(async.periodicTimerCount, 0);
        // A play after: nothing opens.
        unawaited(a.play());
        async.elapse(Duration.zero);
        expect(backend.openChannels, isEmpty);
      });
    });

    test('after dispose: player() throws, each player idle without a '
        'channel, nothing notified', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(readyDelay: _ms100);
        final session = AudioSession(backend: backend, policy: AudioPolicy.mix);
        final a = session.player(_track('a'));
        final b = session.player(_track('b'));
        unawaited(a.play());
        async.elapse(_ms100);
        unawaited(b.play());
        expect(a.state, AudioPlaybackState.playing);
        expect(b.state, AudioPlaybackState.loading);
        var notified = 0;
        a.addListener(() => notified++);
        b.addListener(() => notified++);

        session.dispose();
        expect(notified, 0);
        for (final player in [a, b]) {
          expect(player.state, AudioPlaybackState.idle);
          expect(player.isActive, isFalse);
        }
        expect(backend.openChannels, isEmpty);
        expect(async.periodicTimerCount, 0);
        expect(() => session.player(_track('a')), throwsStateError);
        expect(() => session.player(_track('c')), throwsStateError);

        backend.advance(const Duration(seconds: 1));
        async.elapse(const Duration(seconds: 1));
        expect(notified, 0);
        expect(a.state, AudioPlaybackState.idle);
        expect(b.state, AudioPlaybackState.idle);
      });
    });

    test('dispose while a play is pending: idle, nothing plays', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(readyDelay: _ms100);
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        var completed = false;
        Object? thrown;
        unawaited(
          player.play().then(
            (_) => completed = true,
            onError: (Object error) => thrown = error,
          ),
        );
        expect(player.state, AudioPlaybackState.loading);
        var notified = 0;
        player.addListener(() => notified++);

        session.dispose();
        async.elapse(const Duration(milliseconds: 200));
        expect(completed, isTrue);
        expect(thrown, isNull);
        expect(player.state, AudioPlaybackState.idle);
        expect(player.error, isNull);
        expect(notified, 0);
        final channel = backend.channels.single;
        expect(channel.closed, isTrue);
        expect(channel.playing, isFalse);
      });
    });

    test('a player disposed by the app: its sound stops, nothing notified '
        'after', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final session = AudioSession(backend: backend);
        final player = session.player(_track('a'));
        unawaited(player.play());
        async.elapse(Duration.zero);
        expect(async.periodicTimerCount, 1);
        var notified = 0;
        player.addListener(() => notified++);

        player.dispose();
        expect(backend.openChannels, isEmpty);
        expect(async.periodicTimerCount, 0);
        expect(player.isActive, isFalse);
        expect(notified, 0);
        backend.advance(const Duration(seconds: 1));
        async.elapse(const Duration(seconds: 1));
        expect(notified, 0);
        // A play does nothing; the session disposes it again: nothing.
        unawaited(player.play());
        async.elapse(Duration.zero);
        expect(backend.openChannels, isEmpty);
        session.dispose();
        expect(notified, 0);
      });
    });
  });

  group('AudioScope', () {
    testComponents('of: the session of the AudioScope', (tester) async {
      final session = AudioSession(backend: MemoryAudioBackend());
      addTearDown(session.dispose);
      AudioSession? inside;
      AudioSession? outside;
      Object? outsideError;
      tester.pumpComponent(
        funiUiJaspr.component(
          funi.MaterialApp(
            home: funi.Column(
              children: [
                AudioScope(
                  session: session,
                  child: funi.Builder(
                    builder: (context) {
                      inside = AudioSession.of(context);
                      return const funi.Text('inside');
                    },
                  ),
                ),
                funi.Builder(
                  builder: (context) {
                    outside = AudioSession.maybeOf(context);
                    try {
                      AudioSession.of(context);
                    } on StateError catch (error) {
                      outsideError = error;
                    }
                    return const funi.Text('outside');
                  },
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('inside'), findsOneComponent);
      expect(find.text('outside'), findsOneComponent);
      expect(inside, same(session));
      expect(outside, isNull);
      expect(outsideError, isA<StateError>());
    });
  });
}
