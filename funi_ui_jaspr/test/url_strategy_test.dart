// The links of a router app without a browser (a server render, a test):
// their href in the url strategy of the app, followed in memory.
@TestOn('vm')
library;

import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

import 'src/test_router.dart';

Finder _link(String label) =>
    find.ancestor(of: find.text(label), matching: find.tag('a'));

String? _href(String label) =>
    (_link(label).evaluate().single.component as DomComponent)
        .attributes?['href'];

void main() {
  testComponents('path: a path, followed', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        testRouterApp(),
        location: Uri.parse('/b?x=1'),
        urlStrategy: FuniUrlStrategy.path,
      ),
    );
    await tester.pump();
    expect(find.text('screen /b?x=1'), findsOneComponent);
    expect(_href('to a'), '/');
    expect(_href('to b'), '/b');
    await tester.click(_link('to a'));
    expect(find.text('screen /'), findsOneComponent);
  });

  testComponents('path in a folder: the base path of the server', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        testRouterApp(),
        location: Uri.parse('/b'),
        urlStrategy: FuniUrlStrategy.path,
        basePath: '/site',
      ),
    );
    await tester.pump();
    expect(_href('to a'), '/site/');
    expect(_href('to b'), '/site/b');
  });

  testComponents('hash (the default): a hash', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(testRouterApp(), location: Uri.parse('/b')),
    );
    await tester.pump();
    expect(find.text('screen /b'), findsOneComponent);
    expect(_href('to a'), '#/');
    expect(_href('to b'), '#/b');
  });
}
