// The circular progress indicator in a real page (`dart test -p chrome`),
// the sizes of funi_ui_flutter's progress_test: 36 x 36 alone, the size of
// its box in a SizedBox; spinning while its value is unknown.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

funi.Widget _app() => const funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [
      funi.CircularProgressIndicator(semanticsLabel: 'Loading'),
      funi.SizedBox.square(
        dimension: 18,
        child: funi.CircularProgressIndicator(strokeWidth: 2),
      ),
      funi.CircularProgressIndicator(value: 0.5),
    ],
  ),
);

void main() {
  testClient('its size, alone and in a box; spinning or not', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final all = web.document.querySelectorAll('.funi-progress');
    expect(all.length, 3);
    List<double> size(int index) {
      final rect = (all.item(index)! as web.Element).getBoundingClientRect();
      return [rect.width.toDouble(), rect.height.toDouble()];
    }

    expect(
      [size(0), size(1), size(2)],
      [
        [36.0, 36.0],
        [18.0, 18.0],
        [36.0, 36.0],
      ],
    );
    final first = all.item(0)! as web.Element;
    expect(first.getAttribute('role'), 'progressbar');
    expect(first.getAttribute('aria-label'), 'Loading');
    expect(first.classList.contains('funi-progress-spin'), isTrue);
    final half = all.item(2)! as web.Element;
    expect(half.classList.contains('funi-progress-spin'), isFalse);
    expect(half.getAttribute('aria-valuenow'), '50');
  });
}
