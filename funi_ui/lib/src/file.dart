import 'dart:typed_data';

import 'services.dart';

/// A file chosen or dropped by the user, or bytes to save, as cross_file's
/// `XFile` (the part funi needs): its [name], its [mimeType], its bytes.
///
/// A renderer gives the files of its platform (Flutter: cross_file's;
/// html: the browser's `File`); [XFile.fromData] holds bytes in memory.
abstract class XFile {
  /// For the renderers: a file of their platform.
  XFile.platform();

  /// A file of [bytes] in memory, named [name] (empty when not given).
  factory XFile.fromData(Uint8List bytes, {String? name, String? mimeType}) =
      _DataXFile;

  /// The name of the file, without its folder.
  String get name;

  /// The type of its content (`image/png`), null when unknown.
  String? get mimeType;

  /// The size of the file, in bytes.
  Future<int> length();

  /// The content of the file.
  Future<Uint8List> readAsBytes();

  @override
  String toString() => 'XFile($name${mimeType == null ? '' : ', $mimeType'})';
}

class _DataXFile extends XFile {
  _DataXFile(this._bytes, {String? name, this.mimeType})
    : name = name ?? '',
      super.platform();

  final Uint8List _bytes;

  @override
  final String name;

  @override
  final String? mimeType;

  @override
  Future<int> length() async => _bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;
}

/// A kind of file a dialog accepts, as file_selector's `XTypeGroup`.
class XTypeGroup {
  /// Creates a group of file types.
  const XTypeGroup({
    this.label,
    this.extensions,
    this.mimeTypes,
    this.uniformTypeIdentifiers,
    this.webWildCards,
  });

  /// The name of the group, shown by some dialogs.
  final String? label;

  /// The extensions, without the dot (`png`).
  final List<String>? extensions;

  /// The mime types (`image/png`).
  final List<String>? mimeTypes;

  /// The Apple types (`public.png`), for macOS and iOS.
  final List<String>? uniformTypeIdentifiers;

  /// The wild cards of the web (`image/*`).
  final List<String>? webWildCards;

  /// Whether the group accepts any file (nothing given).
  bool get allowsAny =>
      (extensions?.isEmpty ?? true) &&
      (mimeTypes?.isEmpty ?? true) &&
      (uniformTypeIdentifiers?.isEmpty ?? true) &&
      (webWildCards?.isEmpty ?? true);
}

/// Asks the user for a file to open, as file_selector's `openFile`: null
/// when no file was chosen.
///
/// Flutter: file_selector's dialog. html: the file input of the browser;
/// call it from a tap (a browser opens it from a user action only).
Future<XFile?> openFile({
  List<XTypeGroup> acceptedTypeGroups = const [],
  String? initialDirectory,
  String? confirmButtonText,
}) => funiPlatformServices.openFile(
  acceptedTypeGroups: acceptedTypeGroups,
  initialDirectory: initialDirectory,
  confirmButtonText: confirmButtonText,
);

/// Saves [file] where the user says (funi's, no Flutter equivalent): false
/// when nothing was saved.
///
/// Flutter: file_selector's `getSaveLocation` (desktop) then the bytes
/// written there; on the web, a download. html: a download of the browser,
/// named [XFile.name] (no dialog: the browser may ask where).
Future<bool> saveFile(
  XFile file, {
  List<XTypeGroup> acceptedTypeGroups = const [],
  String? confirmButtonText,
}) => funiPlatformServices.saveFile(
  file,
  acceptedTypeGroups: acceptedTypeGroups,
  confirmButtonText: confirmButtonText,
);
