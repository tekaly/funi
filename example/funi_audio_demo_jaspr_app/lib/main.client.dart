import 'package:funi_audio_demo/funi_audio_demo.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';

/// Each page at its path (`/t/example1_8s`); the sounds are the assets of
/// `playlr_asset_example`, played by the browser backend (the default on
/// the web).
void main() =>
    funiUiJaspr.runApp(const AudioDemoApp(), urlStrategy: FuniUrlStrategy.path);
