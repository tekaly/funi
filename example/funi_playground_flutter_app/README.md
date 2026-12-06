# funi_playground_flutter_app

The funi playground (`../funi_playground`): every funi widget on its own
page, the colors and the text styles of the theme, theme presets in light
and dark, English and French; run by Flutter on Android, iOS, Linux,
macOS, Windows and the web: the host target to develop it with the
Flutter tools (`flutter run -d linux`, hot reload, DevTools).

`lib/main.dart` is one line:
`funiUiFlutter.runApp(PlaygroundApp(renderer: funiUiFlutter.name), urlStrategy: FuniUrlStrategy.path)`.

The platform folders are not kept in git: create the one to run on first
(`flutter create --platforms linux .`). The Image page reads a network
image: add the network permission on Android (`INTERNET`) and macOS
(`com.apple.security.network.client`).

Build the web version (wasm) in `build/web`, a static folder to host
anywhere: `dart run tool/build.dart` (it creates `web/` first;
`--web-folder-only` only creates it). Each page is at its path (the path
url strategy): the host serves the page for every path of the app.

Live: https://funi-playground-flutter.wannahub.net/ (dev builds:
https://tkhostelio-dev.web.app/exp/funi_ui_flutter_playground/)

See `../../README.md`.
