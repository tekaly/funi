import 'dart:convert';
import 'dart:typed_data';

import 'package:funi_ui/funi_ui_material.dart' as funi;

/// The `data:` url of [image] (the `src` of its `<img>`): its type, or the
/// one its first bytes tell (JPEG, PNG, GIF, WebP), `image/*` otherwise
/// (the browser sniffs it).
///
/// Kept per bytes: a rebuild (a drag over the image) does not encode them
/// again, and the same string leaves the element as it is.
String funiMemoryImageDataUrl(funi.MemoryImage image) {
  final bytes = image.bytes;
  final type = image.mimeType ?? funiSniffImageMimeType(bytes);
  final cached = _dataUrls[bytes];
  if (cached != null && cached.type == type) {
    return cached.url;
  }
  final url = 'data:$type;base64,${base64Encode(bytes)}';
  _dataUrls[bytes] = (type: type, url: url);
  return url;
}

final _dataUrls = Expando<({String type, String url})>();

/// The image type of [bytes] from their signature, `image/*` when unknown.
String funiSniffImageMimeType(Uint8List bytes) {
  bool startsWith(List<int> prefix, [int offset = 0]) {
    if (bytes.length < offset + prefix.length) {
      return false;
    }
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[offset + i] != prefix[i]) {
        return false;
      }
    }
    return true;
  }

  if (startsWith([0xFF, 0xD8, 0xFF])) {
    return 'image/jpeg';
  }
  if (startsWith([0x89, 0x50, 0x4E, 0x47])) {
    return 'image/png';
  }
  if (startsWith([0x47, 0x49, 0x46, 0x38])) {
    return 'image/gif';
  }
  // RIFF....WEBP
  if (startsWith([0x52, 0x49, 0x46, 0x46]) &&
      startsWith([0x57, 0x45, 0x42, 0x50], 8)) {
    return 'image/webp';
  }
  return 'image/*';
}
