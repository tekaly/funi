// The ResponsiveRow in a real page (`dart test -p chrome`): css flex-wrap
// gives the runs and widths funi_ui_flutter's test expects
// (funi_ui_flutter_test.dart, the same scenario).
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/responsive.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// Three children, at least 200, 300 and 150 wide, flex 1, 2 and 1, 40, 80
/// and 60 high, in a row [width] wide.
funi.Widget _app(double width) => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      funi.SizedBox(
        width: width,
        child: funi.ResponsiveRow(
          spacing: 10,
          runSpacing: 20,
          children: [
            for (final (minWidth, flex, height) in [
              (200.0, 1, 40.0),
              (300.0, 2, 80.0),
              (150.0, 1, 60.0),
            ])
              funi.ResponsiveRowChild(
                minWidth: minWidth,
                flex: flex,
                child: funi.Container(
                  color: const funi.Color(0xFF3157D5),
                  child: funi.SizedBox(height: height),
                ),
              ),
          ],
        ),
      ),
    ],
  ),
);

/// The rectangle of each child, relative to the row, rounded to 0.1px.
List<List<double>> _items() {
  final row = web.document
      .querySelector('.funi-responsive-row')!
      .getBoundingClientRect();
  // A css layout unit is 1/64px: compared at 0.1px.
  double round(double value) => (value * 10).round() / 10;
  final cells = web.document.querySelectorAll('.funi-responsive-row-cell > *');
  return [
    for (var index = 0; index < cells.length; index++)
      () {
        final rect = (cells.item(index)! as web.Element)
            .getBoundingClientRect();
        return [
          round(rect.left - row.left),
          round(rect.top - row.top),
          round(rect.width),
          round(rect.height),
        ];
      }(),
  ];
}

void main() {
  testClient('one run at 700px, the width left shared 1:2:1', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app(700)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(_items(), [
      [0, 0, 207.5, 40],
      [217.5, 0, 315, 80],
      [542.5, 0, 157.5, 60],
    ]);
  });

  testClient('two runs at 600px, each child at the top of its run', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app(600)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(_items(), [
      [0, 0, 230, 40],
      [240, 0, 360, 80],
      [0, 100, 600, 60],
    ]);
  });

  testClient('a run each at 250px, a child wider than the row shrunk', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app(250)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(_items(), [
      [0, 0, 250, 40],
      [0, 60, 250, 80],
      [0, 160, 250, 60],
    ]);
  });
}
