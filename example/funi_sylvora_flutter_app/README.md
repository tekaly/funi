# funi_sylvora_flutter_app

The home and news screens of Sylvora, a fictional nature and culture place
(`../funi_sylvora`), run by Flutter on Android, iOS, Linux,
macOS, Windows and the web: the host target to develop them with the
Flutter tools (`flutter run -d linux`, hot reload, DevTools).

`lib/main.dart` is one line:
`funiUiFlutter.runApp(const SylvoraApp(), urlStrategy: FuniUrlStrategy.path)`.

The platform folders are not kept in git: create the one to run on first
(`flutter create --platforms linux .`). The content is bundled; the
images are read from
`https://tkhostelio-dev.web.app/exp/funi_sylvora_media/`
(`sylvoraMediaUrl`): add the network permission on Android (`INTERNET`)
and macOS (`com.apple.security.network.client`).

Build the web version (wasm) in `build/web`, a static folder to host
anywhere: `dart run tool/build.dart` (it creates `web/` first;
`--web-folder-only` only creates it). Each screen is at its path (the
path url strategy): the host serves the page for every path of the app.

Live: https://funi-sylvora-flutter.wannahub.net/ (dev builds:
https://tkhostelio-dev.web.app/exp/funi_ui_flutter_sylvora/)

See `../../README.md`.
