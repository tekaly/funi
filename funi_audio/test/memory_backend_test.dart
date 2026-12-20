import 'package:fake_async/fake_async.dart';
import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:test/test.dart';

final _url = Uri.parse('https://example.com/a.mp3');

void main() {
  group('MemoryAudioBackend', () {
    test('a channel: loading then ready with its duration', () {
      fakeAsync((async) {
        final source = AudioSource.url(_url);
        final backend = MemoryAudioBackend(
          durations: {source: const Duration(seconds: 12)},
          readyDelay: const Duration(milliseconds: 50),
        );
        final channel = backend.open(source);
        final events = <AudioChannelEvent>[];
        channel.events.listen(events.add);
        async.elapse(const Duration(milliseconds: 10));
        expect(events.map((e) => e.kind), [AudioChannelEventKind.loading]);
        async.elapse(const Duration(milliseconds: 50));
        expect(events.map((e) => e.kind), [
          AudioChannelEventKind.loading,
          AudioChannelEventKind.ready,
        ]);
        expect(events.last.duration, const Duration(seconds: 12));
      });
    });

    test('play, advance, pause, seek; ended at the duration', () {
      fakeAsync((async) {
        final source = AudioSource.url(_url);
        final backend = MemoryAudioBackend(
          durations: {source: const Duration(seconds: 12)},
        );
        final channel = backend.open(source);
        final kinds = <AudioChannelEventKind>[];
        channel.events.listen((e) => kinds.add(e.kind));
        async.elapse(Duration.zero);
        channel.play();
        async.flushMicrotasks();
        expect(channel.playing, isTrue);
        expect(kinds.last, AudioChannelEventKind.playing);
        backend.advance(const Duration(seconds: 5));
        expect(channel.position, const Duration(seconds: 5));
        channel.pause();
        async.flushMicrotasks();
        expect(channel.playing, isFalse);
        expect(kinds.last, AudioChannelEventKind.paused);
        backend.advance(const Duration(seconds: 3));
        expect(channel.position, const Duration(seconds: 5));
        channel.play();
        async.flushMicrotasks();
        channel.seek(const Duration(seconds: 11));
        backend.advance(const Duration(seconds: 2));
        async.flushMicrotasks();
        expect(channel.position, const Duration(seconds: 12));
        expect(channel.playing, isFalse);
        expect(kinds.last, AudioChannelEventKind.ended);
      });
    });

    test('a play before ready starts once ready; a pause before then '
        'cancels it', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(
          readyDelay: const Duration(milliseconds: 100),
        );
        final first = backend.open(AudioSource.url(_url));
        final kinds = <AudioChannelEventKind>[];
        first.events.listen((e) => kinds.add(e.kind));
        first.play();
        expect(first.playing, isFalse);
        async.elapse(const Duration(milliseconds: 100));
        expect(first.playing, isTrue);
        expect(kinds, contains(AudioChannelEventKind.playing));

        final second = backend.open(AudioSource.url(_url));
        second.play();
        second.pause();
        async.elapse(const Duration(milliseconds: 200));
        expect(second.playing, isFalse);
        expect(second.playCalls, 1);
      });
    });

    test('a refused play: the error told is the one thrown; then a play '
        'plays', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend()..refusePlay = true;
        final channel = backend.open(AudioSource.url(_url));
        final events = <AudioChannelEvent>[];
        channel.events.listen(events.add);
        // Ready: the retry plays at once.
        async.elapse(Duration.zero);
        Object? thrown;
        channel.play().catchError((Object e) {
          thrown = e;
        });
        async.flushMicrotasks();
        expect(thrown, isA<AudioException>());
        expect(events.last.kind, AudioChannelEventKind.error);
        expect(events.last.error, same(thrown));
        expect(channel.playing, isFalse);

        backend.refusePlay = false;
        channel.play();
        async.flushMicrotasks();
        expect(channel.playing, isTrue);
        expect(events.last.kind, AudioChannelEventKind.playing);
      });
    });

    test('a refused play cancels a play waiting for the sound', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend(
          readyDelay: const Duration(milliseconds: 100),
        );
        final channel = backend.open(AudioSource.url(_url));
        channel.play();
        backend.refusePlay = true;
        channel.play().catchError((Object _) {});
        async.elapse(const Duration(milliseconds: 200));
        expect(channel.playing, isFalse);
        expect(channel.playCalls, 2);
      });
    });

    test('a play on a closed channel throws, tells nothing', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final channel = backend.open(AudioSource.url(_url));
        final kinds = <AudioChannelEventKind>[];
        channel.events.listen((e) => kinds.add(e.kind));
        async.flushMicrotasks();
        channel.close();
        async.flushMicrotasks();
        final count = kinds.length;
        Object? thrown;
        channel.play().catchError((Object e) {
          thrown = e;
        });
        async.elapse(const Duration(seconds: 1));
        expect(thrown, isA<AudioException>());
        expect(channel.playCalls, 1);
        expect(channel.playing, isFalse);
        expect(kinds, hasLength(count));
      });
    });

    test('a play once ended starts from 0', () {
      fakeAsync((async) {
        final source = AudioSource.url(_url);
        final backend = MemoryAudioBackend(
          durations: {source: const Duration(seconds: 2)},
        );
        final channel = backend.open(source);
        final kinds = <AudioChannelEventKind>[];
        channel.events.listen((e) => kinds.add(e.kind));
        async.elapse(Duration.zero);
        channel.play();
        backend.advance(const Duration(seconds: 3));
        async.flushMicrotasks();
        expect(kinds.last, AudioChannelEventKind.ended);
        expect(channel.position, const Duration(seconds: 2));

        channel.play();
        async.flushMicrotasks();
        expect(channel.playing, isTrue);
        expect(channel.position, Duration.zero);
        expect(kinds.last, AudioChannelEventKind.playing);
        backend.advance(const Duration(seconds: 1));
        expect(channel.position, const Duration(seconds: 1));
      });
    });

    test('a seek is clamped to the sound', () {
      final source = AudioSource.url(_url);
      final backend = MemoryAudioBackend(
        durations: {source: const Duration(seconds: 12)},
      );
      final channel = backend.open(source);
      addTearDown(channel.close);
      channel.seek(const Duration(seconds: -1));
      expect(channel.position, Duration.zero);
      channel.seek(const Duration(seconds: 20));
      expect(channel.position, const Duration(seconds: 12));
      channel.seek(const Duration(seconds: 5));
      expect(channel.position, const Duration(seconds: 5));
    });

    test('advance moves the open channels only', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final closed = backend.open(AudioSource.url(_url));
        final open = backend.open(AudioSource.url(_url));
        async.elapse(Duration.zero);
        closed.play();
        open.play();
        backend.advance(const Duration(seconds: 1));
        closed.close();
        async.flushMicrotasks();
        backend.advance(const Duration(seconds: 2));
        expect(closed.position, const Duration(seconds: 1));
        expect(open.position, const Duration(seconds: 3));
      });
    });

    test('isPlaying: the sound now; tell changes nothing', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final channel = backend.open(AudioSource.url(_url));
        final kinds = <AudioChannelEventKind>[];
        channel.events.listen((e) => kinds.add(e.kind));
        async.elapse(Duration.zero);
        expect(channel.isPlaying, isFalse);
        channel.play();
        expect(channel.isPlaying, isTrue);
        channel.pause();
        expect(channel.isPlaying, isFalse);
        async.flushMicrotasks();

        // A stale playing: told as is, the channel still paused.
        channel.tell(const AudioChannelEvent(AudioChannelEventKind.playing));
        async.flushMicrotasks();
        expect(kinds.last, AudioChannelEventKind.playing);
        expect(channel.isPlaying, isFalse);
        expect(channel.playing, isFalse);

        // Closed: false, nothing told.
        channel.play();
        channel.close();
        expect(channel.isPlaying, isFalse);
        async.flushMicrotasks();
        final told = kinds.length;
        channel.tell(const AudioChannelEvent(AudioChannelEventKind.playing));
        async.flushMicrotasks();
        expect(kinds, hasLength(told));
      });
    });

    test('close', () {
      fakeAsync((async) {
        final backend = MemoryAudioBackend();
        final channel = backend.open(AudioSource.url(_url));
        final other = backend.open(AudioSource.url(_url));
        var done = false;
        channel.events.listen((_) {}, onDone: () => done = true);
        channel.close();
        async.flushMicrotasks();
        expect(channel.closed, isTrue);
        expect(backend.channels, [channel, other]);
        expect(backend.openChannels, [other]);
        expect(done, isTrue);
      });
    });
  });

  test('sources: equal by value, the key of an asset', () {
    const withPackage = AudioAssetSource('audio/a.mp3', package: 'p');
    expect(withPackage.key, 'packages/p/audio/a.mp3');
    expect(const AudioAssetSource('audio/a.mp3').key, 'audio/a.mp3');
    expect(AudioSource.url(Uri.parse('x')), AudioSource.url(Uri.parse('x')));
    expect(
      AudioSource.url(Uri.parse('x')).hashCode,
      AudioSource.url(Uri.parse('x')).hashCode,
    );
    expect(
      const AudioSource.asset('a', package: 'p'),
      const AudioSource.asset('a', package: 'p'),
    );
    expect(
      const AudioSource.asset('a', package: 'p'),
      isNot(const AudioSource.asset('a')),
    );
    expect(
      AudioSource.url(Uri.parse('x')),
      isNot(const AudioSource.asset('x')),
    );
  });

  test('the default backend on the VM is a memory one', () {
    expect(audioBackend, isA<MemoryAudioBackend>());
    expect(createBrowserAudioBackend(), isNull);
    // In a browser: browser_backend_browser_test.dart.
  }, testOn: 'vm');

  test('a track keeps what it is given', () {
    const track = AudioTrack(
      id: 't1',
      source: AudioSource.asset('a.mp3'),
      title: 'A',
      duration: Duration(seconds: 3),
    );
    expect(track.id, 't1');
    expect(track.artist, isNull);
    expect(track.waveform, isNull);
    expect(track.duration, const Duration(seconds: 3));
  });
}
