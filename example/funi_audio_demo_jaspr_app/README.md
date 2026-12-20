# funi_audio_demo_jaspr_app

The funi_audio demo (`../funi_audio_demo`) run by jaspr (client mode): html
in the browser, the sounds played by an audio element (the browser backend
of funi_audio).

Each page at its path (`/t/example1_8s`): `web/index.html` has
`<base href="/">`, so the sound of a track page opened directly is found
(an asset url is relative to the page).

Build in `build/jaspr`: `dart run tool/build.dart`. Develop with
`dart run jaspr_cli:jaspr serve`.

See `../../doc/audio.md` §13.
