// The demo on the jaspr renderer on the VM, on the memory backend: the
// feed, a track page, the bar, the switch.
@TestOn('vm')
library;

import 'dart:async';

import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_audio_demo/funi_audio_demo.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

/// The memory backend knowing the duration of each demo track.
MemoryAudioBackend _backend() => MemoryAudioBackend(
  durations: {
    for (final track in demoTracks) track.source: track.waveform!.duration,
  },
);

/// The play and pause buttons, by their label, in the order of the page.
List<String> _labels() => [
  for (final element
      in find
          .byComponentPredicate(
            (component) =>
                component is DomComponent &&
                (component.classes ?? '').contains('funi-icon-button'),
          )
          .evaluate())
    ?(element.component as DomComponent).attributes?['aria-label'],
].where((label) => label.startsWith(RegExp('Play|Pause'))).toList();

/// The button labelled [label].
Finder _button(String label) => find.byComponentPredicate(
  (component) =>
      component is DomComponent &&
      (component.classes ?? '').contains('funi-icon-button') &&
      component.attributes?['aria-label'] == label,
);

/// The tappable box around the text [text].
Finder _inkOf(String text) => find
    .ancestor(
      of: find.text(text),
      matching: find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            (component.classes ?? '').split(' ').contains('funi-ink'),
      ),
    )
    .first;

/// Lets a play started by a press reach the backend.
Future<void> _settle(ComponentTester tester) async {
  await tester.pump();
  await Future<void>.delayed(Duration.zero);
  await tester.pump();
}

/// Moves the clock of the backend by [elapsed] and waits for the position
/// to be notified (every 250 ms).
Future<void> _advance(
  ComponentTester tester,
  MemoryAudioBackend backend,
  Duration elapsed,
) async {
  backend.advance(elapsed);
  await Future<void>.delayed(const Duration(milliseconds: 300));
  await tester.pump();
}

void main() {
  late MemoryAudioBackend backend;
  setUp(() => backend = _backend());

  Future<void> pumpApp(ComponentTester tester, {String path = '/'}) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        AudioDemoApp(backend: backend),
        location: Uri.parse(path),
        urlStrategy: FuniUrlStrategy.path,
      ),
    );
    await tester.pump();
  }

  test('four tracks, with a preview each', () {
    expect(demoTracks.map((track) => track.id), [
      'short_song_5s',
      'example1_8s',
      'free_test_data_15s',
      'soundhelix_song_30s',
    ]);
    for (final track in demoTracks) {
      expect(track.waveform, isNotNull);
      expect(track.waveform!.duration, greaterThan(Duration.zero));
    }
  });

  testComponents('the feed: four rows, a tap opens the track page', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(_labels(), [
      'Play Short song',
      'Play Example 1',
      'Play Free test data',
      'Play SoundHelix song',
    ]);
    expect(find.text('Pause the others'), findsOneComponent);
    // Nothing played: no bar, no channel.
    expect(backend.channels, isEmpty);

    await tester.click(_inkOf('Free test data'));
    await tester.pump();
    // The track page: the card alone.
    expect(_labels(), ['Play Free test data']);
    expect(find.text('Free test data'), findsOneComponent);
    expect(find.text('Pause the others'), findsNothing);
  });

  testComponents('a track page opened at its url', (tester) async {
    await pumpApp(tester, path: '/t/example1_8s');
    expect(_labels(), ['Play Example 1']);
    // An unknown track opens the feed.
    await pumpApp(tester, path: '/t/nope');
    expect(_labels(), hasLength(4));
  });

  testComponents('playback goes on across pages', (tester) async {
    await pumpApp(tester);
    await tester.click(_button('Play Short song'));
    await _settle(tester);
    expect(_labels().first, 'Pause Short song');
    // The row, then the bar below it.
    expect(_labels(), hasLength(5));
    await _advance(tester, backend, const Duration(seconds: 2));
    expect(find.text('0:02 / 0:05'), findsOneComponent);

    await tester.click(_inkOf('Short song').first);
    await tester.pump();
    // The card and the bar say Pause, the position moves on.
    expect(_labels(), ['Pause Short song', 'Pause Short song']);
    expect(find.text('0:02'), findsNComponents(2));
    await _advance(tester, backend, const Duration(seconds: 1));
    expect(find.text('0:03'), findsNComponents(2));
    // One channel, still playing.
    expect(backend.channels, hasLength(1));
    expect(backend.channels.single.playing, isTrue);

    // Pause from the card: the bar follows.
    await tester.click(_button('Pause Short song').first);
    await _settle(tester);
    expect(_labels(), ['Play Short song', 'Play Short song']);
  });

  testComponents('the bar opens the track page of the track playing', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.click(_button('Play Example 1'));
    await _settle(tester);
    // Another track page: the bar still shows the track playing.
    await tester.click(_inkOf('Short song').first);
    await tester.pump();
    expect(_labels(), ['Play Short song', 'Pause Example 1']);
    // A tap on the title of the bar opens the page of its track.
    await tester.click(_inkOf('Example 1'));
    await tester.pump();
    expect(_labels(), ['Pause Example 1', 'Pause Example 1']);
    expect(find.text('Short song'), findsNothing);
  });

  testComponents('the switch: on, a second track pauses the first', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.click(_button('Play Short song'));
    await _settle(tester);
    await tester.click(_button('Play Example 1'));
    await _settle(tester);
    expect(backend.channels.where((channel) => channel.playing), hasLength(1));
    expect(_labels().take(2), ['Play Short song', 'Pause Example 1']);
  });

  testComponents('the switch: off, two tracks play', (tester) async {
    await pumpApp(tester);
    await tester.click(_inkOf('Pause the others'));
    await tester.pump();
    await tester.click(_button('Play Short song'));
    await _settle(tester);
    await tester.click(_button('Play Example 1'));
    await _settle(tester);
    expect(backend.channels.where((channel) => channel.playing), hasLength(2));
    expect(_labels().take(2), ['Pause Short song', 'Pause Example 1']);
  });
}
