// What a double click selects in a real page (`dart test -p chrome`): the
// text of the page, not the label of a control (Flutter selects none).
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// The element of the text [text].
web.Element _text(String text) {
  final nodes = web.document.querySelectorAll('.funi-text');
  for (var i = 0; i < nodes.length; i++) {
    final element = nodes.item(i)! as web.Element;
    if (element.textContent == text) {
      return element;
    }
  }
  throw StateError('no text $text');
}

/// The closest element of [selector] around the text [text].
web.Element _around(String text, String selector) =>
    _text(text).closest(selector)!;

String _userSelect(web.Element element) =>
    web.window.getComputedStyle(element).getPropertyValue('user-select');

void main() {
  testClient('a control is no text to select', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              const funi.Text('Page text'),
              funi.FilledButton.tonalIcon(
                onPressed: () {},
                icon: const funi.Icon(funi.Icons.remove),
                label: const funi.Text('Tonal'),
              ),
              funi.TextButton(onPressed: () {}, child: const funi.Text('Flat')),
              funi.IconButton(
                onPressed: () {},
                icon: const funi.Icon(funi.Icons.add),
              ),
              funi.FilterChip(
                label: const funi.Text('Chip'),
                onSelected: (_) {},
              ),
              funi.Checkbox(value: true, onChanged: (_) {}),
              funi.ListTile(title: const funi.Text('Tile'), onTap: () {}),
              funi.InkWell(onTap: () {}, child: const funi.Text('Ink')),
              funi.GestureDetector(
                onDoubleTap: () {},
                child: const funi.Text('Double'),
              ),
              funi.GestureDetector(
                onTap: () {},
                child: const funi.Text('Tap only'),
              ),
              funi.FloatingActionButton(
                onPressed: () {},
                child: const funi.Icon(funi.Icons.add),
              ),
            ],
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(_userSelect(_text('Page text')), 'auto');
    // A tap only keeps its text: Flutter's GestureDetector is any box (a
    // card of text), no double tap to select a word of it.
    expect(_userSelect(_text('Tap only')), 'auto');

    for (final (text, selector) in [
      ('Tonal', '.funi-button'),
      ('Flat', '.funi-button'),
      ('Chip', '.funi-chip'),
      ('Tile', '.funi-ink'),
      ('Ink', '.funi-ink'),
      ('Double', '.funi-double-tap'),
    ]) {
      final control = _around(text, selector);
      expect(_userSelect(control), 'none', reason: text);
      // The label in it too (a double click starts on it).
      expect(_userSelect(_text(text)), 'none', reason: text);
    }
    for (final selector in ['.funi-icon-button', '.funi-toggle', '.funi-fab']) {
      expect(
        _userSelect(web.document.querySelector(selector)!),
        'none',
        reason: selector,
      );
    }
  });
}
