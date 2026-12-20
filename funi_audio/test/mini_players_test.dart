// The mini players (row, card, bar) drawn by the jaspr renderer on the VM,
// on the memory backend.
@TestOn('vm')
library;

import 'dart:async';

import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

import 'src/audio_test_helpers.dart';

/// The labels of the buttons, in the order of the page.
List<String?> _labels() => [
  for (final button in buttons()) button.attributes?['aria-label'],
];

/// The tappable box around the text [text].
Finder _inkOf(String text) =>
    find.ancestor(of: find.text(text), matching: withClass('funi-ink'));

/// The box around the text [text] padding it to a target 32 high (a line
/// of 20).
Finder _paddedOf(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byComponentPredicate(
    (component) =>
        component is DomComponent &&
        component.styles?.properties['padding'] == '6px 0px 6px 0px',
  ),
);

/// Expects [artwork], the only one, 96 wide and high, in a box clipping
/// its corners at 8.
void _expectArtworkBox(Finder artwork) {
  final styles = domOf(artwork.evaluate().single).styles!.properties;
  expect(styles['width'], '96px');
  expect(styles['height'], '96px');
  final clip = find.ancestor(of: artwork, matching: withClass('funi-clip'));
  expect(clip, findsOneComponent);
  expect(
    domOf(clip.evaluate().single).styles?.properties['border-radius'],
    '8px',
  );
}

/// The `min-width` and `min-height` of each button, in the order of the
/// page.
List<(String?, String?)> _buttonSizes() => [
  for (final button in buttons())
    (
      button.styles?.properties['min-width'],
      button.styles?.properties['min-height'],
    ),
];

void main() {
  late MemoryAudioBackend backend;
  late AudioSession session;
  setUp(() {
    backend = MemoryAudioBackend();
    session = AudioSession(backend: backend);
    addTearDown(session.dispose);
  });

  group('AudioTrackRow', () {
    testComponents('the row: title and artist, a tap opens', (tester) async {
      var taps = 0;
      pumpUnderScope(
        tester,
        session,
        AudioTrackRow(
          track: testTrack(
            artist: 'Some Artist',
            waveform: testWaveform({0: 0.5}),
          ),
          onTap: () => taps++,
        ),
      );
      await tester.pump();
      expect(find.text('Morning walk · Some Artist'), findsOneComponent);
      expect(_labels(), ['Play Morning walk']);
      expect(find.text('0:00 / 0:30'), findsOneComponent);
      // 64 bars, 32 high for the loudest.
      final bars = barsOf();
      expect(bars, hasLength(64));
      expect(bars[0]['height'], '32px');
      // A feed scrolls under a finger: the strip takes no drag.
      expect(withClass('funi-pan'), findsNothing);

      // The target of the tap: the title and its padding, 32 high.
      expect(
        find.descendant(
          of: _inkOf('Morning walk · Some Artist'),
          matching: _paddedOf('Morning walk · Some Artist'),
        ),
        findsOneComponent,
      );

      expect(taps, 0);
      await tester.click(_inkOf('Morning walk · Some Artist'));
      await tester.pump();
      expect(taps, 1);
      // Nothing played.
      expect(session.playerOf('walk')!.state, AudioPlaybackState.idle);
    });

    testComponents("a press on the row's button plays, opens nothing", (
      tester,
    ) async {
      var taps = 0;
      pumpUnderScope(
        tester,
        session,
        AudioTrackRow(track: testTrack(), onTap: () => taps++),
      );
      await tester.pump();
      await press(tester);
      await settle(tester);
      expect(session.playerOf('walk')!.state, AudioPlaybackState.playing);
      expect(taps, 0);
    });

    testComponents('without an artist: the title alone', (tester) async {
      pumpUnderScope(tester, session, AudioTrackRow(track: testTrack()));
      await tester.pump();
      expect(find.text('Morning walk'), findsOneComponent);
    });

    testComponents('without onTap: no ink, the same padding', (tester) async {
      pumpUnderScope(tester, session, AudioTrackRow(track: testTrack()));
      await tester.pump();
      expect(_inkOf('Morning walk'), findsNothing);
      expect(withClass('funi-ink'), findsNothing);
      expect(_paddedOf('Morning walk'), findsOneComponent);
    });

    // Two views hold two tracks of one id: the first given keeps its
    // title, the other fills what is missing (artist, waveform); every
    // view draws the player's track, whatever the order of the views.
    for (final rowFirst in [true, false]) {
      testComponents('two tracks of one id: the views agree, '
          '${rowFirst ? 'row first' : 'card first'}', (tester) async {
        final stale = testTrack(title: 'Old title');
        final other = testTrack(
          title: 'Morning walk',
          artist: 'Some Artist',
          waveform: testWaveform({0: 0.5}),
        );
        final row = AudioTrackRow(track: stale);
        final card = AudioTrackCard(track: other);
        pumpUnderScope(
          tester,
          session,
          funi.Column(children: rowFirst ? [row, card] : [card, row]),
        );
        await settle(tester);
        final title = rowFirst ? 'Old title' : 'Morning walk';
        expect(session.playerOf('walk')!.track.title, title);
        // The artist and the waveform are filled in, in both views.
        expect(find.text('$title · Some Artist'), findsOneComponent);
        expect(find.text(title), findsOneComponent);
        expect(find.text('Some Artist'), findsOneComponent);
        final rowStrip = rowFirst ? 0 : 1;
        final bars = barsOf(strip: rowStrip);
        expect(bars, hasLength(64));
        expect(bars[0]['height'], '32px');
        // A silent bar keeps its minimum.
        expect(bars[63]['height'], '1.92px');
      });
    }
  });

  group('AudioTrackCard', () {
    testComponents('the card: no artwork, a placeholder; position and '
        'duration', (tester) async {
      pumpUnderScope(
        tester,
        session,
        AudioTrackCard(
          track: testTrack(
            artist: 'Some Artist',
            waveform: testWaveform({0: 0.5}),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Morning walk'), findsOneComponent);
      expect(find.text('Some Artist'), findsOneComponent);
      expect(_labels(), ['Play Morning walk']);
      // The placeholder, no image.
      expect(
        find.byComponentPredicate(
          (component) => component is DomComponent && component.tag == 'img',
        ),
        findsNothing,
      );
      final placeholder = find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            component.styles?.properties['background-color'] ==
                hexOf(testScheme.surfaceContainerHighest),
      );
      expect(placeholder, findsOneComponent);
      _expectArtworkBox(placeholder);
      // Position left, duration right.
      expect(find.text('0:00'), findsOneComponent);
      expect(find.text('0:30'), findsOneComponent);
      // 120 bars, 64 high for the loudest.
      final bars = barsOf();
      expect(bars, hasLength(120));
      expect(bars[0]['height'], '64px');
      // Taller than a row: a drag seeks.
      expect(withClass('funi-pan'), findsOneComponent);

      await session.player(testTrack()).seek(const Duration(seconds: 12));
      await tester.pump();
      expect(find.text('0:12'), findsOneComponent);
      expect(find.text('0:30'), findsOneComponent);
    });

    testComponents('with an artwork: the image', (tester) async {
      pumpUnderScope(
        tester,
        session,
        AudioTrackCard(
          track: testTrack(artworkUrl: 'https://example.com/cover.jpg'),
        ),
      );
      await tester.pump();
      final image = find.byComponentPredicate(
        (component) => component is DomComponent && component.tag == 'img',
      );
      final images = image.evaluate();
      expect(images, hasLength(1));
      expect(
        domOf(images.single).attributes?['src'],
        'https://example.com/cover.jpg',
      );
      _expectArtworkBox(image);
    });

    testComponents('the button sizes: the row 40, the card 56, the bar 40', (
      tester,
    ) async {
      pumpUnderScope(
        tester,
        session,
        funi.Column(
          children: [
            AudioTrackRow(track: testTrack()),
            AudioTrackCard(track: testTrack()),
            const AudioPlayerBar(),
          ],
        ),
      );
      unawaited(session.player(testTrack()).play());
      await settle(tester);
      expect(_buttonSizes(), [
        ('40px', '40px'),
        ('56px', '56px'),
        ('40px', '40px'),
      ]);
    });
  });

  group('AudioPlayerBar', () {
    testComponents('the bar: nothing, then the track started; a tap on its '
        'title opens it', (tester) async {
      final opened = <String>[];
      pumpUnderScope(
        tester,
        session,
        AudioPlayerBar(onOpen: (track) => opened.add(track.id)),
      );
      await tester.pump();
      expect(buttons(), isEmpty);
      expect(strips, findsNothing);

      final track = testTrack(waveform: testWaveform({0: 0.5}));
      unawaited(session.player(track).play());
      await settle(tester);
      expect(_labels(), ['Pause Morning walk']);
      expect(find.text('Morning walk'), findsOneComponent);
      // The position alone.
      expect(find.text('0:00'), findsOneComponent);
      expect(find.text('0:00 / 0:30'), findsNothing);
      // 48 bars, 24 high for the loudest.
      final bars = barsOf();
      expect(bars, hasLength(48));
      expect(bars[0]['height'], '24px');
      expect(withClass('funi-pan'), findsOneComponent);

      // The target of the tap: the title and its padding, 32 high.
      expect(
        find.descendant(
          of: _inkOf('Morning walk'),
          matching: _paddedOf('Morning walk'),
        ),
        findsOneComponent,
      );

      expect(opened, isEmpty);
      await tester.click(_inkOf('Morning walk'));
      await tester.pump();
      expect(opened, ['walk']);
    });

    testComponents('without onOpen: no ink on the title, the same padding', (
      tester,
    ) async {
      pumpUnderScope(tester, session, const AudioPlayerBar());
      unawaited(session.player(testTrack()).play());
      await settle(tester);
      expect(find.text('Morning walk'), findsOneComponent);
      expect(_inkOf('Morning walk'), findsNothing);
      expect(withClass('funi-ink'), findsNothing);
      expect(_paddedOf('Morning walk'), findsOneComponent);
    });

    testComponents('the bar follows the track started last', (tester) async {
      pumpUnderScope(tester, session, const AudioPlayerBar());
      await tester.pump();
      unawaited(session.player(testTrack()).play());
      await settle(tester);
      expect(find.text('Morning walk'), findsOneComponent);
      unawaited(session.player(testTrack(id: 'rain', title: 'Rain')).play());
      await settle(tester);
      expect(find.text('Rain'), findsOneComponent);
      expect(find.text('Morning walk'), findsNothing);
      expect(_labels(), ['Pause Rain']);
    });
  });

  group('one session', () {
    testComponents('one playback: the row and the bar show the same state', (
      tester,
    ) async {
      pumpUnderScope(
        tester,
        session,
        funi.Column(
          children: [
            AudioTrackRow(track: testTrack()),
            const AudioPlayerBar(),
          ],
        ),
      );
      await tester.pump();
      // The bar is empty before a play.
      expect(_labels(), ['Play Morning walk']);

      await press(tester);
      await settle(tester);
      expect(_labels(), ['Pause Morning walk', 'Pause Morning walk']);

      // Pause from the bar.
      await press(tester, buttons()[1]);
      await settle(tester);
      expect(_labels(), ['Play Morning walk', 'Play Morning walk']);

      // Both rebuilt with new tracks of the same id: still one player.
      final player = session.playerOf('walk');
      pumpUnderScope(
        tester,
        session,
        funi.Column(
          children: [
            AudioTrackRow(track: testTrack()),
            const AudioPlayerBar(),
          ],
        ),
      );
      await settle(tester);
      expect(session.playerOf('walk'), same(player));
      expect(session.current.value, same(player));
      expect(_labels(), ['Play Morning walk', 'Play Morning walk']);
      await press(tester, buttons()[0]);
      await settle(tester);
      expect(_labels(), ['Pause Morning walk', 'Pause Morning walk']);
      expect(backend.channels, hasLength(1));
    });

    testComponents('exclusive in the views: starting a second row pauses the '
        'first', (tester) async {
      pumpUnderScope(
        tester,
        session,
        funi.Column(
          children: [
            AudioTrackRow(track: testTrack()),
            AudioTrackRow(
              track: testTrack(id: 'rain', title: 'Rain'),
            ),
          ],
        ),
      );
      await tester.pump();
      expect(_labels(), ['Play Morning walk', 'Play Rain']);

      await press(tester, buttons()[0]);
      await settle(tester);
      expect(_labels(), ['Pause Morning walk', 'Play Rain']);

      await press(tester, buttons()[1]);
      await settle(tester);
      expect(_labels(), ['Play Morning walk', 'Pause Rain']);
      expect(session.playerOf('walk')!.state, AudioPlaybackState.paused);
      expect(session.playerOf('rain')!.state, AudioPlaybackState.playing);
    });
  });
}
