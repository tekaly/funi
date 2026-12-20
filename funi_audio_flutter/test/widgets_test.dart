// The audio widgets drawn by the Flutter renderer, on the memory backend
// (no plugin call): the scenarios funi_audio's jaspr tests check in html.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

AudioTrack _track({String id = 'walk', String title = 'Morning walk'}) =>
    AudioTrack(
      id: id,
      source: AudioSource.url(Uri.parse('https://example.com/$id.mp3')),
      title: title,
      duration: const Duration(seconds: 30),
    );

/// Pumps [child] at the top left, under an [AudioScope] of [session].
Future<void> _pump(
  WidgetTester tester,
  AudioSession session,
  funi.Widget child,
) async {
  await tester.pumpWidget(
    funiUiFlutter.widget(
      funi.MaterialApp(
        home: AudioScope(
          session: session,
          child: funi.Scaffold(
            body: funi.Align(alignment: funi.Alignment.topLeft, child: child),
          ),
        ),
      ),
    ),
  );
}

/// Lets a play reach the backend and the channel become ready.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 10));
}

/// The strips taking a drag.
Finder _dragStrips() => find.byWidgetPredicate(
  (widget) => widget is m.GestureDetector && widget.onPanStart != null,
);

/// The bars of a strip: the widgets taking a tap.
Finder _bars([Finder? within]) {
  final bars = find.byWidgetPredicate(
    (widget) => widget is m.GestureDetector && widget.onTap != null,
  );
  return within == null ? bars : find.descendant(of: within, matching: bars);
}

/// The ink wells of the page (the buttons' included).
final _inkWells = find.byType(m.InkWell);

/// The Material surfaces of the page.
final _materials = find.byType(m.Material);

/// The strip of bars: an image for a screen reader.
final _strip = find.bySemanticsLabel(RegExp('^Seek'));

void main() {
  late MemoryAudioBackend backend;
  late AudioSession session;
  setUp(() {
    backend = MemoryAudioBackend();
    session = AudioSession(backend: backend);
  });

  /// Ends the test: the tree gone, then the session (no timer left).
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const m.SizedBox());
    session.dispose();
  }

  testWidgets('the play button: play, pause, their labels', (tester) async {
    await _pump(tester, session, AudioPlayButton(track: _track()));
    expect(find.byTooltip('Play Morning walk'), findsOneWidget);

    await tester.tap(find.byTooltip('Play Morning walk'));
    await _settle(tester);
    expect(session.playerOf('walk')!.state, AudioPlaybackState.playing);
    expect(find.byTooltip('Pause Morning walk'), findsOneWidget);

    await tester.tap(find.byTooltip('Pause Morning walk'));
    await _settle(tester);
    expect(session.playerOf('walk')!.state, AudioPlaybackState.paused);
    expect(find.byTooltip('Play Morning walk'), findsOneWidget);
    await finish(tester);
  });

  testWidgets("on error: Can't play, a press retries", (tester) async {
    backend.refusePlay = true;
    await _pump(tester, session, AudioPlayButton(track: _track()));
    await tester.tap(find.byTooltip('Play Morning walk'));
    await _settle(tester);
    expect(session.playerOf('walk')!.state, AudioPlaybackState.error);
    expect(find.byTooltip("Can't play Morning walk"), findsOneWidget);

    backend.refusePlay = false;
    await tester.tap(find.byTooltip("Can't play Morning walk"));
    await _settle(tester);
    expect(session.playerOf('walk')!.state, AudioPlaybackState.playing);
    expect(find.byTooltip('Pause Morning walk'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the label of the strip and the time text follow the seek', (
    tester,
  ) async {
    final track = _track();
    await _pump(
      tester,
      session,
      funi.Column(
        children: [
          AudioWaveformBars(track: track),
          AudioTimeText(track: track),
        ],
      ),
    );
    expect(find.bySemanticsLabel('Seek Morning walk, 0:00 of 0:30'), findsOne);
    expect(find.text('0:00 / 0:30'), findsOneWidget);
    await session.player(track).seek(const Duration(seconds: 15));
    await tester.pump();
    expect(find.bySemanticsLabel('Seek Morning walk, 0:15 of 0:30'), findsOne);
    expect(find.text('0:15 / 0:30'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a tap on bar 16 seeks to 7.5 s', (tester) async {
    await _pump(tester, session, AudioWaveformBars(track: _track()));
    expect(_bars(), findsNWidgets(64));
    await tester.tap(_bars().at(16));
    await tester.pump();
    expect(
      session.playerOf('walk')!.position,
      const Duration(milliseconds: 7500),
    );
    await finish(tester);
  });

  testWidgets('a drag ending over a bar seeks where it ended', (tester) async {
    await _pump(
      tester,
      session,
      funi.SizedBox(width: 300, child: AudioWaveformBars(track: _track())),
    );
    final strip = tester.getRect(_dragStrips());
    expect(strip.width, 300);
    // From x 30 to x 150: the middle of the strip, 15 s.
    await tester.dragFrom(
      Offset(strip.left + 30, strip.center.dy),
      const Offset(120, 0),
    );
    await tester.pump();
    final player = session.playerOf('walk')!;
    expect(player.position, const Duration(seconds: 15));

    // To x 160, over bar 34 (it starts at 15.94 s): 16 s, where it ended.
    await tester.dragFrom(
      Offset(strip.left + 30, strip.center.dy),
      const Offset(130, 0),
    );
    await tester.pump();
    expect(player.position, const Duration(seconds: 16));
    await finish(tester);
  });

  testWidgets('not draggable: no pan callback', (tester) async {
    await _pump(
      tester,
      session,
      AudioWaveformBars(track: _track(), draggable: false),
    );
    expect(_dragStrips(), findsNothing);
    await finish(tester);
  });

  testWidgets('the row and the bar show one playback', (tester) async {
    await _pump(
      tester,
      session,
      funi.Column(
        children: [
          AudioTrackRow(track: _track()),
          const AudioPlayerBar(),
        ],
      ),
    );
    // The bar is empty before a play.
    expect(find.byTooltip('Play Morning walk'), findsOneWidget);

    await tester.tap(find.byTooltip('Play Morning walk'));
    await _settle(tester);
    expect(find.byTooltip('Pause Morning walk'), findsNWidgets(2));

    // Pause from the bar.
    await tester.tap(find.byTooltip('Pause Morning walk').last);
    await _settle(tester);
    expect(find.byTooltip('Play Morning walk'), findsNWidgets(2));
    expect(session.playerOf('walk')!.state, AudioPlaybackState.paused);
    expect(backend.channels, hasLength(1));
    await finish(tester);
  });

  testWidgets('starting a second row pauses the first', (tester) async {
    await _pump(
      tester,
      session,
      funi.Column(
        children: [
          AudioTrackRow(track: _track()),
          AudioTrackRow(
            track: _track(id: 'rain', title: 'Rain'),
          ),
        ],
      ),
    );
    await tester.tap(find.byTooltip('Play Morning walk'));
    await _settle(tester);
    await tester.tap(find.byTooltip('Play Rain'));
    await _settle(tester);
    expect(find.byTooltip('Play Morning walk'), findsOneWidget);
    expect(find.byTooltip('Pause Rain'), findsOneWidget);
    expect(session.playerOf('walk')!.state, AudioPlaybackState.paused);
    expect(session.playerOf('rain')!.state, AudioPlaybackState.playing);
    await finish(tester);
  });

  testWidgets('the title of the row: a target 32 high above the strip', (
    tester,
  ) async {
    await _pump(tester, session, AudioTrackRow(track: _track(), onTap: () {}));
    final ink = tester.getRect(
      find.ancestor(of: find.text('Morning walk'), matching: _inkWells),
    );
    final strip = tester.getRect(_strip);
    expect(ink.height, greaterThanOrEqualTo(32));
    // Right above the strip, not over it.
    expect(ink.bottom, lessThanOrEqualTo(strip.top));
    // The row: 4 high more than the 20 of the title, the 4 between and
    // the 32 of the strip (no room for 32 above the strip otherwise).
    expect(ink.top, 0);
    expect(strip.bottom, 64);
    await finish(tester);
  });

  testWidgets('the title of the bar: a target 32 high, the bar 64', (
    tester,
  ) async {
    await _pump(tester, session, AudioPlayerBar(onOpen: (_) {}));
    unawaited(session.player(_track()).play());
    await _settle(tester);
    final ink = tester.getRect(
      find.ancestor(of: find.text('Morning walk'), matching: _inkWells),
    );
    expect(ink.height, greaterThanOrEqualTo(32));
    expect(tester.getSize(find.bySemanticsLabel(RegExp('^Seek'))).height, 24);
    expect(
      tester
          .getSize(
            find
                .ancestor(of: find.text('Morning walk'), matching: _materials)
                .first,
          )
          .height,
      64,
    );
    await finish(tester);
  });

  testWidgets('the card: title, times and a draggable strip', (tester) async {
    await _pump(tester, session, AudioTrackCard(track: _track()));
    expect(find.text('Morning walk'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('0:30'), findsOneWidget);
    expect(_dragStrips(), findsOneWidget);
    expect(_bars(_dragStrips()), findsNWidgets(120));
    await finish(tester);
  });
}
