/// Flutter's platform services used by apps: the clipboard, and
/// url_launcher's `launchUrl`. Each renderer
/// sets [funiPlatformServices] (Flutter's own services, the browser's);
/// without one (a test on the VM) the clipboard is kept in memory.
library;

import 'file.dart';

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

  /// Opens [url] (see [launchUrl], which refuses the unsafe ones first);
  /// false when nothing opened it.
  Future<bool> launchUrl(Uri url, {String? webOnlyWindowName});

  /// Asks for a file to open (see [openFile]); null when none was chosen.
  Future<XFile?> openFile({
    List<XTypeGroup> acceptedTypeGroups = const [],
    String? initialDirectory,
    String? confirmButtonText,
  });

  /// Saves [file] where the user says (see [saveFile]); false when nothing
  /// was saved.
  Future<bool> saveFile(
    XFile file, {
    List<XTypeGroup> acceptedTypeGroups = const [],
    String? confirmButtonText,
  });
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

  /// The urls opened, oldest first.
  final launchedUrls = <Uri>[];

  /// Keeps [url] in [launchedUrls], opens nothing: true.
  @override
  Future<bool> launchUrl(Uri url, {String? webOnlyWindowName}) async {
    launchedUrls.add(url);
    return true;
  }

  /// The files the next calls of [openFile] return, first first; null
  /// (nothing chosen) once empty.
  final filesToOpen = <XFile?>[];

  /// Returns the first of [filesToOpen].
  @override
  Future<XFile?> openFile({
    List<XTypeGroup> acceptedTypeGroups = const [],
    String? initialDirectory,
    String? confirmButtonText,
  }) async => filesToOpen.isEmpty ? null : filesToOpen.removeAt(0);

  /// The files saved, oldest first.
  final savedFiles = <XFile>[];

  /// Keeps [file] in [savedFiles]: true.
  @override
  Future<bool> saveFile(
    XFile file, {
    List<XTypeGroup> acceptedTypeGroups = const [],
    String? confirmButtonText,
  }) async {
    savedFiles.add(file);
    return true;
  }
}

/// Opens [url], as url_launcher's `launchUrl`: the browser of the device
/// (Flutter), a new tab without access to the page (html; `mailto:` and
/// `tel:` in the page, as url_launcher on the web). [webOnlyWindowName]
/// names the window on the web (`_self`: the page itself). A `javascript:`
/// url is refused (false), as url_launcher does on the web: a link of a
/// text written by someone else must not run code in the page. False when
/// nothing opened it.
Future<bool> launchUrl(Uri url, {String? webOnlyWindowName}) async {
  if (url.scheme.toLowerCase() == 'javascript') {
    return false;
  }
  return funiPlatformServices.launchUrl(
    url,
    webOnlyWindowName: webOnlyWindowName,
  );
}

/// The services of the platform the app runs on, set by its renderer.
FuniPlatformServices funiPlatformServices = FuniMemoryPlatformServices();
