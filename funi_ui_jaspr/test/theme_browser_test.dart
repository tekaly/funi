// The theme mode in a real page: `dart test -p chrome`.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'src/theme_probe.dart';

void main() {
  testClient('system: the brightness of the browser; dark on demand', (
    tester,
  ) async {
    final mode = funi.ValueNotifier(funi.ThemeMode.system);
    tester.pumpComponent(funiUiJaspr.component(testThemedApp(mode)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final browserDark = web.window
        .matchMedia('(prefers-color-scheme: dark)')
        .matches;
    final platform = browserDark ? 'dark' : 'light';
    final app = web.document.querySelector('.funi-app')! as web.HTMLElement;
    expect(
      web.document.body!.textContent,
      contains('$platform $platform $platform'),
    );
    expect(app.style.getPropertyValue('color-scheme'), platform);
    mode.value = funi.ThemeMode.dark;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.body!.textContent, contains('dark $platform dark'));
    expect(app.style.getPropertyValue('color-scheme'), 'dark');
  });
}
