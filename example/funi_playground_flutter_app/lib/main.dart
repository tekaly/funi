import 'package:funi_playground/funi_playground.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// Each page at its path (`/widgets/registration`), on the web.
void main() => funiUiFlutter.runApp(
  PlaygroundApp(renderer: funiUiFlutter.name),
  urlStrategy: FuniUrlStrategy.path,
);
