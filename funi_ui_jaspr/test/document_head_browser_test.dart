// The title of an app in a real page (`dart test -p chrome`): the page has
// its own <title> (index.html), the browser shows the first one: it follows
// the app's (MaterialApp.title, or a DocumentHead).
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

  testClient('the title of the page follows MaterialApp.title', (tester) async {
    final title = web.document.createElement('title')..textContent = 'Form';
    web.document.head!.insertBefore(title, web.document.head!.firstChild);
    addTearDown(() => title.remove());
    final name = funi.ValueNotifier('Form');
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.ListenableBuilder(
          listenable: name,
          builder: (context, _) =>
              funi.MaterialApp(title: name.value, home: funi.Text(name.value)),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.title, 'Form');
    // Read meanwhile: the name of the form.
    name.value = 'Survey';
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.title, 'Survey');
    // A DocumentHead below has the last word.
    // jaspr 0.24.0-beta.3 refuses a second root: the first one unmounted.
    tester.binding.detachRootComponent();
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          title: 'App',
          home: funi.DocumentHead(title: 'Page', child: funi.Text('Page')),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.title, 'Page');
  });
}
