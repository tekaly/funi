import 'dart:convert';
import 'dart:typed_data';

import 'package:funi_ui/funi_ui_material.dart' as funi;

/// The `data:` url of [image] (the `src` of its `<img>`): its type, or the
/// one its first bytes tell (JPEG, PNG, GIF, WebP), `image/*` otherwise
/// (the browser sniffs it).
String funiMemoryImageDataUrl(funi.MemoryImage image) {
  var type = image.mimeType ?? funiSniffImageMimeType(image.bytes);
  return 'data:$type;base64,${base64Encode(image.bytes)}';
}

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
