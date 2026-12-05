import 'package:funi_sylvora/funi_sylvora.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Each screen at its path (`/actualites`).
void main() => funiUiJaspr.runApp(
  const SylvoraApp(
    languageStore: _LocalStore('sylvora.language'),
    themeStore: _LocalStore('sylvora.theme'),
  ),
  urlStrategy: FuniUrlStrategy.path,
);

/// A choice of the menu (the language, the theme), in the local storage of
/// the browser.
class _LocalStore implements SylvoraLanguageStore, SylvoraThemeStore {
  const _LocalStore(this._key);

  final String _key;

  @override
  String? read() => web.window.localStorage.getItem(_key);

  @override
  void write(String? value) {
    if (value == null) {
      web.window.localStorage.removeItem(_key);
    } else {
      web.window.localStorage.setItem(_key, value);
    }
  }
}
