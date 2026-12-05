import 'framework.dart';

/// The platform a funi app runs on: the single object a native app needs.
///
/// A renderer package exposes one (`funiUiFlutter`, `funiUiJaspr`), so the
/// native entry point of an app is one line:
///
/// ```dart
/// void main() => funiUiFlutter.runApp(const MyApp());
/// ```
///
/// Each implementation also converts a funi widget into a native widget or
/// component, to embed funi in a native app.
abstract interface class FuniUi {
  /// The name of the platform (`flutter`, `jaspr`).
  String get name;

  /// Runs [app] as the root of the native app.
  void runApp(Widget app);
}
