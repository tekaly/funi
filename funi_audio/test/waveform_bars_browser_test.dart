// The waveform bars in a real page: a drag follows the pointer and seeks
// where it ends, the click html sends after it is no tap
// (`dart test -p chrome`).
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:funi_audio/funi_audio.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

final _track = AudioTrack(
  id: 'walk',
  source: AudioSource.url(Uri.parse('https://example.com/walk.mp3')),
  title: 'Morning walk',
  duration: const Duration(seconds: 30),
);

const _width = 300.0;

void _pointer(web.Element target, String type, num x, num y) {
  // A map: the typed init of package:web takes whole coordinates only.
  target.dispatchEvent(
    web.PointerEvent(
      type,
      {
            'bubbles': true,
            'cancelable': true,
            'pointerId': 1,
            'pointerType': 'mouse',
            'isPrimary': true,
            'button': type == 'pointermove' ? -1 : 0,
            'buttons': type == 'pointerup' || type == 'pointercancel' ? 0 : 1,
            'clientX': x,
            'clientY': y,
          }.jsify()!
          as web.PointerEventInit,
    ),
  );
}

/// The strip of the page.
web.Element get _strip => web.document.querySelector('[role="img"]')!;

/// The box taking the drag (the strip when it is not draggable).
web.Element get _pan => _strip.closest('.funi-pan') ?? _strip;

/// A click on the element under the point (a bar, or the space around it),
/// as the browser sends it.
void _click(num x, num y) {
  web.document
      .elementFromPoint(x.toDouble(), y.toDouble())!
      .dispatchEvent(
        web.MouseEvent('click', web.MouseEventInit(bubbles: true)),
      );
}

/// The bars of the strip.
List<web.HTMLElement> get _bars => [
  for (final element in _strip.querySelectorAll('.funi-sized').toList())
    if ((element as web.HTMLElement).style.backgroundColor.isNotEmpty &&
        element.style.height.isNotEmpty)
      element,
];

/// How the page writes the primary color of the theme of the app.
String get _primary {
  final primary = funi.ThemeData().colorScheme.primary;
  final probe = web.document.createElement('div') as web.HTMLElement;
  probe.style.backgroundColor =
      '#${(primary.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
  return probe.style.backgroundColor;
}

int get _played =>
    _bars.where((bar) => bar.style.backgroundColor == _primary).length;

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

extension on web.NodeList {
  List<web.Node> toList() => [for (var i = 0; i < length; i++) item(i)!];
}

void main() {
  late AudioSession session;
  late AudioTrackPlayer player;
  setUp(() {
    session = AudioSession(backend: MemoryAudioBackend());
    addTearDown(session.dispose);
    player = session.player(_track);
  });

  void pump(ClientTester tester, {bool draggable = true}) {
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: AudioScope(
            session: session,
            child: funi.Align(
              alignment: funi.Alignment.topLeft,
              child: funi.SizedBox(
                width: _width,
                child: AudioWaveformBars(track: _track, draggable: draggable),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testClient('a drag seeks where it ends, not at the start of the bar', (
    tester,
  ) async {
    pump(tester);
    await _settle();
    expect(_bars, hasLength(64));
    expect(_played, 0);
    final rect = _pan.getBoundingClientRect();
    expect(rect.width, _width);
    final y = rect.top + 10;

    _pointer(_pan, 'pointerdown', rect.left + 30, y);
    _pointer(_pan, 'pointermove', rect.left + 90, y);
    _pointer(_pan, 'pointermove', rect.left + 155, y);
    await _settle();
    // The bars follow the pointer, the sound does not move yet.
    expect(_played, 33);
    expect(player.position, Duration.zero);

    _pointer(_pan, 'pointerup', rect.left + 155, y);
    // The click html sends after the pointer up, on the bar under it.
    _click(rect.left + 155, y);
    await _settle();
    // 155 of 300 is 15.5 s; the start of the bar would be 15.47 s.
    expect(player.position, const Duration(milliseconds: 15500));
    expect(_played, 33);

    // The guard is gone once the click is past: a tap seeks again.
    _click(rect.left + 2, y);
    await _settle();
    expect(player.position, Duration.zero);
  });

  testClient('a drag ending at the middle: 15 s, half of the bars', (
    tester,
  ) async {
    pump(tester);
    await _settle();
    final rect = _pan.getBoundingClientRect();
    final y = rect.top + 10;
    _pointer(_pan, 'pointerdown', rect.left + 30, y);
    _pointer(_pan, 'pointermove', rect.left + 150, y);
    await _settle();
    expect(_played, 32);
    expect(player.position, Duration.zero);
    _pointer(_pan, 'pointerup', rect.left + 150, y);
    _click(rect.left + 150, y);
    await _settle();
    expect(player.position, const Duration(seconds: 15));
    expect(_played, 32);
  });

  testClient('a cancelled drag seeks nothing', (tester) async {
    pump(tester);
    await _settle();
    final rect = _pan.getBoundingClientRect();
    final y = rect.top + 10;
    _pointer(_pan, 'pointerdown', rect.left + 30, y);
    _pointer(_pan, 'pointermove', rect.left + 150, y);
    await _settle();
    expect(_played, 32);
    _pointer(_pan, 'pointercancel', rect.left + 150, y);
    // A click right after is not a tap either.
    _click(rect.left + 150, y);
    await _settle();
    expect(player.position, Duration.zero);
    expect(_played, 0);

    _click(rect.left + 150, y);
    await _settle();
    expect(player.position, greaterThan(Duration.zero));
  });

  testClient('each bar: its tap box the height of the strip, the bar in its '
      'middle, the gap beside it', (tester) async {
    pump(tester, draggable: false);
    await _settle();
    final strip = _strip.getBoundingClientRect();
    expect(strip.height, closeTo(32, 0.05));
    final bar = _bars[40];
    final box = bar.parentElement!.getBoundingClientRect();
    final rect = bar.getBoundingClientRect();
    expect(box.top, closeTo(strip.top, 0.05));
    expect(box.height, closeTo(32, 0.05));
    // No waveform: the minimum, 6% of the strip.
    expect(rect.height, closeTo(1.92, 0.05));
    expect(rect.top - box.top, closeTo(box.bottom - rect.bottom, 0.05));
    expect(box.width - rect.width, closeTo(1, 0.05));
    expect(rect.left - box.left, closeTo(0.5, 0.05));

    // A click at the top of the box, far above the bar: a tap on it.
    _click(box.left + box.width / 2, box.top + 1);
    await _settle();
    expect(player.position, const Duration(microseconds: 40 * 30000000 ~/ 64));
  });

  testClient('not draggable: no funi-pan class, a tap still seeks', (
    tester,
  ) async {
    pump(tester, draggable: false);
    await _settle();
    expect(web.document.querySelector('.funi-pan'), isNull);
    final rect = _strip.getBoundingClientRect();
    _click(rect.left + 155, rect.top + 10);
    await _settle();
    // The start of the bar under the tap: 33 of 64.
    expect(player.position, const Duration(microseconds: 33 * 30000000 ~/ 64));
    expect(_played, 33);
  });
}
