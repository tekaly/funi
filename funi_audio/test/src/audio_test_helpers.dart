// What the widget tests share: tracks, waveforms, the pump under an
// [AudioScope] and finders of the html the jaspr renderer writes.
import 'dart:typed_data';

import 'package:funi_audio/funi_audio.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent, Element;
import 'package:jaspr_test/jaspr_test.dart';

const seconds30 = Duration(seconds: 30);

/// A track of 30 seconds by default, `walk` "Morning walk".
AudioTrack testTrack({
  String id = 'walk',
  AudioWaveform? waveform,
  Duration? duration = seconds30,
  String title = 'Morning walk',
  String? artist,
  String? artworkUrl,
}) => AudioTrack(
  id: id,
  source: AudioSource.url(Uri.parse('https://example.com/$id.mp3')),
  title: title,
  artist: artist,
  artworkUrl: artworkUrl,
  duration: duration,
  waveform: waveform,
);

/// A waveform of 30 seconds, one block a second: [peaks] by block, the
/// others silent.
AudioWaveform testWaveform(Map<int, double> peaks) {
  const blocks = 30;
  final maxs = Float32List(blocks);
  final mins = Float32List(blocks);
  peaks.forEach((block, peak) {
    maxs[block] = peak;
    mins[block] = -peak;
  });
  return AudioWaveform(
    sampleRate: 1000,
    channels: 1,
    frames: blocks * 1000,
    blockFrames: 1000,
    mins: [mins],
    maxs: [maxs],
    rmss: [Float32List(blocks)],
  );
}

/// The opaque [color] as the renderer writes it.
String hexOf(funi.Color color) =>
    '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';

DomComponent domOf(Element element) => element.component as DomComponent;

/// Pumps [child] under an [AudioScope] of [session].
void pumpUnderScope(
  ComponentTester tester,
  AudioSession session,
  funi.Widget child,
) {
  tester.pumpComponent(
    funiUiJaspr.component(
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

/// Lets a play started by a press reach the backend.
Future<void> settle(ComponentTester tester) async {
  await tester.pump();
  await Future<void>.delayed(Duration.zero);
  await tester.pump();
}

/// The roles of the theme of the app.
final testScheme = funi.ThemeData().colorScheme;

/// The icon buttons, in the order of the page.
List<DomComponent> buttons() => [
  for (final element
      in find
          .byComponentPredicate(
            (component) =>
                component is DomComponent &&
                (component.classes ?? '').contains('funi-icon-button'),
          )
          .evaluate())
    domOf(element),
];

/// The only button, null without one.
DomComponent? playButton() {
  final all = buttons();
  return all.isEmpty ? null : all.single;
}

/// Presses [button], the only one by default.
Future<void> press(ComponentTester tester, [DomComponent? button]) {
  button ??= playButton();
  return tester.click(find.byComponentPredicate((c) => c == button));
}

/// The strips of bars (the waveforms), in the order of the page.
final strips = find.byComponentPredicate(
  (component) =>
      component is DomComponent && component.attributes?['role'] == 'img',
);

/// The bars of the strip number [strip]: their `background-color` and
/// `height`.
List<Map<String, String>> barsOf({int strip = 0}) {
  final found = strips.evaluate().toList();
  final target = found[strip].component;
  return [
    for (final element
        in find
            .descendant(
              of: find.byComponentPredicate((c) => c == target),
              matching: find.byComponentPredicate(
                (component) =>
                    component is DomComponent &&
                    (component.styles?.properties.containsKey('height') ??
                        false) &&
                    (component.styles?.properties.containsKey(
                          'background-color',
                        ) ??
                        false),
              ),
            )
            .evaluate())
      domOf(element).styles!.properties,
  ];
}

/// What has the css class [name].
Finder withClass(String name) => find.byComponentPredicate(
  (component) =>
      component is DomComponent &&
      (component.classes ?? '').split(' ').contains(name),
);

/// The cells of the strip, the ones taking a tap: the first element in each
/// bar's `Expanded`.
List<Element> cellsOf({int strip = 0}) {
  final target = strips.evaluate().toList()[strip].component;
  return [
    for (final expanded
        in find
            .descendant(
              of: find.byComponentPredicate((c) => c == target),
              matching: withClass('funi-expanded'),
            )
            .evaluate())
      _firstChild(expanded),
  ];
}

Element _firstChild(Element parent) {
  late Element first;
  parent.visitChildren((child) => first = child);
  return first;
}
