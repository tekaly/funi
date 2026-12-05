import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui/services.dart';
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
}
