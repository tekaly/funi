# funi_audio: track players for funi (design, 2026-12-20)

Status: approved 2026-12-20 (one playback per track, the packages
next to funi), built 2026-12-20.

## 1. Intent

A SoundCloud-like site and app written once with funi: feeds of tracks,
each with a mini player and its waveform preview, a page per track, a bar
that keeps playing while the listener browses. A listener coming from a
shared link gets light html (jaspr, track pages indexed); the same screens
run with Flutter on the host to develop them and can ship as store apps.

Audio must not make funi heavier: funi_ui, funi_ui_flutter and
funi_ui_jaspr gain nothing, and a funi app that plays no sound pays
nothing.

## 2. Goals, non-goals, anti-goals

Goals:

- **One playback per track.** Every view of a track (a feed row, a card,
  the bar) shows and drives the same playback; it goes on when the
  listener moves to another page.
- **The rule when a track starts**: pause the others (the default) or let
  them play, for the session, and overridden per track.
- **Mini players in three sizes** (row, card, bar) and the blocks they are
  made of (play button, waveform, time), the waveform showing the part
  played, a tap or a drag on it seeking.
- **The same widgets and behavior** in html (jaspr) and in Flutter
  (native and web).
- **Waveform previews of a few KB**, computed once when a track is
  uploaded, from `tekartik_audio_waveform` (tekartikprj/audio).

Non-goals (now): a queue or the next track played at the end, playback in
the background and the controls of the lock screen (Media Session,
audio_service), volume, playback rate, an offline cache, gapless playback,
the upload pipeline itself (the app's backend; only the helper of §9).

Anti-goals:

- A dependency or a line of code added to funi_ui, funi_ui_flutter or
  funi_ui_jaspr.
- Audio decoded in the browser to draw a waveform.
- Two views of one track that disagree.
- The pure Dart app importing a platform.
- Anything of a private app in these packages (public repos).

## 3. Approaches

Who owns a playback:

- **The app, one playback per track; the mini players are views of it.**
  Picked (2026-12-20): views stay in sync, a playback survives a
  change of page, a long feed stays cheap (no native player per row).
- Each mini player owns its audio. Rejected: leaving a page stops its
  sound, two views of a track disagree.

Where the code goes:

- **Packages next to funi, as funi_markdown.** Picked: playback is a
  service, not something drawn, so it needs no primitive and no escape
  hatch (design.md §7, not built); the backend is chosen by the app's
  `main`.
- In funi_ui and the renderers. Rejected: every funi Flutter app would
  carry the native audio plugin, and the sealed primitives (design.md
  §4.4) would need a new case in each renderer.

How the waveform is drawn:

- **With the existing primitives**: a row of bars (`Row`, `Expanded`,
  `Container`), seeking with `GestureDetector`. Picked: nothing new in the
  renderers.
- A canvas primitive (`CustomPaint`). Rejected: funi has none, it would
  grow both renderers.

## 4. Packages

| Package | Depends on | Role |
|---|---|---|
| `funi_audio` | funi_ui, tekartik_audio_waveform, web | the api (`AudioWaveform` re-exported), the session, the widgets; the browser backend (behind a conditional import) and a memory one |
| `funi_audio_flutter` | flutter, just_audio, just_audio_mpv, just_audio_windows, funi_audio | the native backend: `funiAudioFlutter.install()` |
| `example/funi_audio_demo` | funi_audio, tekartik_audio_waveform, playlr_asset_example | the demo app code, shared (§13) |
| `example/funi_audio_demo_flutter_app` | funi_ui_flutter, funi_audio_flutter | Flutter app |
| `example/funi_audio_demo_jaspr_app` | funi_ui_jaspr | jaspr app (client mode) |

All members of the funi workspace. Plus `AudioWaveform.preview` in
`tekartik_audio_waveform` (§9).

Plugin choice (builder's call, noted): just_audio with just_audio_mpv
(Linux, needs libmpv on the machine) and just_audio_windows, as
`playlr_audio_player_just_audio` (tekaly/playlr) does: it streams an url
with http `Range` requests on the six platforms. playlr itself is not
reused: it is Flutter only (rxdart, a sembast cache) and its model is one
current song.

## 5. The api (`package:funi_audio/funi_audio.dart`)

```dart
/// Where the sound is: an url, or an asset of a package (design.md §5.3).
sealed class AudioSource {
  const factory AudioSource.url(Uri url) = AudioUrlSource;
  const factory AudioSource.asset(String name, {String? package}) =
      AudioAssetSource;
}

/// A track: what the views show, what the backend plays.
class AudioTrack {
  const AudioTrack({
    required this.id, // the key of its one playback in the session
    required this.source,
    required this.title,
    this.artist,
    this.artworkUrl,
    this.duration, // known before it loads: shown, and the seek range
    this.waveform, // a preview (§9); null: a flat line
  });
}

/// What happens to the others when a track starts.
enum AudioPolicy { exclusive, mix }

/// The playbacks of the app, one per track id. Put above the router: a
/// change of page keeps it.
class AudioSession {
  AudioSession({AudioBackend? backend, this.policy = AudioPolicy.exclusive});
  AudioPolicy policy;
  AudioTrackPlayer player(AudioTrack track); // the same one for an id
  void updateTrack(AudioTrack track); // replaces the track of a known id
  ValueListenable<AudioTrackPlayer?> get current; // last started: the bar
  void dispose();
  static AudioSession of(BuildContext context); // through AudioScope
}

class AudioScope extends InheritedWidget { /* session, child */ }

enum AudioPlaybackState { idle, loading, playing, paused, ended, error }

/// The one playback of a track.
class AudioTrackPlayer extends ChangeNotifier {
  AudioTrack get track;
  AudioPlaybackState get state;
  Duration get position;
  Duration? get duration; // the backend's once loaded, else the track's
  Object? get error; // a refused play (autoplay), a source not found
  AudioPolicy? policy; // overrides the session's, null: the session's
  Future<void> play();
  Future<void> pause();
  Future<void> toggle();
  Future<void> seek(Duration position);
  Future<void> seekFraction(double fraction); // 0 to 1, from a waveform
}
```

**The rule.** When a track starts, every other track playing is paused,
unless the one starting or the one playing is `mix` (its own policy, or
the session's when it has none). A `mix` track neither pauses the others
nor is paused by them: a loop under the rest, previews that may overlap.

**A play starts in the tap.** Safari (iOS above all) refuses a `play()`
that comes after an await, as no longer started by the user: `play()`
opens the channel and calls its `play()` at once, nothing awaited before
(pausing the others is not awaited first). A channel given a play before
its sound is ready starts once it is; a pause before then cancels it.

**One track per id, filled in.** `session.player(track)` with a track of
a known id keeps the player and its track, and only fills the fields that
track lacks (`artist`, `artworkUrl`, `duration`, `waveform`: a later one
may bring its waveform); a field already set is never replaced, so two
views holding two instances of one id (two parses of its waveform, a
stale title) cannot replace each other at every build. When it filled
something, the player notifies in a microtask, never during the build
that called it. `session.updateTrack(track)` replaces the track of a
known id on purpose (a title or a source changed). The widgets draw from
`player.track`, not from the track they were given: every view agrees.

**What a player trusts.** A `playing` event of its channel moves it to
playing. One the player did not ask for (a control outside the app, a media
key) is a start while the channel plays when it is handled (`isPlaying`),
as `play()` without its call: the player becomes current and the others
are paused, unless one of the two mixes. Else it is stale (told before a
pause of the player, handled after it: a tap on another track) and
ignored. The event says what was, the channel what is. An event of a
channel the player closed is ignored. An exception of a listener reaches
the caller of `play()`: it is no error of the sound. Once the session is
disposed every player is idle without a channel, nothing notifies and
`player()` throws.

**The backend** (for the packages, exported by
`package:funi_audio/funi_audio_backend.dart`):

```dart
abstract interface class AudioBackend {
  AudioChannel open(AudioSource source);
}

/// One native player.
abstract interface class AudioChannel {
  Stream<AudioChannelEvent> get events; // loading, playing, paused,
                                        // ended, error, duration known
  Duration get position;
  bool get isPlaying; // now, not the last event told
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> close();
}

/// The backend of a session created without one: set by the app's main.
/// Default: the browser's on the web, the memory one on the VM.
AudioBackend audioBackend;
```

- **A channel is opened at the first play**, never for a row only shown: a
  feed of 50 rows opens no player and loads no audio. The duration shown
  before comes from the track (or its waveform).
- **Channels kept open**: the session closes the paused ones beyond a few
  (4, builder's call); the player keeps its position and seeks to it when
  it opens again.
- **`MemoryAudioBackend`** (tests): a duration per source, a position moved
  by a clock the test drives, a play that can be refused.

## 6. Widgets

Each takes a `track` and reads the session of the context.

| Widget | What |
|---|---|
| `AudioPlayButton` | play or pause; a small progress ring while loading; on error the play glyph on the error container (`errorContainer`, `onErrorContainer`: the error color on the primary button reads badly), the tooltip "Can't play <title>", a press retries |
| `AudioWaveformBars` | the preview as bars, the part played in the primary color, a tap seeks, a drag too when `draggable`; a given `height` and `barCount` |
| `AudioTimeText` | `0:12 / 1:05` (the position alone in the bar) |
| `AudioTrackRow` | the feed row: button, then title and artist above a waveform strip and the time |
| `AudioTrackCard` | the track page: artwork, title, artist, a big button, a tall waveform, the time |
| `AudioPlayerBar` | follows `session.current`, nothing while it is null: button, title (a tap calls `onOpen(track)`, the app's route), a thin waveform, the time |

```
AudioTrackRow
 ( ▶ )  Morning walk · Some Artist                    0:12 / 1:05
        ▂▃▅▇▆▅▃▂▁▂▄▆▇█▇▅▃▂▂▃▅▆▅▃▂▁▁▂▃▄▅▆▇▆▅▃▂▁

AudioTrackCard
 ┌────────┐  Morning walk
 │artwork │  Some Artist
 └────────┘  ( ▶ )
 ▂▃▅▇▆▅▃▂▁▂▄▆▇█▇▅▃▂▂▃▅▆▅▃▂▁▁▂▃▄▅▆▇▆▅▃▂▁▂▃▅▇▆▅▃▂▁▂▄▆▇
 0:12                                              1:05

AudioPlayerBar (Scaffold.bottomNavigationBar of each page)
 ( ❚❚ ) Morning walk  ▂▃▅▇▆▅▃▂▁▂▄▆▇█▇▅▃▂▂▃▅▆▅▃▂▁  0:12
```

Drawing:

- **Bars**: a `Row` of `barCount` `Expanded` bars with a gap, each a
  `Container` bottom aligned (or centered, builder's call) whose height is
  the column's peak over the waveform's peak times `height`, a minimum of
  a few percent so silence still shows. A fixed `barCount` per size, not
  from `LayoutBuilder` (an approximation in html, README). Built: centered,
  each bar three elements in html (the `Expanded`, the `GestureDetector`
  taking the tap over the whole height, the `Container` whose margin is
  the gap and centers it).
- **Colors**: theme roles only (played: `primary`; the rest:
  `outlineVariant`), the same in both renderers (design.md §4.7).
- **Seek**: a tap on a bar seeks to the start of that bar (each bar a
  `GestureDetector.onTap`: funi's tap gives no position, an `onTapUp`
  with its details would be a change of funi_ui); when `draggable`, a drag
  on the strip (`onPanStart`, `onPanUpdate`) seeks to `localPosition.dx`
  over the width of the box (`context.findRenderObject()`), once at its
  end (`onPanEnd`), the bars following the finger meanwhile.
- **No drag in a feed row**: in html a box with a drag takes the touch
  from the page (`touch-action: none`, design.md §5), so a finger on a
  row's waveform could not scroll the feed. The row's waveform takes taps
  only (`draggable: false`); the card's and the bar's can be dragged.
- **A drag is no tap**: html may send a click to the bar under the
  pointer at the end of a drag; taps are ignored from the start of a drag
  until a zero-delay timer after its end (funi's `GestureDetector` has no
  pointer down to reset on).
- **Play and pause glyphs**: `VectorShape`s of the Material paths
  (Apache 2.0) inside an `IconButton`, colored from the theme: funi's
  `Icons` has no play or pause, and adding them would touch funi_ui and
  the jaspr icon table.
- **Screen readers**: the button labeled "Play <title>" / "Pause
  <title>"; the waveform a `Semantics(image: true)` with a label holding
  the position, the bars inside an `ExcludeSemantics` (a label without a
  role is often not read by a browser, `Semantics` in funi_ui). Keyboard
  seeking: later.

## 7. Backends

**Browser** (funi_audio, `package:web`, no jaspr, no Flutter): one
`HTMLAudioElement` per channel, never added to the page, `preload` of the
metadata; its events (`loadstart` and `waiting` after the metadata:
loading; `loadedmetadata` and a changed `durationchange`: ready; `playing`;
`pause` while the element is paused and not ended, a queued one after a
pause then a play is stale; `ended`; `error`) become channel events, the
position read when the player asks (§8); a `play()` the browser
refuses (autoplay) puts the player in error, its error says so. The url of
an asset: its key relative to the page in jaspr, `assets/<key>` in Flutter
web (a parameter of the backend, set by `funiAudioFlutter.install()` on
the web). `close`: pause, the source removed, `load()` (the download
stops).

**Flutter** (funi_audio_flutter): `funiAudioFlutter.install()` sets
`audioBackend`: on the web the browser one (the same behavior as the html
app, no plugin code); elsewhere one just_audio `AudioPlayer` per channel,
`AudioSource.uri` or `AudioSource.asset`, its state, position and
duration streams as channel events. A failure (the load, a seek after it,
the native play) is told once, the native player paused, nothing told
after it.

## 8. Position updates

A player notifies at most every 250 ms while it plays (the backend's
events plus a periodic read of the position), not at every frame: a
waveform of 120 bars steps every half second of a one minute track at the
finest, the time text every second.

## 9. Waveform data

`tekartik_audio_waveform` summaries have a block of 1024 frames: a
4 minute stereo song is 180 KB of JSON, too much per row of a feed. Added
to that package (public, tekartikprj/audio):

```dart
/// A copy of [blocks] blocks over the whole sound, its channels merged:
/// what a mini player draws (800 blocks: about 6 KB of JSON).
AudioWaveform preview({int blocks = 800});
```

The app's backend computes it once at upload (the sound decoded to WAV by
its own tool, `audioWaveformFromWav`, `preview`, the JSON stored next to
the audio) and gives it with the track. funi has no asset bundle to read
a JSON asset yet (design.md §5.3): the demo's previews are generated Dart
constants (§13).

## 10. Pages rendered on the server

On the VM the default backend is the memory one: a track page rendered on
the server (design.md §13) shows its title, its waveform and its play
button, idle; once hydrated, the first tap opens a browser channel.
Nothing touches the backend before a play.

## 11. Size checks

- funi_ui, funi_ui_flutter, funi_ui_jaspr: `git diff` empty.
- The jaspr demo: its js size reported (brotli), and what funi_audio adds
  (the same demo page without the players, or a build of the counter with
  one row).
- The Flutter counter app: no audio plugin in its own dependencies
  (`flutter pub deps` in it: the workspace shares one lock for every
  member) nor in its generated plugin registrant.

Measured 2026-12-20 (local builds, `dart run tool/build.dart` in each
jaspr app, `main.client.dart.js` of `build/jaspr`, brotli with `brotli -c`):

| App | js | brotli |
|---|---|---|
| counter (`funi_counter_jaspr_app`) | 260,458 bytes | 66,777 bytes |
| audio demo (`funi_audio_demo_jaspr_app`) | 391,297 bytes | 102,834 bytes |
| difference | +130,839 bytes (+50%) | +36,057 bytes (+54%) |

The difference is an upper bound of what funi_audio costs, not its price:
the demo is a whole app (the feed, the track page, the router, the four
previews as JSON text constants, parsed once at startup, the settings
switch) against a counter. The player code itself is the browser backend,
the session, the mini player, the waveform and the bar. The four mp3 files
are assets, not part of the script. An app that does not import
`funi_audio` pays nothing: the counter above does not.

The Flutter counter app, checked on the Mac (`flutter pub deps --no-dev -s
compact` in `example/funi_counter_flutter_app`, then `flutter build macos
--debug`): its own graph is `flutter`, `funi_counter` and `funi_ui_flutter`
(no `just_audio`, no `funi_audio`; the command also lists the other
members of the workspace); its `GeneratedPluginRegistrant.swift` registers
`desktop_drop`, `file_selector_macos` and `url_launcher_macos` only. The
audio demo's registers `audio_session` and `just_audio` besides.

## 12. Tests

- **funi_audio, VM**: the session with the memory backend (one player per
  id, the rule with every pair of policies, the current track, channels
  opened at the first play and closed beyond the limit, the position kept
  across a close), the widgets on the jaspr renderer (jaspr_test, as
  funi_markdown: bars and their played color, a tap seeks, the bar follows
  the current track, labels).
- **funi_audio, Chrome** (`*_browser_test.dart`): the browser backend on a
  WAV blob url made in the test: loaded, its duration, a seek, a play. The
  `chrome` platform of `dart_test.yaml` allows autoplay, so every test runs
  under `dart test -p chrome` and none is skipped; the refused path runs
  under its `chrome_no_autoplay` platform, by hand.
- **funi_audio_flutter**: the same widget scenarios on the Flutter
  renderer (flutter_test, memory backend); the just_audio backend checked
  by hand.
- **By hand on the Mac** (and the linux box): the Flutter demo plays,
  pauses the others, keeps playing across pages, seeks.
- **tekartik_audio_waveform**: `preview` (block count, merged channels,
  peaks kept, JSON size).

## 13. The demo

`example/funi_audio_demo`: the 4 short mp3s of `playlr_asset_example`
(tekaly/playlr, public, 5 to 30 s) as tracks; their previews generated by
`tool/gen_waveforms.dart` (ffmpeg to WAV, `audioWaveformFromWav`,
`preview`, Dart constants). Pages: `/` the feed (a row per track, a switch
"Pause the others" setting the session policy), `/t/<id>` the track page
(the card); the bar at the bottom of both. The path url strategy with
`<base href="/">`, as the shop (`example/funi_shop_jaspr_app`): an asset
url is relative to the page, so without the base a track page opened
directly (`/t/<id>`) would look for its sound under `/t/`. Deployed as
the other demos (dev builds: `funi_ui_<jaspr|flutter>_audio` on the dev
host), a card of the landing site.

## 14. Left to the builder

Sizes, paddings and the bar gap; bottom aligned or centered bars; the
throttle interval (about 250 ms); how many channels stay open; the text of
the labels (English; the demo's l10n not needed).

## 15. Later

Media Session and the lock screen, a queue and the next track, keyboard
seeking, volume, reading a waveform JSON asset once funi has an asset
bundle, the escape hatch (design.md §7) for what is drawn natively.
