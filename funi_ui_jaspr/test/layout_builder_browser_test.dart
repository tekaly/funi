// The LayoutBuilder in a real page (`dart test -p chrome`): the widths
// funi_ui_flutter's test expects (funi_ui_flutter_test.dart, the same
// scenario), there before the first paint, followed when the box resizes;
// never a height.
@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// What a LayoutBuilder gets: its max width (rounded, `inf` when infinite)
/// and whether its height is bounded.
funi.Widget _probe(String label) => funi.LayoutBuilder(
  builder: (context, constraints) => funi.Text(
    '$label '
    '${constraints.hasBoundedWidth ? constraints.maxWidth.round() : 'inf'} '
    '${constraints.hasBoundedHeight ? 'bounded' : 'free'}',
    // Small: Flutter's text without a Scaffold is 48px.
    style: const funi.TextStyle(fontSize: 8),
  ),
);

/// The probes in a column 400 wide.
const _scenario = funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      funi.SizedBox(
        width: 400,
        child: funi.Column(
          children: [
            _Probe('column'),
            funi.Padding(
              padding: funi.EdgeInsets.symmetric(horizontal: 16),
              child: _Probe('padding'),
            ),
            funi.Row(
              children: [
                funi.SizedBox(width: 100),
                funi.Expanded(child: _Probe('expanded')),
              ],
            ),
            funi.Row(children: [_Probe('row')]),
            funi.Center(child: _Probe('center')),
            funi.Align(
              alignment: funi.Alignment.centerRight,
              child: _Probe('align'),
            ),
          ],
        ),
      ),
    ],
  ),
);

/// [_probe] as a const widget, for [_scenario].
class _Probe extends funi.StatelessWidget {
  const _Probe(this.label);

  final String label;

  @override
  funi.Widget build(funi.BuildContext context) => _probe(label);
}

/// The texts of the LayoutBuilders of the page.
List<String> _texts() => [
  for (final node in web.document.querySelectorAll('.funi-layout').toList())
    (node! as web.Element).textContent ?? '',
];

/// The next animation frame: what the browser paints first.
Future<void> _nextFrame() {
  final completer = Completer<void>();
  web.window.requestAnimationFrame(((JSNumber _) => completer.complete()).toJS);
  return completer.future;
}

extension on web.NodeList {
  List<web.Node?> toList() => [for (var i = 0; i < length; i++) item(i)];
}

void main() {
  testClient('the widths of Flutter, before the first paint', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_scenario));
    await _nextFrame();
    expect(_texts(), [
      'column 400 free',
      'padding 368 free',
      'expanded 300 free',
      'row inf free',
      'center 400 free',
      'align 400 free',
    ]);
  });

  testClient('built again when its box resizes', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [funi.SizedBox(width: 300, child: _probe('box'))],
          ),
        ),
      ),
    );
    await _nextFrame();
    expect(_texts(), ['box 300 free']);
    final box =
        web.document.querySelector('.funi-layout')!.parentElement!
            as web.HTMLElement;
    box.style.width = '500px';
    await _nextFrame();
    await _nextFrame();
    expect(_texts(), ['box 500 free']);
  });

  testClient('a width following what is built settles', (tester) async {
    var builds = 0;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Center(
            child: funi.Column(
              mainAxisSize: funi.MainAxisSize.min,
              children: [
                funi.LayoutBuilder(
                  builder: (context, constraints) {
                    builds++;
                    // Little room: a wide child, much room: a narrow one.
                    // The column (in a center) is as wide as that child:
                    // each layout gives the other's width.
                    return funi.SizedBox(
                      width: constraints.maxWidth < 300 ? 400 : 200,
                      height: 10,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await _nextFrame();
    }
    // Without the stop, the builds go on at each frame.
    final settled = builds;
    for (var i = 0; i < 10; i++) {
      await _nextFrame();
    }
    expect(builds, settled);
    expect(builds, lessThan(6));
  });

  testClient('never a height, even in a Scaffold body', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(home: funi.Scaffold(body: _probe('body'))),
      ),
    );
    await _nextFrame();
    final width = web.document
        .querySelector('.funi-layout')!
        .getBoundingClientRect()
        .width
        .round();
    expect(_texts(), ['body $width free']);
  });
}
