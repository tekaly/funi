# funi_shop_flutter_app

Brumaverger, a fictional orchard shop (`../funi_shop`), run by Flutter on
Android, iOS, Linux, macOS, Windows and the web: the host target to
develop it with the Flutter tools (`flutter run -d linux`, hot reload,
DevTools). A demo: the checkout asks for no payment, nothing is sent.

`lib/main.dart` is one line:
`funiUiFlutter.runApp(const ShopApp(), urlStrategy: FuniUrlStrategy.path)`.

The platform folders are not kept in git: create the one to run on first
(`flutter create --platforms linux .`).

Build the web version (wasm) in `build/web`, a static folder to host
anywhere: `dart run tool/build.dart` (it creates `web/` first;
`--web-folder-only` only creates it). Each page is at its path (the path
url strategy): the host serves the page for every path of the app.

Live: https://funi-shop-flutter.wannahub.net/ (dev builds:
https://tkhostelio-dev.web.app/exp/funi_ui_flutter_shop/)

See `../../README.md`.
