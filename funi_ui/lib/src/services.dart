/// Flutter's platform services used by apps: the clipboard. Each renderer
/// sets [funiPlatformServices] (Flutter's own services, the browser's);
/// without one (a test on the VM) the clipboard is kept in memory.
library;

/// The text of the clipboard, as Flutter's `ClipboardData`.
class ClipboardData {
  /// Creates clipboard data holding [text].
  const ClipboardData({required String this.text});

  /// The text, plain.
  final String? text;
}

/// The system clipboard, as Flutter's `Clipboard`.
///
/// ```dart
/// await Clipboard.setData(ClipboardData(text: secret));
/// ```
///
/// In a browser the copy needs the page in front and a user gesture (call
/// it from a tap); it throws when the browser refuses it.
abstract final class Clipboard {
  /// The plain text format, the only one funi knows.
  static const kTextPlain = 'text/plain';

  /// Puts [data] in the clipboard.
  static Future<void> setData(ClipboardData data) =>
      funiPlatformServices.setClipboardText(data.text ?? '');

  /// The text of the clipboard, null when it has none (or the platform
  /// does not tell).
  static Future<ClipboardData?> getData(String format) async {
    final text = await funiPlatformServices.getClipboardText();
    return text == null ? null : ClipboardData(text: text);
  }

  /// Whether the clipboard has text.
  static Future<bool> hasStrings() async =>
      (await funiPlatformServices.getClipboardText())?.isNotEmpty ?? false;
}

/// The platform side of the services, for the renderers.
abstract interface class FuniPlatformServices {
  /// Puts [text] in the clipboard.
  Future<void> setClipboardText(String text);

  /// The text of the clipboard, null when unknown.
  Future<String?> getClipboardText();
}

/// The services kept in memory: the default, and tests.
class FuniMemoryPlatformServices implements FuniPlatformServices {
  /// The clipboard.
  String? clipboardText;

  @override
  Future<void> setClipboardText(String text) async {
    clipboardText = text;
  }

  @override
  Future<String?> getClipboardText() async => clipboardText;
}

/// The services of the platform the app runs on, set by its renderer.
FuniPlatformServices funiPlatformServices = FuniMemoryPlatformServices();
