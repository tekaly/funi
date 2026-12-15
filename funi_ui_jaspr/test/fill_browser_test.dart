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

const _builtIds = [
  'ba', 'bb', 'bc', 'bd', 'be', 'bf', 'bg', //
  'box1', 'box3', 'box4', 'box7',
];

funi.Color _builtColor(String id) =>
    funi.Color(0xFF00B100 + _builtIds.indexOf(id));

/// A widget whose build is a stretched column around a bar of [color]: what
/// an app writes (a form, a card), not a column given as a child.
class _Stretched extends funi.StatelessWidget {
  const _Stretched(this.color);

  final funi.Color color;

  @override
  funi.Widget build(funi.BuildContext context) => funi.Column(
    mainAxisSize: funi.MainAxisSize.min,
    crossAxisAlignment: funi.CrossAxisAlignment.stretch,
    children: [funi.Container(height: 20, color: color)],
  );
}

/// A widget whose build is a column as wide as its bar of [color].
class _Fitted extends funi.StatelessWidget {
  const _Fitted(this.color);

  final funi.Color color;

  @override
  funi.Widget build(funi.BuildContext context) => funi.Column(
    mainAxisSize: funi.MainAxisSize.min,
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [funi.Container(width: 50, height: 20, color: color)],
  );
}

funi.Widget _builtApp() => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      // A built stretched column in a box in a center.
      funi.SizedBox(
        width: 600,
        height: 60,
        child: funi.Center(
          child: funi.Container(
            color: _builtColor('box1'),
            constraints: const funi.BoxConstraints(maxWidth: 400),
            padding: const funi.EdgeInsets.all(10),
            child: _Stretched(_builtColor('ba')),
          ),
        ),
      ),
      // In a padding in an align.
      funi.SizedBox(
        width: 600,
        height: 40,
        child: funi.Align(
          alignment: funi.Alignment.centerLeft,
          child: funi.Padding(
            padding: const funi.EdgeInsets.all(5),
            child: _Stretched(_builtColor('bb')),
          ),
        ),
      ),
      // Two boxes around it.
      funi.SizedBox(
        width: 600,
        height: 60,
        child: funi.Center(
          child: funi.Container(
            color: _builtColor('box3'),
            constraints: const funi.BoxConstraints(maxWidth: 400),
            child: funi.Padding(
              padding: const funi.EdgeInsets.all(10),
              child: _Stretched(_builtColor('bc')),
            ),
          ),
        ),
      ),
      // In a box of a column aligned at its start.
      funi.SizedBox(
        width: 600,
        height: 40,
        child: funi.Column(
          crossAxisAlignment: funi.CrossAxisAlignment.start,
          children: [
            funi.Container(
              color: _builtColor('box4'),
              padding: const funi.EdgeInsets.all(5),
              child: _Stretched(_builtColor('bd')),
            ),
          ],
        ),
      ),
      // An infinite width is the width allowed.
      funi.SizedBox(
        width: 600,
        height: 40,
        child: funi.Center(
          child: funi.Container(
            constraints: const funi.BoxConstraints(maxWidth: 400),
            child: funi.SizedBox(
              width: double.infinity,
              height: 20,
              child: funi.Container(color: _builtColor('be')),
            ),
          ),
        ),
      ),
      funi.SizedBox(
        width: 600,
        height: 40,
        child: funi.Center(
          child: funi.Container(
            width: double.infinity,
            height: 20,
            color: _builtColor('bf'),
            constraints: const funi.BoxConstraints(maxWidth: 300),
          ),
        ),
      ),
      // A built column that does not stretch keeps its box narrow.
      funi.SizedBox(
        width: 600,
        height: 40,
        child: funi.Center(
          child: funi.Container(
            color: _builtColor('box7'),
            constraints: const funi.BoxConstraints(maxWidth: 400),
            child: _Fitted(_builtColor('bg')),
          ),
        ),
      ),
    ],
  ),
);

/// What [_builtApp] measures, in Flutter and in a page.
const _builtRects = {
  'box1': [100.0, 10, 400, 40],
  'ba': [110.0, 20, 380, 20],
  'bb': [5.0, 70, 590, 20],
  'box3': [100.0, 110, 400, 40],
  'bc': [110.0, 120, 380, 20],
  'box4': [0.0, 160, 600, 30],
  'bd': [5.0, 165, 590, 20],
  'be': [100.0, 210, 400, 20],
  'bf': [150.0, 250, 300, 20],
  'box7': [275.0, 290, 50, 20],
  'bg': [275.0, 290, 50, 20],
};

const _tightIds = [
  'label', 'value', 'built', 'blabel', 'narrow', //
  'wide', 'centered', 'min', 'listed',
];

funi.Color _tightColor(String id) =>
    funi.Color(0xFF00D100 + _tightIds.indexOf(id));

/// A row of a label taking the room left and a value, in a padding: what
/// an app writes (an info row).
class _InfoRow extends funi.StatelessWidget {
  const _InfoRow();

  @override
  funi.Widget build(funi.BuildContext context) => funi.Padding(
    padding: const funi.EdgeInsets.all(5),
    child: funi.Row(
      children: [
        funi.Expanded(
          child: funi.Container(height: 20, color: _tightColor('blabel')),
        ),
        const funi.SizedBox(width: 50, height: 20),
      ],
    ),
  );
}

/// Rows as wide as allowed, and the widths a parent sets, which win over
/// the constraints of a box (Flutter's tight constraints).
funi.Widget _tightApp() => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      funi.SizedBox(
        width: 600,
        child: funi.Column(
          crossAxisAlignment: funi.CrossAxisAlignment.start,
          children: [
            // A row in a padding, in a column not stretching: as wide as
            // the column.
            funi.Padding(
              padding: const funi.EdgeInsets.all(5),
              child: funi.Row(
                children: [
                  funi.Expanded(
                    child: funi.Container(
                      height: 20,
                      color: _tightColor('label'),
                    ),
                  ),
                  funi.Container(
                    width: 50,
                    height: 20,
                    color: _tightColor('value'),
                  ),
                ],
              ),
            ),
            // Built by a widget, in a box.
            funi.Container(
              color: _tightColor('built'),
              child: const _InfoRow(),
            ),
            // A width the parent does not set: the constraints hold.
            funi.Container(
              margin: const funi.EdgeInsets.all(10),
              constraints: const funi.BoxConstraints(maxWidth: 220),
              color: _tightColor('narrow'),
              child: const funi.SizedBox(width: 300, height: 20),
            ),
          ],
        ),
      ),
      funi.SizedBox(
        width: 600,
        child: funi.Column(
          crossAxisAlignment: funi.CrossAxisAlignment.stretch,
          children: [
            // A column stretching its children sets their width, through
            // a box: the maximum gives way (the margin aside).
            funi.Container(
              child: funi.Container(
                margin: const funi.EdgeInsets.all(10),
                constraints: const funi.BoxConstraints(maxWidth: 220),
                color: _tightColor('wide'),
                child: const funi.SizedBox(width: 300, height: 20),
              ),
            ),
            // Not in a center, which lets its child take its own width.
            funi.SizedBox(
              height: 40,
              child: funi.Center(
                child: funi.Container(
                  constraints: const funi.BoxConstraints(maxWidth: 220),
                  color: _tightColor('centered'),
                  child: const funi.SizedBox(width: 300, height: 20),
                ),
              ),
            ),
            // The minimum gives way too.
            funi.Padding(
              padding: const funi.EdgeInsets.symmetric(horizontal: 200),
              child: funi.Container(
                constraints: const funi.BoxConstraints(minWidth: 300),
                color: _tightColor('min'),
                child: const funi.SizedBox(height: 20),
              ),
            ),
            // A list sets the width of its items.
            funi.SizedBox(
              height: 40,
              child: funi.ListView(
                children: [
                  funi.Container(
                    constraints: const funi.BoxConstraints(maxWidth: 220),
                    color: _tightColor('listed'),
                    child: const funi.SizedBox(width: 300, height: 20),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

/// What [_tightApp] measures, in Flutter and in a page.
const _tightRects = {
  'label': [5.0, 5, 540, 20],
  'value': [545.0, 5, 50, 20],
  'built': [0.0, 30, 600, 30],
  'blabel': [5.0, 35, 540, 20],
  'narrow': [10.0, 70, 220, 20],
  'wide': [10.0, 110, 580, 20],
  'centered': [190.0, 150, 220, 20],
  'min': [200.0, 180, 200, 20],
  'listed': [0.0, 200, 600, 20],
};

const _sizedIds = ['inner', 'stretched', 'sized', 'given'];

funi.Color _sizedColor(String id) =>
    funi.Color(0xFF00E100 + _sizedIds.indexOf(id));

/// Fixed widths that give way to the one a parent sets: the child of a
/// box of a width (less its border), the children of a stretched column,
/// the child of a sized box.
funi.Widget _sizedApp() => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      // An outlined place of a box's size: the box squeezed in its border.
      funi.Container(
        width: 64,
        height: 48,
        decoration: funi.BoxDecoration(
          border: funi.Border.all(color: const funi.Color(0xFF000000)),
        ),
        child: funi.Container(
          width: 64,
          height: 48,
          color: _sizedColor('inner'),
        ),
      ),
      funi.SizedBox(
        width: 600,
        child: funi.Column(
          crossAxisAlignment: funi.CrossAxisAlignment.stretch,
          children: [
            funi.Container(
              width: 220,
              height: 20,
              color: _sizedColor('stretched'),
            ),
            funi.SizedBox(
              width: 220,
              height: 20,
              child: funi.Container(color: _sizedColor('sized')),
            ),
          ],
        ),
      ),
      funi.SizedBox(
        width: 100,
        height: 20,
        child: funi.Container(width: 150, color: _sizedColor('given')),
      ),
    ],
  ),
);

/// What [_sizedApp] measures, in Flutter and in a page.
const _sizedRects = {
  'inner': [1.0, 1, 62, 46],
  'stretched': [0.0, 48, 600, 20],
  'sized': [0.0, 68, 600, 20],
  'given': [0.0, 88, 100, 20],
};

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
  testClient('a column built by a widget fills as one given as a child, '
      'an infinite width is the width allowed', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_builtApp()));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final origin = web.document
        .querySelector('.funi-app')!
        .getBoundingClientRect();
    double round(num value) => (value * 10).round() / 10;
    List<double> rect(String id) {
      final hex = (_builtColor(id).toARGB32() & 0xffffff).toRadixString(16);
      final rect = web.document
          .querySelector('[style*="#${hex.padLeft(6, '0')}"]')!
          .getBoundingClientRect();
      return [
        round(rect.left - origin.left),
        round(rect.top - origin.top),
        round(rect.width),
        round(rect.height),
      ];
    }

    expect({for (final id in _builtRects.keys) id: rect(id)}, _builtRects);
  });
  testClient('a wide child scrolls in its box, the box in a center does not '
      'grow', (tester) async {
    const page = funi.Color(0xFF00C101);
    const wide = funi.Color(0xFF00C102);
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.SizedBox(
                width: 300,
                height: 40,
                child: funi.Center(
                  child: funi.Container(
                    width: double.infinity,
                    color: page,
                    constraints: funi.BoxConstraints(maxWidth: 1000),
                    child: funi.Row(
                      children: [
                        funi.SizedBox(width: 100, height: 20),
                        funi.Expanded(
                          child: funi.SingleChildScrollView(
                            scrollDirection: funi.Axis.horizontal,
                            child: funi.Container(
                              width: 800,
                              height: 20,
                              color: wide,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    web.Element byColor(funi.Color color) {
      final hex = (color.toARGB32() & 0xffffff).toRadixString(16);
      return web.document.querySelector('[style*="#${hex.padLeft(6, '0')}"]')!;
    }

    // As wide as the center (300), not as its content (100 + 800).
    expect(byColor(page).getBoundingClientRect().width, 300);
    final scroll = web.document.querySelector('.funi-scroll-x')!;
    expect(scroll.clientWidth, 200);
    expect(scroll.scrollWidth, 800);
  });
  testClient('a row fills, a width set by the parent wins over the '
      'constraints of a box', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_tightApp()));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final origin = web.document
        .querySelector('.funi-app')!
        .getBoundingClientRect();
    double round(num value) => (value * 10).round() / 10;
    List<double> rect(String id) {
      final hex = (_tightColor(id).toARGB32() & 0xffffff).toRadixString(16);
      final rect = web.document
          .querySelector('[style*="#${hex.padLeft(6, '0')}"]')!
          .getBoundingClientRect();
      return [
        round(rect.left - origin.left),
        round(rect.top - origin.top),
        round(rect.width),
        round(rect.height),
      ];
    }

    expect({for (final id in _tightIds) id: rect(id)}, _tightRects);
  });
  testClient('a width set by the parent wins over the width of a box', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_sizedApp()));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final origin = web.document
        .querySelector('.funi-app')!
        .getBoundingClientRect();
    double round(num value) => (value * 10).round() / 10;
    List<double> rect(String id) {
      final hex = (_sizedColor(id).toARGB32() & 0xffffff).toRadixString(16);
      final rect = web.document
          .querySelector('[style*="#${hex.padLeft(6, '0')}"]')!
          .getBoundingClientRect();
      return [
        round(rect.left - origin.left),
        round(rect.top - origin.top),
        round(rect.width),
        round(rect.height),
      ];
    }

    expect({for (final id in _sizedIds) id: rect(id)}, _sizedRects);
  });
}
