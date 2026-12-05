// The title of an app in a real page (`dart test -p chrome`): the page has
// its own <title> (index.html), the browser shows the first one: it follows
// the app's.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_web.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

void main() {
  testClient('the title of the page follows the app', (tester) async {
    final title = web.document.createElement('title')..textContent = 'Shop';
    web.document.head!.insertBefore(title, web.document.head!.firstChild);
    addTearDown(() => title.remove());
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.DocumentHead(
            title: 'Honey · Shop',
            child: funi.Text('Honey'),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.title, 'Honey · Shop');
  });
}
