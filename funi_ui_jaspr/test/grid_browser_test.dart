// The ResponsiveGrid in a real page (`dart test -p chrome`): the css grid
// gives the columns and the row heights funi_ui_flutter's test expects
// (funi_ui_flutter_test.dart, the same scenario).
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/responsive.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// Five items, 40, 80, 60, 20 and 30 high, in a grid [width] wide.
funi.Widget _app(double width) => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      funi.SizedBox(
        width: width,
        child: funi.ResponsiveGrid(
          minItemWidth: 200,
          spacing: 10,
          runSpacing: 20,
          children: [
            for (final height in [40.0, 80.0, 60.0, 20.0, 30.0])
              funi.Container(
                color: const funi.Color(0xFF3157D5),
                child: funi.SizedBox(height: height),
              ),
          ],
        ),
      ),
    ],
  ),
);

/// The rectangle of each item, relative to the grid, rounded to 0.1px.
List<List<double>> _items() {
  final grid = web.document
      .querySelector('.funi-grid')!
      .getBoundingClientRect();
  // A css layout unit is 1/64px: compared at 0.1px.
  double round(double value) => (value * 10).round() / 10;
  return [
    for (final cell
        in web.document.querySelectorAll('.funi-grid-cell > *').toList())
      () {
        final rect = (cell! as web.Element).getBoundingClientRect();
        return [
          round(rect.left - grid.left),
          round(rect.top - grid.top),
          round(rect.width),
          round(rect.height),
        ];
      }(),
  ];
}

extension on web.NodeList {
  List<web.Node?> toList() => [for (var i = 0; i < length; i++) item(i)];
}

void main() {
  testClient('three columns at 700px, the rows as tall as their tallest', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app(700)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(_items(), [
      [0, 0, 226.7, 80],
      [236.7, 0, 226.7, 80],
      [473.3, 0, 226.7, 80],
      [0, 100, 226.7, 30],
      [236.7, 100, 226.7, 30],
    ]);
  });

  testClient('one column narrower than an item', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app(150)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(_items().map((item) => [item[0], item[2], item[3]]), [
      [0, 150, 40],
      [0, 150, 80],
      [0, 150, 60],
      [0, 150, 20],
      [0, 150, 30],
    ]);
  });
}
