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
}
