// The lazy ListView.builder in a real page: `dart test -p chrome`.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// The list element of the page.
web.HTMLElement get _list =>
    web.document.querySelector('.funi-list')! as web.HTMLElement;

/// The number of items built, once it stops changing.
Future<int> _settledCount() async {
  var count = -1;
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 25));
    final now = _list.children.length;
    if (now == count) {
      return now;
    }
    count = now;
  }
  return count;
}

funi.Widget _app(double itemHeight) => funi.MaterialApp(
  home: funi.SizedBox(
    height: 300,
    child: funi.ListView.builder(
      itemCount: 1000,
      itemBuilder: (context, index) =>
          funi.SizedBox(height: itemHeight, child: funi.Text('item $index')),
    ),
  ),
);

void main() {
  testClient('a ListView.builder grows as it scrolls', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app(50)));
    // 20 items: 1000px, far more than the 300px shown and 250px.
    expect(await _settledCount(), 20);
    // 200px left below: the next batch.
    _list.scrollTop = 500;
    expect(await _settledCount(), 40);
    _list.scrollTop = 1000;
    expect(await _settledCount(), 40);
    _list.scrollTop = 1600;
    expect(await _settledCount(), 60);
  });

  testClient('a ListView.builder fills its view by itself', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app(5)));
    // Batches until more than 250px are left below the 300px shown: 600px.
    expect(await _settledCount(), 120);
  });
}
