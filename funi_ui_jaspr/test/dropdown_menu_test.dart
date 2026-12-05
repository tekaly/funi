// The DropdownMenu without a browser (a server render, a test): its html
// holds the label of the initial selection, the options of the list.
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/server.dart';
import 'package:test/test.dart';

void main() {
  test('the initial selection in the html of the page', () async {
    final html = await renderFuniPage(
      const funi.MaterialApp(
        home: funi.DropdownMenu<String>(
          label: funi.Text('Size'),
          initialSelection: 'm',
          dropdownMenuEntries: [
            funi.DropdownMenuEntry(value: 's', label: 'Small'),
            funi.DropdownMenuEntry(value: 'm', label: 'Medium'),
          ],
        ),
      ),
    );
    expect(html, contains('<span class="funi-dropdown-text">Medium</span>'));
    expect(html, contains('funi-field-float'));
    expect(html, contains('<option value="1" selected>Medium</option>'));
    expect(html, contains('<option value="0">Small</option>'));
  });
}
