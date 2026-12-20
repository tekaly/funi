# funi_audio

Track players for [funi_ui](../funi_ui): one playback per track, mini
players with a waveform preview, the rule pausing the others, the same in a
Flutter app (`funi_ui_flutter`) and in an html page (`funi_ui_jaspr`).
Design: [doc/audio.md](../doc/audio.md).

One of the packages of [funi](https://github.com/tekaly/funi).
Experimental, not on pub.dev.

## Setup

```yaml
dependencies:
  funi_audio:
    git:
      url: https://github.com/tekaly/funi
      path: funi_audio
```

## Use

Put one `AudioSession` in an `AudioScope` above the app (above the router:
a change of page keeps the playback), then draw the players where the app
needs them. The root `State` owns the session: created once with the app,
disposed with it.

```dart
import 'package:funi_audio/funi_audio.dart';
import 'package:funi_ui/funi_ui_material.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _session = AudioSession();

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  // Above the router.
  @override
  Widget build(BuildContext context) => AudioScope(
    session: _session,
    child: MaterialApp.router(/* ... */),
  );
}

const intro = AudioTrack(
  id: 'intro',
  source: AudioSource.asset('audio/intro.mp3', package: 'my_sounds'),
  title: 'Intro',
  artist: 'Some Artist',
  // A few KB, computed once at upload: AudioWaveform.preview().
  // waveform: previewOfIntro,
);

// In a feed.
AudioTrackRow(track: intro, onTap: () => openTrackPage(intro));
// On the page of a track.
AudioTrackCard(track: intro);
// At the bottom of every page.
Scaffold(
  body: page,
  bottomNavigationBar: AudioPlayerBar(onOpen: openTrackPage),
);
```

- **The session of a server**: not a top-level variable. A page rendered
  on a server (jaspr) builds the app for each request: a session global to
  the process keeps the first title and source ever rendered for an id (the
  fill-in rule of "One playback per track id" below) until the process
  restarts, and holds the waveform of every track of the catalog for good.
  A session owned by the `State` of the app lives and dies with the page.
- **Players**: `AudioTrackRow` (button, `title · artist`, time, a waveform
  strip taking taps only, so a finger scrolls the feed), `AudioTrackCard`
  (artwork, title, artist, a big button, a tall waveform a drag can seek,
  position and duration), `AudioPlayerBar` (follows the track started
  last, nothing before any play; a tap on its title calls `onOpen`).
- **Blocks**: `AudioPlayButton`, `AudioWaveformBars` (a tap seeks to a
  bar, a drag when `draggable`), `AudioTimeText`, to make another layout.
  Colors come from the theme roles only; texts are in English.
- **One playback per track id**: every view of a track (a row, the card,
  the bar) shows and drives the same `AudioTrackPlayer`, also when the
  views are given different `AudioTrack` instances of the id. The player
  keeps the first track given and only fills the fields it lacks (artist,
  artwork, duration, waveform) from a later one, so two views never
  disagree nor rebuild each other; `session.updateTrack(track)` replaces
  the track of an id on purpose (a new title, a new source).
- **The rule**: when a track starts the others are paused
  (`AudioPolicy.exclusive`, the default); `AudioPolicy.mix`, on the
  session or on one player (`player.policy`), lets it play on and keeps it
  from pausing the others.
- **Players are kept**: a player is created at the first view of its track
  and kept for the life of the session (no eviction yet). For a long feed
  draw the rows in a lazy list (`ListView.builder`): only the rows in view
  create a player.
- **Channels**: a channel (the native player) opens at the first play,
  never for a row only shown; at most 4 stay open by default
  (`maxOpenChannels`), the paused ones are closed first and keep their
  position.
- **Backends**: a session without a `backend` takes `audioBackend`, set by
  the app's main. By default: on the web the browser backend (one
  `HTMLAudioElement` per channel, an asset at its key relative to the
  page), elsewhere the memory backend (tests, the VM, no sound).
  `createBrowserAudioBackend(assetPrefix: 'assets/')` gives the browser
  one (null on the VM). A Flutter app takes
  [funi_audio_flutter](../funi_audio_flutter): `funiAudioFlutter.install()`
  sets the just_audio backend, and on Flutter web this browser backend with
  `assets/` as the prefix. The api to write another backend is
  `package:funi_audio/funi_audio_backend.dart`.
- **Tests of the browser backend**: `dart test -p chrome` plays without a
  gesture (`dart_test.yaml`); the refused path: `dart test -p
  chrome_no_autoplay test/browser_backend_browser_test.dart`.
- **Previews**: `AudioWaveform` (tekartik_audio_waveform) is re-exported.
  Give a track `waveform.preview()` (up to 800 blocks, a few KB of JSON),
  computed once when the sound is uploaded; without one the bars are flat.
  The bars are a fixed count per size (64 in a row, 120 in the card, 48 in
  the bar), whatever the width.

## Limits

Not done, on purpose for now: a queue or the next track played at the end,
playback in the background and the controls of the lock screen, volume,
playback rate, an offline cache, gapless playback, keyboard seeking of the
waveform. The upload pipeline (decoding the sound, the preview) is the
app's backend.
