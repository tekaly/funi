// The just_audio channel on a fake native player: what the contract of
// AudioChannel asks, without a platform plugin.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_audio_flutter/funi_audio_flutter.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

const _duration = Duration(seconds: 3);

/// The native players of a test, none really playing.
class _FakePlatform extends JustAudioPlatform {
  final players = <_FakePlayer>[];

  /// Holds the load of the next players until [releaseLoad] is called.
  var holdLoad = false;

  /// The error of the load of the next players.
  Object? loadError;

  final _release = Completer<void>();

  void releaseLoad() => _release.complete();

  /// Holds the seeks of the next players until [releaseSeek] is called.
  var holdSeek = false;

  final _seekRelease = Completer<void>();

  void releaseSeek() => _seekRelease.complete();

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async {
    final player = _FakePlayer(
      request.id,
      gate: holdLoad ? _release.future : null,
      seekGate: holdSeek ? _seekRelease.future : null,
      loadError: loadError,
    );
    players.add(player);
    return player;
  }

  /// The ids of the players freed.
  final disposed = <String>[];

  @override
  Future<DisposePlayerResponse> disposePlayer(
    DisposePlayerRequest request,
  ) async {
    disposed.add(request.id);
    return DisposePlayerResponse();
  }

  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(
    DisposeAllPlayersRequest request,
  ) async => DisposeAllPlayersResponse();
}

class _FakePlayer extends AudioPlayerPlatform {
  _FakePlayer(super.id, {this.gate, this.seekGate, this.loadError});

  final Future<void>? gate;
  final Future<void>? seekGate;
  final Object? loadError;
  final _events = StreamController<PlaybackEventMessage>.broadcast();
  Completer<void>? _playing;

  /// What the channel asked of the native player.
  final calls = <String>[];
  Duration? initialPosition;
  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;

  void _event(ProcessingStateMessage state, [Duration? position]) {
    _events.add(
      PlaybackEventMessage(
        processingState: state,
        updateTime: DateTime.now(),
        updatePosition: position ?? Duration.zero,
        bufferedPosition: _duration,
        duration: _duration,
        icyMetadata: null,
        currentIndex: 0,
        androidAudioSessionId: null,
      ),
    );
  }

  /// The sound reaches its end: the native play completes.
  void finish() {
    _event(ProcessingStateMessage.completed, _duration);
    _completePlay();
  }

  /// Ends the native play, once: a second completion is a bug of the test.
  void _completePlay() {
    final playing = _playing;
    if (playing != null && !playing.isCompleted) {
      playing.complete();
    }
  }

  @override
  Future<LoadResponse> load(LoadRequest request) async {
    calls.add('load');
    initialPosition = request.initialPosition;
    await gate;
    final error = loadError;
    if (error != null) {
      throw error;
    }
    final position = request.initialPosition;
    scheduleMicrotask(() => _event(ProcessingStateMessage.ready, position));
    return LoadResponse(duration: _duration);
  }

  @override
  Future<PlayResponse> play(PlayRequest request) async {
    calls.add('play');
    // Like a real player: completes when the playback stops.
    await (_playing = Completer<void>()).future;
    return PlayResponse();
  }

  @override
  Future<PauseResponse> pause(PauseRequest request) async {
    calls.add('pause');
    _completePlay();
    return PauseResponse();
  }

  @override
  Future<SeekResponse> seek(SeekRequest request) async {
    calls.add('seek ${request.position?.inSeconds}');
    await seekGate;
    _event(ProcessingStateMessage.ready, request.position);
    return SeekResponse();
  }

  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) async =>
      SetVolumeResponse();

  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async =>
      SetSpeedResponse();

  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async =>
      SetPitchResponse();

  @override
  Future<SetSkipSilenceResponse> setSkipSilence(
    SetSkipSilenceRequest request,
  ) async => SetSkipSilenceResponse();

  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async =>
      SetLoopModeResponse();

  @override
  Future<SetShuffleModeResponse> setShuffleMode(
    SetShuffleModeRequest request,
  ) async => SetShuffleModeResponse();

  @override
  Future<DisposeResponse> dispose(DisposeRequest request) async {
    await _events.close();
    return DisposeResponse();
  }
}

/// The kinds of the events a channel tells, in order.
List<AudioChannelEventKind> _kinds(List<AudioChannelEvent> events) => [
  for (final event in events) event.kind,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _FakePlatform platform;
  late AudioChannel channel;
  late List<AudioChannelEvent> events;
  final source = AudioSource.url(Uri.parse('https://example.com/walk.mp3'));

  setUp(() {
    platform = _FakePlatform();
    JustAudioPlatform.instance = platform;
    // The audio session of the app: always granted.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.ryanheise.audio_session'),
          (call) async => true,
        );
  });

  /// Opens a channel, listening at once.
  void open([AudioSource? opened]) {
    channel = JustAudioBackend().open(opened ?? source);
    events = [];
    channel.events.listen(events.add);
    addTearDown(channel.close);
  }

  Future<void> settle() => pumpEventQueue(times: 50);

  test('loading, then ready with the duration', () async {
    open();
    await settle();
    expect(_kinds(events), [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.ready,
    ]);
    expect(events.last.duration, _duration);
    expect(platform.players, hasLength(1));
    expect(platform.players.single.calls, ['load']);
  });

  test('a play before ready starts once the sound is ready', () async {
    platform.holdLoad = true;
    open();
    await channel.play();
    await settle();
    expect(_kinds(events), [AudioChannelEventKind.loading]);
    expect(platform.players.single.calls, ['load']);

    platform.releaseLoad();
    await settle();
    expect(_kinds(events), [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.ready,
      AudioChannelEventKind.playing,
    ]);
    expect(platform.players.single.calls, ['load', 'play']);
  });

  test('a pause cancels a play waiting for the sound, no error', () async {
    platform.holdLoad = true;
    open();
    await channel.play();
    await channel.pause();
    platform.releaseLoad();
    await settle();
    expect(_kinds(events), [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.ready,
    ]);
    expect(platform.players.single.calls, ['load']);
  });

  test('a seek before the sound loads is kept and applied', () async {
    platform.holdLoad = true;
    open();
    await channel.seek(const Duration(seconds: 2));
    expect(channel.position, const Duration(seconds: 2));
    await channel.seek(const Duration(seconds: -5));
    expect(channel.position, Duration.zero);
    await channel.seek(const Duration(seconds: 2));
    platform.releaseLoad();
    await settle();
    expect(platform.players.single.initialPosition, const Duration(seconds: 2));
    expect(channel.position, const Duration(seconds: 2));
  });

  test(
    'a seek while the seek after the load is applied: the last wins',
    () async {
      platform.holdLoad = true;
      platform.holdSeek = true;
      open();
      await settle();
      // Asked once the load started: applied after it.
      await channel.seek(const Duration(seconds: 2));
      platform.releaseLoad();
      await settle();
      final player = platform.players.single;
      expect(player.calls, ['load', 'seek 2']);
      expect(_kinds(events), [AudioChannelEventKind.loading]);

      // The seek 2 is held by the native player: this one comes meanwhile.
      await channel.seek(const Duration(seconds: 1));
      await channel.seek(const Duration(seconds: 3));
      expect(channel.position, const Duration(seconds: 3));
      platform.releaseSeek();
      await settle();
      expect(player.calls, ['load', 'seek 2', 'seek 3']);
      expect(_kinds(events), [
        AudioChannelEventKind.loading,
        AudioChannelEventKind.ready,
      ]);
      // The position follows the player now, a seek moves it.
      expect(channel.position, const Duration(seconds: 3));
      await channel.seek(const Duration(seconds: 1));
      expect(channel.position, const Duration(seconds: 1));
      expect(player.calls.last, 'seek 1');
    },
  );

  test('play, pause, play: playing, paused, playing', () async {
    open();
    await settle();
    await channel.play();
    await settle();
    await channel.pause();
    await settle();
    await channel.play();
    await settle();
    expect(_kinds(events), [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.ready,
      AudioChannelEventKind.playing,
      AudioChannelEventKind.paused,
      AudioChannelEventKind.playing,
    ]);
  });

  test('the end: ended alone, a seek and a play start it again', () async {
    open();
    await settle();
    await channel.play();
    await settle();
    platform.players.single.finish();
    await settle();
    expect(_kinds(events).skip(2), [
      AudioChannelEventKind.playing,
      AudioChannelEventKind.ended,
    ]);
    expect(channel.position, _duration);
    // The channel paused the player at the end (just_audio keeps playing).
    expect(platform.players.single.calls.last, 'pause');

    await channel.seek(Duration.zero);
    await channel.play();
    await settle();
    expect(_kinds(events).skip(4), [AudioChannelEventKind.playing]);
    expect(channel.position, lessThan(const Duration(seconds: 1)));
  });

  test('a source that cannot load: an error event, a play throws', () async {
    platform.loadError = PlatformException(code: '404', message: 'not found');
    open();
    // The play of the tap, before the failure is known.
    await channel.play();
    await settle();
    expect(_kinds(events), [
      AudioChannelEventKind.loading,
      AudioChannelEventKind.error,
    ]);
    expect(events.last.error, isA<AudioException>());
    expect(platform.players.single.calls, ['load']);
    await expectLater(channel.play(), throwsA(isA<AudioException>()));
    // Told once.
    expect(events, hasLength(2));
  });

  test('close is idempotent and silences the channel', () async {
    open();
    await settle();
    await channel.play();
    await settle();
    final before = events.length;
    final done = channel.events.isEmpty;
    await channel.close();
    await channel.close();
    expect(await done, isTrue);
    expect(events, hasLength(before));
    expect(platform.disposed, [platform.players.single.id]);
    await expectLater(channel.play(), throwsA(isA<AudioException>()));
    // No call after the close.
    await channel.pause();
    await channel.seek(const Duration(seconds: 1));
  });
}
