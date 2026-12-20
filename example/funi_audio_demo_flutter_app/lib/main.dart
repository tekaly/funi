import 'package:funi_audio_demo/funi_audio_demo.dart';
import 'package:funi_audio_flutter/funi_audio_flutter.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// Each page at its path (`/t/soundhelix_song_30s`), on the web.
void main() {
  // Before the session (created by the app): it takes the backend installed.
  funiAudioFlutter.install();
  funiUiFlutter.runApp(const AudioDemoApp(), urlStrategy: FuniUrlStrategy.path);
}
