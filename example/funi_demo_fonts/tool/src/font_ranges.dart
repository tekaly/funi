/// The characters of a font file (its `cmap`) and the css unicode ranges
/// of its web subsets: tool/web_fonts.dart cuts the subsets, the tests
/// check that they cover every character of the TTF files.
library;

import 'dart:typed_data';

/// The subsets of Google Fonts for the latin script (as its css api serves
/// them), then everything else the font has.
const latinUnicodeRange =
    'U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, '
    'U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, '
    'U+2193, U+2212, U+2215, U+FEFF, U+FFFD';

/// Google Fonts' latin-ext subset.
const latinExtUnicodeRange =
    'U+0100-02BA, U+02BD-02C5, U+02C7-02CC, U+02CE-02D7, U+02DD-02FF, '
    'U+0304, U+0308, U+0329, U+1D00-1DBF, U+1E00-1E9F, U+1EF2-1EFF, U+2020, '
    'U+20A0-20AB, U+20AD-20C0, U+2113, U+2C60-2C7F, U+A720-A7FF';

/// An inclusive range of code points.
typedef CodeRange = ({int start, int end});

/// The ranges of a css `unicode-range` (`U+0000-00FF, U+0131`).
List<CodeRange> parseUnicodeRange(String text) => [
  for (final part in text.split(','))
    if (part.trim().isNotEmpty)
      () {
        final bounds = part.trim().substring(2).split('-');
        final start = int.parse(bounds.first, radix: 16);
        return (
          start: start,
          end: bounds.length > 1 ? int.parse(bounds[1], radix: 16) : start,
        );
      }(),
];

/// [ranges] as css: `U+0900-097F, U+25CC`.
String formatUnicodeRange(Iterable<CodeRange> ranges) =>
    [for (final range in ranges) _formatRange(range)].join(', ');

String _formatRange(CodeRange range) => range.start == range.end
    ? 'U+${_hex(range.start)}'
    : 'U+${_hex(range.start)}-${_hex(range.end)}';

String _hex(int code) => code.toRadixString(16).toUpperCase().padLeft(4, '0');

/// Whether [code] is in one of [ranges].
bool inRanges(int code, List<CodeRange> ranges) =>
    ranges.any((range) => code >= range.start && code <= range.end);

/// The code points of [codes] as ranges, a gap filled when it holds none
/// of [avoid] and is at most [maxGap] long (shorter css; the browser
/// downloads the file for a character of a gap, finds no glyph and falls
/// back, as for any character the font lacks).
List<CodeRange> compactRanges(
  Iterable<int> codes, {
  List<CodeRange> avoid = const [],
  int maxGap = 0x80,
}) {
  final sorted = codes.toSet().toList()..sort();
  final ranges = <CodeRange>[];
  for (final code in sorted) {
    if (ranges.isNotEmpty) {
      final last = ranges.last;
      final gap = code - last.end - 1;
      final canFill =
          gap <= 0 ||
          (gap <= maxGap &&
              !avoid.any(
                (range) => range.start <= code - 1 && range.end >= last.end + 1,
              ));
      if (canFill) {
        ranges[ranges.length - 1] = (start: last.start, end: code);
        continue;
      }
    }
    ranges.add((start: code, end: code));
  }
  return ranges;
}

/// The code points a TrueType or OpenType [font] maps to a glyph (its
/// `cmap`: the Unicode subtable, format 12 or 4).
Set<int> fontCodePoints(Uint8List font) {
  final data = ByteData.sublistView(font);
  final tables = data.getUint16(4);
  int? cmap;
  for (var i = 0; i < tables; i++) {
    final record = 12 + i * 16;
    final tag = String.fromCharCodes(font, record, record + 4);
    if (tag == 'cmap') {
      cmap = data.getUint32(record + 8);
    }
  }
  if (cmap == null) {
    throw const FormatException('no cmap table');
  }
  // The subtables: Windows full Unicode (3, 10) first, then BMP.
  int? best;
  var bestRank = -1;
  final count = data.getUint16(cmap + 2);
  for (var i = 0; i < count; i++) {
    final record = cmap + 4 + i * 8;
    final platform = data.getUint16(record);
    final encoding = data.getUint16(record + 2);
    final offset = cmap + data.getUint32(record + 4);
    final format = data.getUint16(offset);
    final rank = switch ((platform, encoding, format)) {
      (3, 10, 12) || (0, 4, 12) || (0, 6, 12) => 2,
      (3, 1, 4) || (0, _, 4) => 1,
      _ => -1,
    };
    if (rank > bestRank) {
      best = offset;
      bestRank = rank;
    }
  }
  if (best == null) {
    throw const FormatException('no Unicode cmap subtable');
  }
  final codes = <int>{};
  if (data.getUint16(best) == 12) {
    final groups = data.getUint32(best + 12);
    for (var i = 0; i < groups; i++) {
      final group = best + 16 + i * 12;
      final start = data.getUint32(group);
      final end = data.getUint32(group + 4);
      final glyph = data.getUint32(group + 8);
      for (var code = start; code <= end; code++) {
        if (glyph + code - start != 0) {
          codes.add(code);
        }
      }
    }
    return codes;
  }
  // Format 4: segments of the BMP.
  final segments = data.getUint16(best + 6) ~/ 2;
  final ends = best + 14;
  final starts = ends + segments * 2 + 2;
  final deltas = starts + segments * 2;
  final rangeOffsets = deltas + segments * 2;
  for (var i = 0; i < segments; i++) {
    final start = data.getUint16(starts + i * 2);
    final end = data.getUint16(ends + i * 2);
    final delta = data.getUint16(deltas + i * 2);
    final rangeOffset = data.getUint16(rangeOffsets + i * 2);
    for (var code = start; code <= end && code != 0xFFFF; code++) {
      int glyph;
      if (rangeOffset == 0) {
        glyph = (code + delta) & 0xFFFF;
      } else {
        final at = rangeOffsets + i * 2 + rangeOffset + (code - start) * 2;
        glyph = data.getUint16(at);
        if (glyph != 0) {
          glyph = (glyph + delta) & 0xFFFF;
        }
      }
      if (glyph != 0) {
        codes.add(code);
      }
    }
  }
  return codes;
}
