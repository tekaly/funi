// The locale of the browser in a real page: `dart test -p chrome`.
@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'src/messages.dart';

void main() {
  testClient('the locale of the browser, the lang of the page', (tester) async {
    const supported = [funi.Locale('de'), funi.Locale('fr'), funi.Locale('en')];
    final languages = [
      for (final tag in web.window.navigator.languages.toDart) tag.toDart,
    ];
    final expected = funi.basicLocaleListResolution([
      for (final tag in languages) localeOfLanguageTag(tag),
    ], supported);
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          supportedLocales: supported,
          localizationsDelegates: [TestMessagesDelegate()],
          home: TestHello(),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // Chrome under test: en-US, not the first supported.
    expect(languages.first.startsWith('en'), isTrue, reason: '$languages');
    expect(expected, const funi.Locale('en'));
    expect(web.document.body!.textContent, contains('Hello en'));
    expect(web.document.documentElement!.getAttribute('lang'), 'en');
  });

  testClient('a locale of the app: the lang of the page follows', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          locale: funi.Locale('fr', 'FR'),
          supportedLocales: [funi.Locale('fr', 'FR'), funi.Locale('en')],
          localizationsDelegates: [TestMessagesDelegate(later: true)],
          home: TestHello(),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.body!.textContent, contains('Bonjour fr_FR'));
    expect(web.document.documentElement!.getAttribute('lang'), 'fr-FR');
  });
}
