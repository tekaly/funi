import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui/gen_l10n.dart';
import 'package:test/test.dart';

void main() {
  test('locale', () {
    expect(const Locale('fr'), const Locale('fr'));
    expect(const Locale('en', 'US').toLanguageTag(), 'en-US');
    expect(const Locale('en', 'US').toString(), 'en_US');
    expect(
      const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'TW',
      ).toLanguageTag(),
      'zh-Hant-TW',
    );
    expect(const Locale('fr') == const Locale('fr', 'FR'), isFalse);
    expect(localeOfLanguageTag('fr-FR'), const Locale('fr', 'FR'));
    expect(localeOfLanguageTag('en_us'), const Locale('en', 'US'));
    expect(localeOfLanguageTag('de'), const Locale('de'));
    expect(
      localeOfLanguageTag('zh-hant-tw'),
      const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'TW',
      ),
    );
    expect(localeOfLanguageTag('es-419'), const Locale('es', '419'));
  });

  test('basic locale resolution', () {
    const supported = [Locale('fr'), Locale('en'), Locale('en', 'GB')];
    // None preferred, none matching: the first supported.
    expect(basicLocaleListResolution(null, supported), const Locale('fr'));
    expect(
      basicLocaleListResolution([const Locale('de')], supported),
      const Locale('fr'),
    );
    // The language, then the same region.
    expect(
      basicLocaleListResolution([const Locale('en', 'US')], supported),
      const Locale('en'),
    );
    expect(
      basicLocaleListResolution([const Locale('en', 'GB')], supported),
      const Locale('en', 'GB'),
    );
    expect(
      basicLocaleListResolution([const Locale('fr', 'CA')], supported),
      const Locale('fr'),
    );
    // The first preferred language supported wins.
    expect(
      basicLocaleListResolution([
        const Locale('de'),
        const Locale('en'),
        const Locale('fr'),
      ], supported),
      const Locale('en'),
    );
    // Else a supported one of a preferred region.
    expect(
      basicLocaleListResolution([const Locale('de', 'GB')], supported),
      const Locale('en', 'GB'),
    );
  });

  test('flutter gen-l10n output, for funi', () {
    const generated = '''
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

/// import 'package:flutter_localizations/flutter_localizations.dart';
abstract class AppLocalizations {}
''';
    expect(funiGenL10nSource(generated), '''
import 'dart:async';

import 'package:funi_ui/funi_ui_material.dart';
import 'package:intl/intl.dart' as intl;

/// import 'package:flutter_localizations/flutter_localizations.dart';
abstract class AppLocalizations {}
''');
    // A language file: unchanged.
    const language = "import 'package:intl/intl.dart' as intl;\n";
    expect(funiGenL10nSource(language), language);
    expect(FlutterError('No locale').toString(), 'No locale');
  });
}
