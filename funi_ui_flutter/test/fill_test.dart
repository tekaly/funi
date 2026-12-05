// The widths of funi_ui_jaspr's fill_browser_test (the same scenario), as
// Flutter lays them out: a stretched column takes the whole width it is
// allowed, a box around one too; a column that does not stretch is as wide
// as its children; one line of text is cut at the width of its column.
import 'package:flutter/widgets.dart' as w;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

const _ids = ['a', 'b', 'c', 'box', 'plain'];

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

void main() {
  testWidgets('stretched columns fill, plain ones fit, one line is cut', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    await tester.pumpAndSettle();
    // The colored box of [id]: Flutter's Container paints its color in a
    // ColoredBox.
    List<double> rect(String id) {
      final color = w.Color(_color(id).toARGB32());
      final finder = find.byWidgetPredicate(
        (widget) => widget is w.ColoredBox && widget.color == color,
      );
      final r = tester.getRect(finder);
      return [r.left, r.top, r.width, r.height];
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
    expect(tester.getSize(find.text(_line)).width, 200);
  });
  testWidgets('a column built by a widget fills as one given as a child, '
      'an infinite width is the width allowed', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(_builtApp()));
    await tester.pumpAndSettle();
    List<double> rect(String id) {
      final color = w.Color(_builtColor(id).toARGB32());
      final finder = find.byWidgetPredicate(
        (widget) => widget is w.ColoredBox && widget.color == color,
      );
      final r = tester.getRect(finder);
      return [r.left, r.top, r.width, r.height];
    }

    expect({for (final id in _builtRects.keys) id: rect(id)}, _builtRects);
  });
}
