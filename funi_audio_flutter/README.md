# funi_audio_flutter

The native backend of [funi_audio](../funi_audio): it plays the sounds of a
funi Flutter app with [just_audio](https://pub.dev/packages/just_audio), on
Android, iOS, macOS, Linux and Windows. On the web it uses the browser
backend of funi_audio (an audio element, no plugin code).

One of the packages of [funi](https://github.com/tekaly/funi).
Experimental, not on pub.dev.

## Setup

```yaml
dependencies:
  funi_audio:
    git:
      url: https://github.com/tekaly/funi
      path: funi_audio
  funi_audio_flutter:
    git:
      url: https://github.com/tekaly/funi
      path: funi_audio_flutter
```

## Use

Call `funiAudioFlutter.install()` before `runApp`, and before the
`AudioSession` is created (a session without a backend takes the one
installed).

```dart
import 'package:funi_audio_flutter/funi_audio_flutter.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

void main() {
  funiAudioFlutter.install();
  funiUiFlutter.runApp(const MyApp());
}
```

The rest is funi_audio: one `AudioSession` in an `AudioScope` above the
router, the players and the blocks of the track.

- An `AudioSource.url` streams with http `Range` requests.
- An `AudioSource.asset` is read from the bundle of the app, or of a
  package (`AudioSource.asset('audio/intro.mp3', package: 'my_sounds')`).
- One just_audio `AudioPlayer` per channel; a channel opens at the first
  play, so a feed of rows creates none.

## Platforms

- **macOS**: streaming an url needs the entitlement
  `com.apple.security.network.client` in `macos/Runner/DebugProfile.entitlements`
  and `Release.entitlements`.
- **Linux**: `just_audio_mpv` needs libmpv installed on the machine
  (`sudo apt install libmpv-dev mpv`).
- **Windows**: `just_audio_windows`, nothing to install.
- **Android**: streaming an `AudioSource.url` in a release build needs
  `<uses-permission android:name="android.permission.INTERNET"/>` in
  `android/app/src/main/AndroidManifest.xml` (Flutter's template adds it to
  the debug and profile manifests only). An http (not https) url needs the
  cleartext rules of the platform. Bundled assets need nothing.
- **iOS**: nothing to add; an http (not https) url needs the cleartext
  rules of the platform (App Transport Security).
- **Web**: the browser backend. `install()` reads an asset at
  `assets/<key>`, where Flutter web serves it.

Not covered: playback in the background and the lock screen controls.

## Tests

The widgets are tested on the memory backend of funi_audio
(`AudioSession(backend: MemoryAudioBackend())`): no plugin is called. The
backend itself runs on a fake native player
(`just_audio_platform_interface`) in `test/just_audio_backend_test.dart`;
the sound itself is checked by hand on each platform.
