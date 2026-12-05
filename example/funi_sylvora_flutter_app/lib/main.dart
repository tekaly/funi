import 'package:funi_sylvora/funi_sylvora.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// Each screen at its path (`/actualites`), on the web.
void main() =>
    funiUiFlutter.runApp(const SylvoraApp(), urlStrategy: FuniUrlStrategy.path);
