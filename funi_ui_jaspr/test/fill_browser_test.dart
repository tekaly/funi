// Flutter's widths in a real page (`dart test -p chrome`), the numbers of
// funi_ui_flutter's fill_test (the same scenario): a stretched column
// takes the whole width it is allowed, a box around one too (max-width
// content in a center, a padding in an align); a column that does not
// stretch is as wide as its children; one line of text is cut at the width
// of its column.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

const _ids = ['a', 'b', 'c', 'box', 'plain'];

/// The color of the box [id]: found by it in the page.
funi.Color _color(String id) => funi.Color(0xFF0000B1 + _ids.indexOf(id));

const _line = 'A line of text far too long for its narrow column';

funi.Widget _app() => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      funi.SizedBox(
        width: 600,
        height: 60,
        child: funi.Center(
          child: funi.Container(
            color: _color('box'),
            constraints: const funi.BoxConstraints(maxWidth: 400),
            padding: const funi.EdgeInsets.all(10),
            child: funi.Column(
              mainAxisSize: funi.MainAxisSize.min,
              crossAxisAlignment: funi.CrossAxisAlignment.stretch,
              children: [funi.Container(height: 20, color: _color('a'))],
            ),
          ),
        ),
      ),
      funi.SizedBox(
        width: 600,
        height: 40,
        child: funi.Align(
          alignment: funi.Alignment.centerLeft,
          child: funi.Padding(
            padding: const funi.EdgeInsets.all(5),
            child: funi.Column(
              mainAxisSize: funi.MainAxisSize.min,
              crossAxisAlignment: funi.CrossAxisAlignment.stretch,
              children: [funi.Container(height: 20, color: _color('b'))],
            ),
          ),
        ),
      ),
      funi.SizedBox(
        width: 600,
        height: 40,
        child: funi.Center(
          child: funi.Container(
            color: _color('plain'),
            constraints: const funi.BoxConstraints(maxWidth: 400),
            child: funi.Column(
              mainAxisSize: funi.MainAxisSize.min,
              crossAxisAlignment: funi.CrossAxisAlignment.start,
              children: [
                funi.Container(width: 50, height: 20, color: _color('c')),
              ],
            ),
          ),
        ),
      ),
      const funi.SizedBox(
        width: 200,
        child: funi.Column(
          crossAxisAlignment: funi.CrossAxisAlignment.start,
          children: [
            funi.Text(_line, maxLines: 1, overflow: funi.TextOverflow.ellipsis),
          ],
        ),
      ),
    ],
  ),
);

web.Element _byColor(String id) {
  final hex = (_color(id).toARGB32() & 0xffffff).toRadixString(16);
  return web.document.querySelector('[style*="#${hex.padLeft(6, '0')}"]')!;
}

void main() {
  testClient('stretched columns fill, plain ones fit, one line is cut', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final origin = web.document
        .querySelector('.funi-app')!
        .getBoundingClientRect();
    double round(num value) => (value * 10).round() / 10;
    List<double> rect(String id) {
      final rect = _byColor(id).getBoundingClientRect();
      return [
        round(rect.left - origin.left),
        round(rect.top - origin.top),
        round(rect.width),
        round(rect.height),
      ];
    }

    expect(
      {for (final id in _ids) id: rect(id)},
      {
        'box': [100.0, 10, 400, 40],
        'a': [110.0, 20, 380, 20],
        'b': [5.0, 70, 590, 20],
        'plain': [275.0, 110, 50, 20],
        'c': [275.0, 110, 50, 20],
      },
    );
    final text = web.document.querySelector('.funi-text')! as web.HTMLElement;
    expect(text.textContent, _line);
    expect(text.getBoundingClientRect().width, 200);
    expect(text.scrollWidth, greaterThan(200));
  });
}
