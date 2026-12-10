import 'dart:typed_data';

import 'package:funi_ui/file_selector.dart';
import 'package:funi_ui/funi_ui.dart' show Offset;
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui/services.dart';
import 'package:funi_ui/url_launcher.dart';
import 'package:test/test.dart';

void main() {
  test('the clipboard, in memory without a renderer', () async {
    final services = funiPlatformServices;
    addTearDown(() => funiPlatformServices = services);
    funiPlatformServices = FuniMemoryPlatformServices();
    expect(await Clipboard.hasStrings(), isFalse);
    expect(await Clipboard.getData(Clipboard.kTextPlain), isNull);
    await Clipboard.setData(const ClipboardData(text: 'a secret'));
    expect(await Clipboard.hasStrings(), isTrue);
    expect((await Clipboard.getData(Clipboard.kTextPlain))?.text, 'a secret');
  });

  test('launchUrl: through the platform, javascript refused', () async {
    final services = funiPlatformServices;
    addTearDown(() => funiPlatformServices = services);
    final memory = FuniMemoryPlatformServices();
    funiPlatformServices = memory;
    expect(await launchUrl(Uri.parse('https://example.com/a?b=c')), isTrue);
    expect(await launchUrl(Uri.parse('mailto:someone@example.com')), isTrue);
    expect(await launchUrl(Uri.parse('JavaScript:alert(1)')), isFalse);
    expect(memory.launchedUrls, [
      Uri.parse('https://example.com/a?b=c'),
      Uri.parse('mailto:someone@example.com'),
    ]);
  });

  test('openFile and saveFile, in memory', () async {
    final services = funiPlatformServices;
    addTearDown(() => funiPlatformServices = services);
    final memory = FuniMemoryPlatformServices();
    funiPlatformServices = memory;
    final file = XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      name: 'a.png',
      mimeType: 'image/png',
    );
    memory.filesToOpen.add(file);
    expect(
      await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(label: 'Images', extensions: ['png']),
        ],
      ),
      same(file),
    );
    // Nothing more to choose.
    expect(await openFile(), isNull);
    expect(await file.length(), 3);
    expect(await file.readAsBytes(), [1, 2, 3]);
    expect(await saveFile(file), isTrue);
    expect(memory.savedFiles, [file]);
    expect(XFile.fromData(Uint8List(0)).name, '');
    expect(const XTypeGroup().allowsAny, isTrue);
    expect(const XTypeGroup(mimeTypes: ['image/png']).allowsAny, isFalse);
  });

  test('Offset arithmetic', () {
    const a = Offset(3, 4);
    expect(a.distance, 5);
    expect(a + const Offset(1, 1), const Offset(4, 5));
    expect(a - const Offset(1, 1), const Offset(2, 3));
    expect(-a, const Offset(-3, -4));
    expect(a * 2, const Offset(6, 8));
    expect(a / 2, const Offset(1.5, 2));
  });
  test('LogicalKeyboardKey: the ids of Flutter, the keys known', () {
    // Flutter's ids: a character is its code, the others are above.
    expect(LogicalKeyboardKey.space.keyId, 0x20);
    expect(LogicalKeyboardKey.digit0.keyId, 0x30);
    expect(LogicalKeyboardKey.digit9.keyId, 0x39);
    expect(LogicalKeyboardKey.keyA.keyId, 0x61);
    expect(LogicalKeyboardKey.keyZ.keyId, 0x7a);
    expect(LogicalKeyboardKey.enter.keyId, 0x0010000000d);
    expect(LogicalKeyboardKey.escape.keyId, 0x0010000001b);
    expect(LogicalKeyboardKey.arrowLeft.keyId, 0x00100000302);
    expect(LogicalKeyboardKey.arrowRight.keyId, 0x00100000303);
    expect(LogicalKeyboardKey.pageUp.keyId, 0x00100000308);
    // A key is its id.
    expect(const LogicalKeyboardKey(0x20), LogicalKeyboardKey.space);
    expect(
      const LogicalKeyboardKey(0x20).hashCode,
      LogicalKeyboardKey.space.hashCode,
    );
    expect(LogicalKeyboardKey.keyA, isNot(LogicalKeyboardKey.keyB));
    expect('${LogicalKeyboardKey.arrowUp}', 'LogicalKeyboardKey.arrowUp');
    expect(
      '${const LogicalKeyboardKey(0x00100000801)}',
      'LogicalKeyboardKey(0x100000801)',
    );
    // 50 of them, each once: the space, 10 digits, 26 letters, 13 others.
    final known = LogicalKeyboardKey.knownLogicalKeys.toList();
    expect(known, hasLength(50));
    expect(known.toSet(), hasLength(50));
    expect({for (final key in known) key.keyId}, hasLength(50));
    expect(known, contains(LogicalKeyboardKey.delete));
    expect(known, isNot(contains(const LogicalKeyboardKey(0x00100000801))));
  });
}
