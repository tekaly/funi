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
}
