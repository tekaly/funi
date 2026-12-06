# funi_counter_flutter_app

The funi counter (`../funi_counter`) run by Flutter, on Android, iOS, Linux,
macOS, Windows and the web: the host target to develop a funi app with the
Flutter tools (`flutter run -d linux`, hot reload, DevTools).

`lib/main.dart` is one line: `funiUiFlutter.runApp(const CounterApp())`.

The platform folders are not kept in git: create the one to run on first
(`flutter create --platforms linux .`).

Build the web version (wasm) in `build/web`, a static folder to host
anywhere: `dart run tool/build.dart` (it creates `web/` first;
`--web-folder-only` only creates it).

Live: https://funi-counter-flutter.wannahub.net/ (dev builds:
https://tkhostelio-dev.web.app/exp/funi_ui_flutter_counter/)

See `../../README.md` and `../../doc/design.md`.
