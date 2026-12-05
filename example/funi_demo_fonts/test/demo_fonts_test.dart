// The woff2 subsets of the html (tool/web_fonts.dart): they exist, they
// cover every character of their TTF file (the list is up to date with the
// files), the latin ones are small.
@TestOn('vm')
library;

import 'dart:io';

import 'package:funi_demo_fonts/funi_demo_fonts.dart';
import 'package:test/test.dart';

import '../tool/src/font_ranges.dart';

/// The file of a package asset key.
File _file(String asset) =>
    File('lib/${asset.substring('packages/funi_demo_fonts/'.length)}');

void main() {
  final latin = parseUnicodeRange(latinUnicodeRange);
  final latinExt = parseUnicodeRange(latinExtUnicodeRange);

  for (final font in demoFonts) {
    final name = font.asset.split('/').last;
    test('$name: its web subsets', () {
      expect(font.web.map((web) => web.asset.split('/').last), [
        name.replaceAll('.ttf', '.latin.woff2'),
        name.replaceAll('.ttf', '.latin-ext.woff2'),
        name.replaceAll('.ttf', '.rest.woff2'),
      ]);
      expect(font.web.first.unicodeRange, latinUnicodeRange);
      expect(font.web[1].unicodeRange, latinExtUnicodeRange);
      for (final web in font.web) {
        final bytes = _file(web.asset).readAsBytesSync();
        expect(String.fromCharCodes(bytes.take(4)), 'wOF2', reason: web.asset);
      }
      // English and French: one small file a weight.
      expect(_file(font.web.first.asset).lengthSync(), lessThan(20 * 1024));

      final codes = fontCodePoints(_file(font.asset).readAsBytesSync());
      final declared = [
        for (final web in font.web) ...parseUnicodeRange(web.unicodeRange!),
      ];
      final missing = codes.where((code) => !inRanges(code, declared));
      expect(missing, isEmpty, reason: 'run tool/web_fonts.dart');
      // The rest: none of the latin characters (they would download it).
      final rest = parseUnicodeRange(font.web.last.unicodeRange!);
      for (final range in rest) {
        for (var code = range.start; code <= range.end; code++) {
          expect(inRanges(code, latin) || inRanges(code, latinExt), isFalse);
        }
      }
    });
  }

  test('ranges: parse, format, compact', () {
    expect(parseUnicodeRange('U+0000-00FF, U+0131'), [
      (start: 0, end: 0xFF),
      (start: 0x131, end: 0x131),
    ]);
    expect(
      formatUnicodeRange(compactRanges([0x900, 0x901, 0x905, 0x25CC])),
      'U+0900-0905, U+25CC',
    );
    // A gap holding a character to avoid stays a gap.
    expect(
      formatUnicodeRange(
        compactRanges([0x2210, 0x2216], avoid: [(start: 0x2212, end: 0x2212)]),
      ),
      'U+2210, U+2216',
    );
  });
}
