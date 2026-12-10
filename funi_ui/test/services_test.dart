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
}
