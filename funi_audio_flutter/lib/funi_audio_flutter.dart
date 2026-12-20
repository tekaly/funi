/// The native backend of funi_audio: `funiAudioFlutter.install()` before
/// `runApp` plays the sounds of a funi Flutter app with just_audio.
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:funi_audio/funi_audio_backend.dart';

import 'src/just_audio_backend.dart';

export 'src/just_audio_backend.dart' show JustAudioBackend;

/// The install of the Flutter backend of funi_audio.
final funiAudioFlutter = FuniAudioFlutter._();

/// What [funiAudioFlutter] does.
class FuniAudioFlutter {
  FuniAudioFlutter._();

  /// Sets [audioBackend], to call before `runApp`.
  ///
  /// On the web the browser backend (no plugin code, an asset is read at
  /// `assets/<key>`), elsewhere [JustAudioBackend]. A session created
  /// afterwards without a backend uses it.
  void install() {
    audioBackend = kIsWeb
        ? createBrowserAudioBackend(assetPrefix: 'assets/')!
        : JustAudioBackend();
  }
}
