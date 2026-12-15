import 'package:funi_playground/funi_playground.dart';
import 'package:funi_playground/parity.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Each page at its path (`/widgets/registration`); the parity mode with
/// `?parity` in the url (`tool/parity.dart` of funi_playground), its
/// texts read from the page.
void main() => funiUiJaspr.runApp(
  PlaygroundApp(
    store: const _LocalStore(),
    renderer: funiUiJaspr.name,
    parity: PlaygroundParity.fromUri(Uri.base, texts: _texts),
  ),
  urlStrategy: FuniUrlStrategy.path,
);

/// The texts of the page, in its order: its `.funi-text` elements, and
/// the texts of a field Flutter draws as paragraphs (its label, its
/// helper or error, its counter, the value of a dropdown); the hidden
/// and the transparent ones left out. A box as painted (a floating label
/// scaled), as wide as the glyphs of its line (an element stretched or
/// not, the same), as the element when they wrap (the room they fill)
/// or it cuts them (an ellipsis, a line count), as high as its element
/// (its lines).
List<ParityBox> _texts() {
  final texts = <ParityBox>[];
  final elements = web.document.querySelectorAll(
    '.funi-text, .funi-field-label, .funi-field-helper, '
    '.funi-field-counter, .funi-dropdown-text',
  );
  for (var index = 0; index < elements.length; index++) {
    final element = elements.item(index)! as web.Element;
    if (!element.checkVisibility(
      web.CheckVisibilityOptions(
        visibilityProperty: true,
        opacityProperty: true,
      ),
    )) {
      continue;
    }
    final rect = element.getBoundingClientRect();
    final range = web.document.createRange()..selectNodeContents(element);
    final glyphs = range.getBoundingClientRect();
    final rects = range.getClientRects();
    final lineRects = [
      for (var index = 0; index < rects.length; index++)
        if (rects.item(index)!.width > 0) rects.item(index)!,
    ];
    final lines = parityLineCount(
      [for (final line in lineRects) line.top],
      [for (final line in lineRects) line.bottom],
    );
    final style = web.window.getComputedStyle(element);
    final cut =
        (style.getPropertyValue('text-overflow') == 'ellipsis' &&
            element.scrollWidth > element.clientWidth) ||
        (!const [
              '',
              'none',
            ].contains(style.getPropertyValue('-webkit-line-clamp')) &&
            element.scrollHeight > element.clientHeight);
    var left = rect.left;
    var right = rect.right;
    // The glyphs as they are, as Flutter's reader: with a letter spacing
    // they end half of it past the element, as Flutter paints them.
    if (glyphs.width > 0 && lines == 1 && !cut) {
      left = glyphs.left;
      right = glyphs.right;
    }
    texts.add(
      ParityBox(
        element.textContent ?? '',
        left,
        rect.top,
        right - left,
        rect.height,
      ),
    );
  }
  return texts;
}

/// The settings, in the local storage of the browser.
class _LocalStore implements PlaygroundSettingsStore {
  const _LocalStore();

  static String _key(String key) => 'funi_playground.$key';

  @override
  String? read(String key) => web.window.localStorage.getItem(_key(key));

  @override
  void write(String key, String? value) {
    if (value == null) {
      web.window.localStorage.removeItem(_key(key));
    } else {
      web.window.localStorage.setItem(_key(key), value);
    }
  }
}
