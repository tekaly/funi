// The png decoder of tool/parity.dart reads dart:io's zlib.
@TestOn('vm')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:funi_playground/parity.dart';
import 'package:funi_ui/funi_ui_material.dart';
import 'package:test/test.dart';

import '../tool/src/png_diff.dart';

/// A report of [boxes] and [texts] (id or characters: x, y, width,
/// height).
ParityReport _report(
  Map<String, List<double>> boxes, {
  Map<String, List<double>> texts = const {},
}) => ParityReport(
  route: '/widgets/text',
  window: const Size(1000, 900),
  origin: const Offset(0, 64),
  boxes: [
    for (final MapEntry(key: id, value: rect) in boxes.entries)
      ParityBox(id, rect[0], rect[1], rect[2], rect[3]),
  ],
  texts: [
    for (final MapEntry(key: characters, value: rect) in texts.entries)
      ParityBox(
        '$parityTextPrefix$characters',
        rect[0],
        rect[1],
        rect[2],
        rect[3],
      ),
  ],
);

/// A section `A` holding a box of [rows] rows of [columns] labels,
/// each [labelHeight] high, a section `B` under it.
ParityReport _grid({int rows = 2, int columns = 3, double labelHeight = 16}) {
  final boxHeight = rows * labelHeight;
  return _report(
    {
      'page': [0, 0, 968, 176 + boxHeight],
      'A': [0, 0, 968, 28 + boxHeight],
      'A/title': [0, 0, 100, 20],
      'A/box': [0, 28, 968, boxHeight],
      'B': [0, 48 + boxHeight, 968, 128],
      'B/box': [0, 76 + boxHeight, 968, 80],
    },
    texts: {
      for (var row = 0; row < rows; row++)
        for (var column = 0; column < columns; column++)
          'label $row $column': [
            column * 120.0,
            28 + row * labelHeight,
            100,
            labelHeight,
          ],
    },
  );
}

/// A page of two sections, each a title and a box; [boxHeight] the height
/// of the box of the first.
ParityReport _page({double boxHeight = 80, double titleX = 0}) => _report({
  'page': [0, 0, 968, 260 + boxHeight],
  'A': [0, 0, 968, 48 + boxHeight],
  'A/title': [titleX, 0, 100, 20],
  'A/box': [0, 28, 968, boxHeight],
  'B': [0, 48 + boxHeight, 968, 128],
  'B/title': [0, 48 + boxHeight, 100, 20],
  'B/box': [0, 76 + boxHeight, 968, 80],
});

/// A png of [width] x [height] rgb pixels of [color] (r, g, b), the
/// pixel at [dot] (x, y) of [dotColor]; filtered with [filter] on every
/// row.
Uint8List _png(
  int width,
  int height,
  List<int> color, {
  (int, int)? dot,
  List<int> dotColor = const [0, 0, 0],
  int filter = 0,
}) {
  final rows = BytesBuilder();
  Uint8List? previous;
  for (var y = 0; y < height; y++) {
    final row = Uint8List(width * 3);
    for (var x = 0; x < width; x++) {
      final pixel = dot == (x, y) ? dotColor : color;
      row.setRange(x * 3, x * 3 + 3, pixel);
    }
    rows.addByte(filter);
    for (var index = 0; index < row.length; index++) {
      final left = index >= 3 ? row[index - 3] : 0;
      final up = previous?[index] ?? 0;
      rows.addByte(
        switch (filter) {
              1 => row[index] - left,
              2 => row[index] - up,
              _ => row[index],
            } &
            0xFF,
      );
    }
    previous = row;
  }
  Uint8List chunk(String type, List<int> data) {
    final length = ByteData(4)..setUint32(0, data.length);
    // The crc is not read by the decoder.
    return Uint8List.fromList([
      ...length.buffer.asUint8List(),
      ...type.codeUnits,
      ...data,
      0,
      0,
      0,
      0,
    ]);
  }

  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  return Uint8List.fromList([
    137,
    80,
    78,
    71,
    13,
    10,
    26,
    10,
    ...chunk('IHDR', header.buffer.asUint8List()),
    ...chunk('IDAT', ZLibEncoder().convert(rows.takeBytes())),
    ...chunk('IEND', const []),
  ]);
}

void main() {
  group('parity mode', () {
    test('asked by the url, its settings', () {
      expect(PlaygroundParity.fromUri(Uri.parse('/widgets/text')), isNull);
      final parity = PlaygroundParity.fromUri(
        Uri.parse('/widgets/text?parity&lang=fr&theme=dark'),
      )!;
      expect(parity.settings.language, 'fr');
      expect(parity.settings.themeMode, ThemeMode.dark);
      expect(parity.settings.preset, 'baseline');
      final plain = PlaygroundParity.fromUri(Uri.parse('/?parity'))!;
      expect(plain.settings.language, 'en');
      expect(plain.settings.themeMode, ThemeMode.light);
    });

    test('a report: printed on a line, read back', () {
      final texts = _grid();
      expect(ParityReport.fromLine(texts.toLine())!.toJson(), texts.toJson());
      expect(texts.toJson()['texts'], hasLength(6));
      final report = _page();
      final line = report.toLine();
      expect(line, startsWith(parityReportPrefix));
      final read = ParityReport.fromLine(line)!;
      expect(read.toJson(), report.toJson());
      expect(read.pageHeight, 340);
      expect(read.boxes[2].parentId, 'A');
      expect(read.boxes[1].parentId, isNull);
      expect(ParityReport.fromLine('another line'), isNull);
    });
  });

  group('texts', () {
    test('their characters', () {
      expect(parityTextCharacters('  Hello\n  world '), 'Hello world');
      // An icon glyph, a widget placeholder.
      expect(parityTextCharacters('\uE5CA Done\uFFFC'), 'Done');
      expect(parityTextCharacters('\uE5CA'), isEmpty);
      expect(parityTextCharacters('\u{F0555} Menu'), 'Menu');
      final long = parityTextCharacters('x' * 60);
      expect(long, hasLength(48));
      expect(long, endsWith('…'));
    });

    test('their lines: the boxes overlapping on one', () {
      expect(parityLineCount([], []), 0);
      // A word, a code span a little higher and lower: one line.
      expect(parityLineCount([10, 8], [30, 32]), 1);
      // Two lines, given in any order.
      expect(parityLineCount([30, 10, 8], [50, 30, 32]), 2);
    });

    test('in the page: the frame and the empty ones left out', () {
      final texts = parityPageTexts(
        const [
          ParityBox('Title of the bar', 16, 20, 200, 24),
          ParityBox('Hello', 10, 100, 40, 20),
          ParityBox('', 10, 130, 40, 20),
          ParityBox('Zero', 10, 160, 0, 20),
          ParityBox('Hello', 10, 200, 40, 20),
          ParityBox('Below', 10, 2000, 40, 20),
        ],
        const Offset(0, 64),
        const Size(968, 800),
      );
      expect(
        [for (final text in texts) text.toString()],
        [
          '${parityTextPrefix}Hello 10,36 40x20',
          '${parityTextPrefix}Hello#2 10,136 40x20',
        ],
      );
    });

    test('a text taller: the text alone, its box a knock-on', () {
      final reference = _grid(rows: 1, columns: 1);
      final other = _report(
        {
          for (final box in reference.boxes)
            box.id: [
              box.x,
              box.y + (box.id.startsWith('B') ? 4 : 0),
              box.width,
              box.height +
                  (const {'page', 'A', 'A/box'}.contains(box.id) ? 4 : 0),
            ],
        },
        texts: {
          'label 0 0': [0, 28, 100, 20],
        },
      );
      final differences = compareParityReports(reference, other);
      expect(
        [for (final d in differences) d.id],
        ['${parityTextPrefix}label 0 0'],
      );
      expect(differences.single.dy, 4);
    });

    test('rows of texts taller: the texts, not their box', () {
      final differences = compareParityReports(
        _grid(),
        _grid(labelHeight: 18),
        knockOn: true,
      );
      // Each of the 6 labels 2 taller, the box 4 (2 rows): the box,
      // the labels of the second row moved, the section under it are
      // knock-ons.
      expect(
        {
          for (final d in differences)
            if (!d.knockOn) d.id,
        },
        {
          for (var row = 0; row < 2; row++)
            for (var column = 0; column < 3; column++)
              '${parityTextPrefix}label $row $column',
        },
      );
      expect({
        for (final d in differences)
          if (d.knockOn) d.id,
      }, containsAll(['A/box', 'A', 'page', 'B']));
    });

    test('small changes adding up: the box', () {
      // 30 rows of labels 0.05 shorter: each within the tolerance, the
      // box 1.5 shorter.
      final differences = compareParityReports(
        _grid(rows: 30),
        _grid(rows: 30, labelHeight: 15.95),
      );
      final ids = [for (final d in differences) d.id];
      expect(ids, contains('A/box'));
      expect(ids.where((id) => id.startsWith(parityTextPrefix)), isNotEmpty);
      expect(
        differences.firstWhere((d) => d.id == 'A/box').dy,
        closeTo(-1.5, 0.001),
      );
    });

    test('a text on one side only: apart, no difference', () {
      final reference = _grid();
      final other = _report(
        {
          for (final box in reference.boxes)
            box.id: [box.x, box.y, box.width, box.height],
        },
        texts: {
          for (final text in reference.texts)
            if (text.id != '${parityTextPrefix}label 1 2')
              text.id.substring(parityTextPrefix.length): [
                text.x,
                text.y,
                text.width,
                text.height,
              ],
          'tooltip': [0, 0, 50, 20],
        },
      );
      expect(compareParityReports(reference, other), isEmpty);
      final apart = parityTextsApart(reference, other);
      expect(apart.referenceOnly, ['${parityTextPrefix}label 1 2']);
      expect(apart.otherOnly, ['${parityTextPrefix}tooltip']);
    });
  });

  group('compareParityReports', () {
    test('the same boxes, or within the tolerance', () {
      expect(compareParityReports(_page(), _page()), isEmpty);
      expect(compareParityReports(_page(), _page(boxHeight: 81)), isEmpty);
    });

    test('a box taller: the box alone, the rest knock-ons', () {
      final differences = compareParityReports(_page(), _page(boxHeight: 84));
      expect([for (final d in differences) d.id], ['A/box']);
      expect(differences.single.kind, ParityDifferenceKind.size);
      expect(differences.single.dy, 4);
      final all = compareParityReports(
        _page(),
        _page(boxHeight: 84),
        knockOn: true,
      );
      // The section and the page around it are taller, the next section
      // lower, by the same height: knock-ons.
      expect(
        {for (final d in all) d.id: d.knockOn},
        {'A/box': false, 'A': true, 'page': true, 'B': true},
      );
    });

    test('a box moved in its section', () {
      final differences = compareParityReports(_page(), _page(titleX: 8));
      expect(differences.single.id, 'A/title');
      expect(differences.single.kind, ParityDifferenceKind.position);
      expect(differences.single.dx, 8);
    });

    test('a box on one side only', () {
      final reference = _page();
      final other = _report({
        for (final box in reference.boxes)
          if (box.id != 'B/box') box.id: [box.x, box.y, box.width, box.height],
        'C': [0, 400, 10, 10],
      });
      final differences = compareParityReports(reference, other);
      expect(
        {for (final d in differences) d.id: d.kind},
        {
          'B/box': ParityDifferenceKind.missing,
          'C': ParityDifferenceKind.extra,
        },
      );
    });
  });

  group('png pixels', () {
    for (final filter in [0, 1, 2]) {
      test('decoded, filter $filter', () {
        final pixels = PngPixels.decode(
          _png(3, 2, [10, 20, 30], dot: (1, 1), filter: filter),
        );
        expect((pixels.width, pixels.height, pixels.channels), (3, 2, 3));
        expect(pixels.data.sublist(0, 3), [10, 20, 30]);
        expect(pixels.data.sublist(12, 15), [0, 0, 0]);
      });
    }

    test('the share of the pixels that differ', () {
      final white = PngPixels.decode(_png(4, 5, [255, 255, 255]));
      final dotted = PngPixels.decode(_png(4, 5, [255, 255, 255], dot: (2, 3)));
      final taller = PngPixels.decode(_png(4, 10, [255, 255, 255]));
      expect(pixelDifference(white, white), 0);
      expect(pixelDifference(white, dotted), 1 / 20);
      // Half of the taller one is not covered by the other.
      expect(pixelDifference(white, taller), 0.5);
      expect(
        () => PngPixels.decode(Uint8List.fromList([1, 2, 3])),
        throwsFormatException,
      );
    });
  });
}
