/// The pixels that differ between two screenshots: a png decoder for what
/// Chrome captures (8 bits a channel, rgb or rgba, not interlaced), on
/// `dart:io`'s zlib.
library;

import 'dart:io';
import 'dart:typed_data';

/// The pixels of a png: [width] x [height], [channels] bytes each (3: rgb,
/// 4: rgba), row by row.
class PngPixels {
  /// Creates the pixels.
  PngPixels(this.width, this.height, this.channels, this.data);

  /// Decodes [bytes]: 8 bits a channel, rgb (2) or rgba (6), not
  /// interlaced; throws a [FormatException] otherwise.
  factory PngPixels.decode(Uint8List bytes) {
    const signature = [137, 80, 78, 71, 13, 10, 26, 10];
    for (var index = 0; index < signature.length; index++) {
      if (bytes.length <= index || bytes[index] != signature[index]) {
        throw const FormatException('not a png');
      }
    }
    final view = ByteData.sublistView(bytes);
    var width = 0;
    var height = 0;
    var channels = 0;
    final compressed = BytesBuilder(copy: false);
    var offset = 8;
    while (offset + 8 <= bytes.length) {
      final length = view.getUint32(offset);
      final type = String.fromCharCodes(bytes, offset + 4, offset + 8);
      final start = offset + 8;
      switch (type) {
        case 'IHDR':
          width = view.getUint32(start);
          height = view.getUint32(start + 4);
          final depth = bytes[start + 8];
          final colorType = bytes[start + 9];
          final interlace = bytes[start + 12];
          channels = switch (colorType) {
            2 => 3,
            6 => 4,
            _ => 0,
          };
          if (depth != 8 || channels == 0 || interlace != 0) {
            throw FormatException(
              'png not handled: depth $depth, color type $colorType, '
              'interlace $interlace',
            );
          }
        case 'IDAT':
          compressed.add(Uint8List.sublistView(bytes, start, start + length));
        case 'IEND':
          offset = bytes.length;
          continue;
      }
      // The data, then its crc.
      offset = start + length + 4;
    }
    final raw = ZLibDecoder().convert(compressed.takeBytes());
    final stride = width * channels;
    final data = Uint8List(stride * height);
    var input = 0;
    for (var row = 0; row < height; row++) {
      final filter = raw[input++];
      final out = row * stride;
      final previous = out - stride;
      for (var index = 0; index < stride; index++) {
        final value = raw[input++];
        final left = index >= channels ? data[out + index - channels] : 0;
        final up = row > 0 ? data[previous + index] : 0;
        final upLeft = row > 0 && index >= channels
            ? data[previous + index - channels]
            : 0;
        data[out + index] = switch (filter) {
          0 => value,
          1 => value + left,
          2 => value + up,
          3 => value + ((left + up) >> 1),
          4 => value + _paeth(left, up, upLeft),
          _ => throw FormatException('png filter $filter'),
        };
      }
    }
    return PngPixels(width, height, channels, data);
  }

  /// The width, in pixels.
  final int width;

  /// The height, in pixels.
  final int height;

  /// The bytes of a pixel: 3 (rgb) or 4 (rgba).
  final int channels;

  /// The channels of the pixels, row by row.
  final Uint8List data;
}

int _paeth(int left, int up, int upLeft) {
  final estimate = left + up - upLeft;
  final toLeft = (estimate - left).abs();
  final toUp = (estimate - up).abs();
  final toUpLeft = (estimate - upLeft).abs();
  if (toLeft <= toUp && toLeft <= toUpLeft) {
    return left;
  }
  return toUp <= toUpLeft ? up : upLeft;
}

/// The share of the pixels of [a] and [b] (0 to 1) whose red, green or
/// blue differ by more than [threshold] (of 255), over the area both
/// cover; the pixels of the larger one outside it count as different.
double pixelDifference(PngPixels a, PngPixels b, {int threshold = 48}) {
  final width = a.width < b.width ? a.width : b.width;
  final height = a.height < b.height ? a.height : b.height;
  var different = 0;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final ia = (y * a.width + x) * a.channels;
      final ib = (y * b.width + x) * b.channels;
      for (var channel = 0; channel < 3; channel++) {
        if ((a.data[ia + channel] - b.data[ib + channel]).abs() > threshold) {
          different++;
          break;
        }
      }
    }
  }
  final total =
      (a.width > b.width ? a.width : b.width) *
      (a.height > b.height ? a.height : b.height);
  return total == 0 ? 0 : (different + total - width * height) / total;
}
