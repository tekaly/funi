import 'package:funi_playground/funi_playground.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// Each page at its path (`/widgets/registration`), on the web; the
/// parity mode with `?parity` in the url (`tool/parity.dart` of
/// funi_playground).
void main() => funiUiFlutter.runApp(
  PlaygroundApp(
    renderer: funiUiFlutter.name,
    parity: PlaygroundParity.fromUri(Uri.base),
  ),
  urlStrategy: FuniUrlStrategy.path,
);
