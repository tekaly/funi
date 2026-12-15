import 'package:funi_playground/funi_playground.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Each page at its path (`/widgets/registration`); the parity mode with
/// `?parity` in the url (`tool/parity.dart` of funi_playground).
void main() => funiUiJaspr.runApp(
  PlaygroundApp(
    store: const _LocalStore(),
    renderer: funiUiJaspr.name,
    parity: PlaygroundParity.fromUri(Uri.base),
  ),
  urlStrategy: FuniUrlStrategy.path,
);

/// The settings, in the local storage of the browser.
class _LocalStore implements PlaygroundSettingsStore {
  const _LocalStore();

  static String _key(String key) => 'funi_playground.$key';

  @override
  String? read(String key) => web.window.localStorage.getItem(_key(key));

  @override
  void write(String key, String? value) {
    if (value == null) {
      web.window.localStorage.removeItem(_key(key));
    } else {
      web.window.localStorage.setItem(_key(key), value);
    }
  }
}
