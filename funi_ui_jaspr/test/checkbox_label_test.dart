// The semantic label of a Checkbox without a browser: its `aria-label`, the
// name a screen reader (and Lighthouse) gives the box alone.
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/server.dart';
import 'package:test/test.dart';

void main() {
  test('the label of a checkbox', () async {
    final html = await renderFuniPage(
      funi.MaterialApp(
        home: funi.Column(
          children: [
            funi.Checkbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Eggs',
            ),
            funi.Checkbox(value: true, onChanged: (_) {}),
          ],
        ),
      ),
    );
    expect(
      html,
      contains('role="checkbox" aria-label="Eggs" aria-checked="false"'),
    );
    // None without a label.
    expect('aria-label='.allMatches(html).length, 1);
  });
}
