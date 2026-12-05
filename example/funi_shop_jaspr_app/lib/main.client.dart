import 'package:funi_shop/funi_shop.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Each page at its path (`/product/quince-jam`), the language and the
/// cart kept in the browser.
void main() => funiUiJaspr.runApp(
  const ShopApp(
    languageStore: _LocalStore('brumaverger.language'),
    cartStore: _LocalStore('brumaverger.cart'),
  ),
  urlStrategy: FuniUrlStrategy.path,
);

/// A value of the app (the language, the cart), in the local storage of
/// the browser.
class _LocalStore implements ShopLanguageStore, ShopCartStore {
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
