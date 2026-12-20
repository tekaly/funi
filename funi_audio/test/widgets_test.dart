// The blocks (play button, waveform bars, time text) drawn by the jaspr
// renderer on the VM, on the memory backend.
@TestOn('vm')
library;

import 'dart:async';

import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

import 'src/audio_test_helpers.dart';

void main() {
  late MemoryAudioBackend backend;
  late AudioSession session;
  setUp(() {
    backend = MemoryAudioBackend();
    session = AudioSession(backend: backend);
    addTearDown(session.dispose);
  });

  group('AudioPlayButton', () {
    testComponents('play, then pause once playing; its label', (tester) async {
      pumpUnderScope(tester, session, AudioPlayButton(track: testTrack()));
      await tester.pump();
      expect(playButton()!.attributes?['aria-label'], 'Play Morning walk');
      expect(playButton()!.attributes?['title'], 'Play Morning walk');

      await press(tester);
      await tester.pump();
      await Future<void>.delayed(Duration.zero);
      await tester.pump();
      expect(session.playerOf('walk')!.state, AudioPlaybackState.playing);
      expect(playButton()!.attributes?['aria-label'], 'Pause Morning walk');

      await press(tester);
      await tester.pump();
      expect(session.playerOf('walk')!.state, AudioPlaybackState.paused);
      expect(playButton()!.attributes?['aria-label'], 'Play Morning walk');
    });

    testComponents('while loading: a progress ring', (tester) async {
      backend = MemoryAudioBackend(readyDelay: const Duration(seconds: 5));
      session = AudioSession(backend: backend);
      addTearDown(session.dispose);
      pumpUnderScope(tester, session, AudioPlayButton(track: testTrack()));
      await tester.pump();
      expect(withClass('funi-vector-shape'), findsOneComponent);
      expect(withClass('funi-progress'), findsNothing);

      final player = session.playerOf('walk')!;
      unawaited(player.play());
      await tester.pump();
      expect(player.state, AudioPlaybackState.loading);
      // The ring in place of the glyph; the button says pause.
      expect(playButton()!.attributes?['aria-label'], 'Pause Morning walk');
      expect(withClass('funi-vector-shape'), findsNothing);
      expect(withClass('funi-progress'), findsOneComponent);
    });

    testComponents("on error: Can't play, a press retries", (tester) async {
      backend.refusePlay = true;
      pumpUnderScope(tester, session, AudioPlayButton(track: testTrack()));
      await tester.pump();
      await press(tester);
      await Future<void>.delayed(Duration.zero);
      await tester.pump();
      final player = session.playerOf('walk')!;
      expect(player.state, AudioPlaybackState.error);
      expect(
        playButton()!.attributes?['aria-label'],
        "Can't play Morning walk",
      );
      final button = playButton();
      expect(
        button!.styles?.properties['--funi-bg'],
        hexOf(testScheme.errorContainer),
      );
      expect(
        find.descendant(
          of: find.byComponentPredicate((c) => c == button),
          matching: find.byComponentPredicate(
            (component) =>
                component is DomComponent &&
                component.tag == 'path' &&
                component.styles?.properties['fill'] ==
                    hexOf(testScheme.onErrorContainer),
          ),
        ),
        findsOneComponent,
      );

      // The next press plays.
      backend.refusePlay = false;
      await press(tester);
      await Future<void>.delayed(Duration.zero);
      await tester.pump();
      expect(player.state, AudioPlaybackState.playing);
      expect(playButton()!.attributes?['aria-label'], 'Pause Morning walk');
    });
  });

  group('AudioWaveformBars', () {
    testComponents('their heights from the waveform, the minimum without one', (
      tester,
    ) async {
      pumpUnderScope(
        tester,
        session,
        AudioWaveformBars(
          track: testTrack(waveform: testWaveform({0: 0.5, 1: 0.25})),
          height: 50,
          barCount: 30,
        ),
      );
      await tester.pump();
      var bars = barsOf();
      expect(bars, hasLength(30));
      // The loudest block is the full height, a quarter of the peak a
      // half of it, a silent one the minimum.
      expect(bars[0]['height'], '50px');
      expect(bars[1]['height'], '25px');
      expect(bars[2]['height'], '3px');
    });

    testComponents('without a waveform: every bar at the minimum', (
      tester,
    ) async {
      pumpUnderScope(
        tester,
        session,
        AudioWaveformBars(track: testTrack(), height: 50, barCount: 8),
      );
      await tester.pump();
      final bars = barsOf();
      expect(bars, hasLength(8));
      expect(bars.map((bar) => bar['height']).toSet(), {'3px'});
    });

    testComponents('the label: position of duration', (tester) async {
      pumpUnderScope(tester, session, AudioWaveformBars(track: testTrack()));
      await tester.pump();
      expect(
        domOf(strips.evaluate().single).attributes?['aria-label'],
        'Seek Morning walk, 0:00 of 0:30',
      );
      await session.player(testTrack()).seek(const Duration(seconds: 15));
      await tester.pump();
      expect(
        domOf(strips.evaluate().single).attributes?['aria-label'],
        'Seek Morning walk, 0:15 of 0:30',
      );
    });

    testComponents('played bars: 32 of 64 at half', (tester) async {
      pumpUnderScope(tester, session, AudioWaveformBars(track: testTrack()));
      await tester.pump();
      final primary = hexOf(testScheme.primary);
      final rest = hexOf(testScheme.outlineVariant);
      expect(
        barsOf().where((bar) => bar['background-color'] == primary),
        isEmpty,
      );
      await session.player(testTrack()).seek(const Duration(seconds: 15));
      await tester.pump();
      final bars = barsOf();
      expect(bars, hasLength(64));
      expect(
        bars.where((bar) => bar['background-color'] == primary),
        hasLength(32),
      );
      expect(
        bars.where((bar) => bar['background-color'] == rest),
        hasLength(32),
      );
      // The first ones.
      expect(bars[31]['background-color'], primary);
      expect(bars[32]['background-color'], rest);
    });

    testComponents('a tap on bar 16 seeks to 7.5 s', (tester) async {
      pumpUnderScope(tester, session, AudioWaveformBars(track: testTrack()));
      await tester.pump();
      final cells = cellsOf();
      expect(cells, hasLength(64));
      await tester.click(
        find.byComponentPredicate((c) => c == cells[16].component),
      );
      await tester.pump();
      expect(
        session.playerOf('walk')!.position,
        const Duration(milliseconds: 7500),
      );
    });

    testComponents('no duration: a tap seeks nothing, 0:00', (tester) async {
      final track = testTrack(duration: null);
      pumpUnderScope(
        tester,
        session,
        funi.Column(
          children: [
            AudioWaveformBars(track: track),
            AudioTimeText(track: track),
          ],
        ),
      );
      await tester.pump();
      final cell = cellsOf()[16].component;
      await tester.click(find.byComponentPredicate((c) => c == cell));
      await tester.pump();
      expect(session.playerOf('walk')!.position, Duration.zero);
      expect(find.text('0:00'), findsOneComponent);
    });

    testComponents('not draggable: no pan class', (tester) async {
      pumpUnderScope(tester, session, AudioWaveformBars(track: testTrack()));
      await tester.pump();
      expect(
        find.byComponentPredicate(
          (component) =>
              component is DomComponent &&
              (component.classes ?? '').contains('funi-pan'),
        ),
        findsOneComponent,
      );
      pumpUnderScope(
        tester,
        session,
        AudioWaveformBars(track: testTrack(), draggable: false),
      );
      await tester.pump();
      expect(
        find.byComponentPredicate(
          (component) =>
              component is DomComponent &&
              (component.classes ?? '').contains('funi-pan'),
        ),
        findsNothing,
      );
    });
  });

  group('AudioTimeText', () {
    testComponents('0:12 / 0:30, the position alone, the duration', (
      tester,
    ) async {
      final track = testTrack();
      pumpUnderScope(
        tester,
        session,
        funi.Column(
          children: [
            AudioTimeText(track: track),
            AudioTimeText(track: track, mode: AudioTimeTextMode.position),
            AudioTimeText(track: track, mode: AudioTimeTextMode.duration),
          ],
        ),
      );
      await tester.pump();
      expect(find.text('0:00 / 0:30'), findsOneComponent);
      expect(find.text('0:00'), findsOneComponent);
      expect(find.text('0:30'), findsOneComponent);
      await session.player(track).seek(const Duration(seconds: 12));
      await tester.pump();
      expect(find.text('0:12 / 0:30'), findsOneComponent);
      expect(find.text('0:12'), findsOneComponent);
      expect(find.text('0:30'), findsOneComponent);
    });

    test('formatAudioTime', () {
      expect(formatAudioTime(Duration.zero), '0:00');
      expect(formatAudioTime(const Duration(seconds: 5)), '0:05');
      expect(formatAudioTime(const Duration(milliseconds: 12900)), '0:12');
      expect(formatAudioTime(const Duration(minutes: 12, seconds: 7)), '12:07');
      expect(
        formatAudioTime(const Duration(minutes: 59, seconds: 59)),
        '59:59',
      );
      expect(formatAudioTime(const Duration(hours: 1, seconds: 5)), '1:00:05');
      expect(formatAudioTime(const Duration(hours: 12)), '12:00:00');
      expect(formatAudioTime(const Duration(seconds: -3)), '0:00');
    });
  });
}
