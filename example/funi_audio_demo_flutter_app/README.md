# funi_audio_demo_flutter_app

The funi_audio demo (`../funi_audio_demo`) run by Flutter: the sounds are
played by just_audio (`funi_audio_flutter`) on Android, iOS, Linux, macOS
and Windows, by the browser's audio element on the web.

`lib/main.dart`: `funiAudioFlutter.install()`, then
`funiUiFlutter.runApp(const AudioDemoApp())`.

The platform folders are not kept in git: create the one to run on first
(`flutter create --platforms macos .`; macOS needs no entitlement for the
bundled sounds).

Build the web version (wasm) in `build/web`: `dart run tool/build.dart`.

See `../../doc/audio.md` §13.
