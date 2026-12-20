# funi_audio_demo

The demo of [funi_audio](../../funi_audio), written once against funi_ui: a
feed of four short sounds (`/`: a row per track, a switch "Pause the
others") and a page per track (`/t/<id>`: the card), the player bar at the
bottom of both. The playback goes on across pages.

Run by `../funi_audio_demo_jaspr_app` (html) and
`../funi_audio_demo_flutter_app` (Flutter).

The sounds are the mp3s of `playlr_asset_example`; their previews are
generated Dart constants (`lib/src/waveforms.g.dart`):
`dart run tool/gen_waveforms.dart` (needs ffmpeg).

`AudioDemoApp({backend})`: a backend given plays with it (the tests: the
memory backend), else the global `audioBackend`.

See `../../doc/audio.md` §13.
