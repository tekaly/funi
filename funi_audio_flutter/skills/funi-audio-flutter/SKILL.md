---
name: funi-audio-flutter
description: >-
  Use when a funi Flutter app has to play sounds natively: funiAudioFlutter
  .install() before runApp sets the just_audio backend of funi_audio
  (JustAudioBackend) on Android, iOS, macOS, Linux and Windows, the
  browser backend on the web; the platform setup (macOS network
  entitlement, the Android internet permission, libmpv on Linux).
---

# funi_audio_flutter

The native backend of `funi_audio` (see its skill for the session, the
players and the widgets). A funi Flutter app plays nothing, without it: the
default `audioBackend` of the VM is the memory one (no sound).

```dart
import 'package:funi_audio_flutter/funi_audio_flutter.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

void main() {
  funiAudioFlutter.install(); // before runApp and the AudioSession
  funiUiFlutter.runApp(const MyApp());
}
```

## The api

- `funiAudioFlutter.install()`: sets `audioBackend` to
  `createBrowserAudioBackend(assetPrefix: 'assets/')` on the web, to a
  `JustAudioBackend()` elsewhere.
- `JustAudioBackend`: one just_audio `AudioPlayer` per channel
  (`AudioSource.uri` for an url, `AudioSource.asset(key)` for an asset). No
  native player before a channel opens, none for `install()`.

## Rules

- `install()` first: an `AudioSession` created before it keeps the backend
  it had (the memory one: silence).
- The channel keeps a play asked before the sound is ready and starts it
  once it is; a `pause()` before cancels it, with no error. A seek before
  the load is the start position of the load.
- just_audio's `play()` future completes when the playback stops: the
  channel never awaits it. At the end of the sound the channel tells
  `ended` alone and pauses the player (just_audio keeps `playing` true),
  so the next play, after a seek to 0, starts again.
- The Linux and Windows plugins (`just_audio_mpv`, `just_audio_windows`)
  register through this package's dependencies, the app lists nothing.

## Platform setup

- macOS: `com.apple.security.network.client` in the entitlements of the
  app (Debug and Release) to stream an url.
- Android: `<uses-permission android:name="android.permission.INTERNET"/>`
  in `android/app/src/main/AndroidManifest.xml` to stream an url in a
  release build (Flutter's template adds it to the debug and profile
  manifests only); bundled assets need nothing.
- Linux: libmpv installed (`libmpv-dev`, `mpv`).
- Web: nothing, the browser backend; an asset is at `assets/<key>`.

## Common mistakes

- `install()` called after the `AudioSession` is created: silence on a
  native platform.
- Testing the widgets with `install()`: give the session a
  `MemoryAudioBackend` instead, no plugin call in a widget test.
- Testing a channel without a fake native player: set
  `JustAudioPlatform.instance` to a fake
  (`test/just_audio_backend_test.dart`) and mock the
  `com.ryanheise.audio_session` channel (answer true).
