// AppBar.leading in a real page (`dart test -p chrome`): laid out as
// Flutter's Material 3 bar, a 56px box, the title 16px after it.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

web.DOMRect _rect(String selector) =>
    web.document.querySelector(selector)!.getBoundingClientRect();

void main() {
  testClient('a leading icon button before the title', (tester) async {
    var backs = 0;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Scaffold(
            appBar: funi.AppBar(
              leading: funi.IconButton(
                onPressed: () => backs++,
                icon: const funi.Icon(funi.Icons.arrow_back),
                tooltip: 'Back',
              ),
              title: const funi.Text('Title'),
            ),
          ),
        ),
      ),
    );
    await pumpEventQueue();
    final bar = _rect('.funi-app-bar');
    final leading = _rect('.funi-app-bar-leading');
    expect(leading.left - bar.left, 0);
    expect(leading.width, 56);
    // The 40px icon button in the middle of the box.
    final button = _rect('.funi-app-bar-leading button');
    expect(button.left - bar.left, 8);
    expect(button.width, 40);
    expect(_rect('.funi-app-bar-title').left - bar.left, 72);
    (web.document.querySelector('.funi-app-bar-leading button')!
            as web.HTMLElement)
        .click();
    expect(backs, 1);
  });

  testClient('no leading: the title 16px in', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.Scaffold(appBar: funi.AppBar(title: funi.Text('Title'))),
        ),
      ),
    );
    await pumpEventQueue();
    expect(web.document.querySelector('.funi-app-bar-leading'), isNull);
    expect(_rect('.funi-app-bar-title').left - _rect('.funi-app-bar').left, 16);
  });
}
