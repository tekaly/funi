// The ids of the fields (their `<label for>`) without a browser: counted per
// app, so a server rendering many pages gives each the ids the browser
// gives when it hydrates it.
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/server.dart';
import 'package:test/test.dart';

void main() {
  test('the same ids on every page', () async {
    Future<String> page() => renderFuniPage(
      const funi.MaterialApp(
        home: funi.Column(
          children: [
            funi.TextField(decoration: funi.InputDecoration(labelText: 'Name')),
            funi.TextField(decoration: funi.InputDecoration(labelText: 'City')),
          ],
        ),
      ),
    );
    final first = await page();
    expect(first, contains('id="funi-field-0"'));
    expect(first, contains('id="funi-field-1"'));
    expect(first, contains('for="funi-field-0"'));
    expect(first, isNot(contains('funi-field-2"')));
    // Two pages at once (a server), then one more: the same html.
    final pages = await Future.wait([page(), page()]);
    expect(pages, [first, first]);
    expect(await page(), first);
  });
}
