---
name: funi-audio
description: >-
  Use when a funi app (package:funi_ui, rendered by Flutter or jaspr) has to
  play sounds: AudioSession and AudioScope (one playback per track id, the
  rule pausing the others), AudioTrack, AudioSource, AudioTrackPlayer, the
  mini players AudioTrackRow, AudioTrackCard and AudioPlayerBar, the blocks
  AudioPlayButton, AudioWaveformBars and AudioTimeText, waveform previews
  (AudioWaveform.preview), the backend api (AudioBackend, audioBackend) and
  MemoryAudioBackend to test a player without sound.
---

# funi_audio

Track players for funi: the same widgets and behavior in Flutter and in
html. One playback per track id, whatever the number of views of it.

```dart
import 'package:funi_audio/funi_audio.dart';
import 'package:funi_ui/funi_ui_material.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Owned by the root State: created once, disposed with the app.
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

// Not const: Uri.parse is not.
final track = AudioTrack(
  id: 'intro',
  source: AudioSource.url(Uri.parse('https://example.com/intro.mp3')),
  title: 'Intro',
  artist: 'Some Artist',
  duration: Duration(seconds: 65), // shown before the sound loads
  waveform: preview, // an AudioWaveform.preview(), null: flat bars
);

AudioTrackRow(track: track, onTap: () => open(track)); // a feed
AudioTrackCard(track: track); // the track page
Scaffold(body: page, bottomNavigationBar: AudioPlayerBar(onOpen: open));
```

## The api

- `AudioSource.url(Uri)` and `AudioSource.asset(name, package:)` compare by
  value; an asset's `key` is `packages/<package>/<name>` or `<name>`.
- `AudioTrack(id, source, title, artist, artworkUrl, duration, waveform)`:
  the id is the key of the one playback.
- `AudioSession({backend, policy, maxOpenChannels = 4, positionInterval =
  250 ms})`: `player(track)` (the player of the id, created at the first
  call, a later one only fills the fields the player's track lacks),
  `updateTrack(track)` (replaces the track of a known id, every field: the
  way to change a title or a source), `playerOf(id)`, `current`
  (`ValueListenable<AudioTrackPlayer?>`, the track started last),
  `pauseAll()`, `dispose()` (every player left idle, nothing notified;
  `player()` throws after it). `AudioSession.of(context)` reads the nearest
  `AudioScope`. An app never calls the `dispose()` of a player: the session
  does (if an app does, the track stops and its views stop updating).
- `AudioTrackPlayer` (a `ChangeNotifier`): `track`, `state`
  (`AudioPlaybackState`: idle, loading, playing, paused, ended, error),
  `position`, `duration`, `fraction`, `error`, `policy`, `play`, `pause`,
  `toggle`, `seek`, `seekFraction`.
- `AudioPolicy.exclusive` (default): a track starting pauses the others
  playing. `mix`: neither pauses nor is paused by the others (the player's
  own `policy` first, else the session's).
- Mini players: `AudioTrackRow({track, onTap})`, `AudioTrackCard({track})`,
  `AudioPlayerBar({onOpen})` (nothing while `session.current` is null).
- Blocks: `AudioPlayButton({track, size})`, `AudioWaveformBars({track,
  height, barCount, gap, draggable})`, `AudioTimeText({track, mode,
  style})` with `AudioTimeTextMode` (positionAndDuration, position,
  duration), `formatAudioTime`.
- Backend (`package:funi_audio/funi_audio_backend.dart`): `AudioBackend.open
  (source)` gives an `AudioChannel` (`events`, `position`, `isPlaying`,
  `play`, `pause`, `seek`, `close`); `audioBackend` is the one of a session
  created without a backend; `MemoryAudioBackend` (a duration per source, a
  position moved by `advance`, `refusePlay`, `channels`, `openChannels`, a
  channel's `tell` for a stale event) for tests.
  On the web the default is the browser backend (an `HTMLAudioElement` per
  channel); `createBrowserAudioBackend(assetPrefix:)` gives one, null on
  the VM.

## Rules

- A play starts in the tap: the channel opens and its `play()` is called
  at once, nothing awaited before (Safari refuses a later one). A pause
  before the sound is ready cancels the play. A play the browser refuses
  or a source not found puts the player in `error`: the button says "Can't
  play <title>", the next press retries.
- The widgets draw from `player.track`, not from the track they were given.
  `session.player(track)` of a known id keeps the stored track and only
  fills its missing fields (artist, artworkUrl, duration, waveform) from
  the given one, never replacing a set one (title and source included): two
  views holding two instances of an id agree and do not rebuild each
  other. A notification, when something was filled, comes in a microtask.
- No drag in a feed row: in html a box with a drag takes the touch from the
  page, so the row's waveform takes taps only; the card's and the bar's
  `draggable` seek once, where the drag ends.
- Theme roles only (played bars `primary`, the rest `outlineVariant`);
  labels are English (`Play <title>`, `Pause <title>`, `Seek <title>, 0:12
  of 1:05`).
- Tests: draw the players with `funiUiJaspr.component(...)` under
  jaspr_test on the VM, with a `MemoryAudioBackend` in the session
  (`test/mini_players_test.dart`, `test/src/audio_test_helpers.dart`).
  The browser backend: `dart test -p chrome
  test/browser_backend_browser_test.dart` (a play allowed: `dart_test.yaml`
  gives Chrome its autoplay flag); the refused path: `dart test -p
  chrome_no_autoplay test/browser_backend_browser_test.dart`.

## Common mistakes

- The session below the router, or created in a build: a change of page
  then drops the playback. One `AudioSession` for the life of the app, in
  an `AudioScope` above the router, owned by the root `State`;
  `AudioSession.of` throws without one.
- A top-level session in an app rendered on a server: it lives as long as
  the process, so it keeps the first title and source ever rendered for an
  id (the fill-in rule) and the waveform of every track of the catalog.
  The `State` of the app owns it, as above.
- A long feed drawn with every row at once: a player is created for each
  track seen and kept for the life of the session (no eviction yet). Use a
  lazy list (`ListView.builder`), so only the rows in view create one.
- Expecting a channel at the first build: it opens at the first play, so a
  feed of rows loads no audio. Do not open one to "warm up".
- `audioBackend` left to its default in a native Flutter app: it is the
  memory backend there (no sound). The app's main sets it before the
  session is created: `funiAudioFlutter.install()` of the package
  `funi_audio_flutter` (its skill). It also gives Flutter web the browser
  backend with the `assets/` prefix: no `createBrowserAudioBackend` by
  hand. On the web without Flutter (jaspr) the default is the browser
  backend, an asset at its key relative to the page.
- Changing a title or a source by giving a new `AudioTrack` to a view: a
  later instance of a known id only fills missing fields, the title stays.
  Call `session.updateTrack(track)` to replace the track on purpose.
- A row with `draggable` bars: a feed would no longer scroll under the
  finger in html.
- Pausing the others by hand: set the policy (`AudioPolicy.exclusive`, or
  `mix` on the session or a player) instead.
