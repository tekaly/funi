// The DropdownMenu in a real page (`dart test -p chrome`): an outlined
// field at Flutter's geometry, its width by the rule funi_ui_flutter's
// dropdown_menu_test pins on Flutter (the text measured in the page), the
// `<select>` picking, the controller and the initial selection; its menu
// (Material 3's, a popover): its look, its place, its keys and clicks. On a
// desktop (this Chrome) the text is typed by default: the tests of the
// `<select>` (a phone, a field that only selects) ask for it
// (`requestFocusOnTap: false`).
@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:funi_ui_jaspr/src/css.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

const _sizes = [
  funi.DropdownMenuEntry(value: 's', label: 'Small'),
  funi.DropdownMenuEntry(value: 'm', label: 'Medium size'),
  funi.DropdownMenuEntry(value: 'l', label: 'Large'),
];

funi.Widget _app(
  List<funi.Widget> children, {
  funi.CrossAxisAlignment align = funi.CrossAxisAlignment.start,
}) => funi.MaterialApp(
  home: funi.Scaffold(
    body: funi.SizedBox(
      width: 400,
      child: funi.Column(crossAxisAlignment: align, children: children),
    ),
  ),
);

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 200));

List<web.HTMLElement> _all(String selector, [web.Element? root]) {
  final nodes = root == null
      ? web.document.querySelectorAll(selector)
      : root.querySelectorAll(selector);
  return [
    for (var i = 0; i < nodes.length; i++) nodes.item(i)! as web.HTMLElement,
  ];
}

web.DOMRect _rect(web.Element element) => element.getBoundingClientRect();

/// The width of [text] in [style] in this page.
double _textWidth(String text, funi.TextStyle style) {
  final span = web.document.createElement('span') as web.HTMLElement;
  span.textContent = text;
  span.style.whiteSpace = 'nowrap';
  span.style.position = 'absolute';
  for (final MapEntry(:key, :value) in textStyleCss(style).entries) {
    span.style.setProperty(key, value);
  }
  // In the app: its font.
  web.document.querySelector('.funi-app')!.append(span);
  final width = _rect(span).width;
  span.remove();
  return width;
}

void _pick(web.HTMLSelectElement select, int index) {
  select.value = '$index';
  select.dispatchEvent(web.Event('change', web.EventInit(bubbles: true)));
}

/// The `focus()` calls of the `<select>` elements pressed by [_press].
var _focusCalls = 0;

/// A press of the main button on [select], false when prevented. Its
/// `focus()` counted instead of run: the browser test files run side by
/// side in one Chrome, a real focus would take it from the others (their
/// focus tests then fail).
bool _press(web.Element select) {
  (select as JSObject)['focus'] = ((JSAny? options) {
    _focusCalls++;
  }).toJS;
  return select.dispatchEvent(
    web.MouseEvent(
      'mousedown',
      web.MouseEventInit(bubbles: true, cancelable: true, button: 0),
    ),
  );
}

/// [text] typed in [input] (its value, then the event of the browser).
void _type(web.HTMLInputElement input, String text) {
  input.value = text;
  input.dispatchEvent(web.Event('input', web.EventInit(bubbles: true)));
}

/// A press of the main button on [target] in the field of [input], false
/// when prevented; the `focus()` of [input] counted instead of run (see
/// [_press]).
bool _pressField(web.Element target, web.HTMLInputElement input) {
  (input as JSObject)['focus'] = ((JSAny? options) {
    _focusCalls++;
  }).toJS;
  return target.dispatchEvent(
    web.MouseEvent(
      'mousedown',
      web.MouseEventInit(bubbles: true, cancelable: true, button: 0),
    ),
  );
}

/// [select] losing the focus.
void _blur(web.Element select) => select.dispatchEvent(web.FocusEvent('blur'));

void _key(web.Element element, String key) => element.dispatchEvent(
  web.KeyboardEvent(
    'keydown',
    web.KeyboardEventInit(key: key, bubbles: true, cancelable: true),
  ),
);

/// What a browser says of an opaque [color].
String _rgb(funi.Color color) =>
    'rgb(${color.red}, ${color.green}, ${color.blue})';

String _computed(web.Element element, String property, [String? pseudo]) =>
    web.window.getComputedStyle(element, pseudo).getPropertyValue(property);

/// The open menu, none when closed.
web.HTMLElement? _menu() {
  final menus = _all('.funi-menu');
  return menus.isEmpty ? null : menus.single;
}

/// The index of the highlighted row of the open menu, -1 for none.
int _highlighted() => _all(
  '.funi-menu-item',
  _menu(),
).indexWhere((row) => row.classList.contains('funi-menu-item-highlighted'));

void main() {
  final theme = funi.ThemeData();

  testClient('an outlined field, 56 high, as wide as its widest entry', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(const [
          funi.DropdownMenu<String>(
            label: funi.Text('Size'),
            dropdownMenuEntries: _sizes,
          ),
        ]),
      ),
    );
    await _settle();
    final field = _all('.funi-dropdown-menu .funi-field').single;
    final box = _all('.funi-field-box', field).single;
    expect(field.classList.contains('funi-field-outline'), isTrue);
    expect(_rect(box).height, 56);
    final entry = _textWidth('Medium size', theme.textTheme.labelLarge);
    final label = _textWidth('Size', theme.textTheme.bodyLarge);
    final widest = [
      16 + entry + 12,
      64.0,
      label + 8,
    ].reduce((a, b) => a > b ? a : b);
    expect(_rect(box).width, closeTo(widest + 56 + 16, 0.6));
    // The arrow: a 48 box in a 4 padding at the end, its icon centered.
    final arrow = _all('.funi-field-suffix', box).single;
    expect(_rect(arrow).width, 56);
    expect(_rect(arrow).right, closeTo(_rect(box).right, 0.01));
    final icon = _all('svg', arrow).single;
    expect(
      _rect(icon).left + _rect(icon).width / 2,
      closeTo(_rect(box).right - 28, 0.6),
    );
    // The label at the start of the text (16), in the middle of the field.
    final labelNode = _all('.funi-field-label', box).single;
    expect(_rect(labelNode).left - _rect(box).left, closeTo(16, 0.6));
  });

  testClient('a pick: the label in the field, the value told, typed', (
    tester,
  ) async {
    final picked = <String?>[];
    final controller = funi.TextEditingController();
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.DropdownMenu<String>(
            label: const funi.Text('Size'),
            initialSelection: 'm',
            controller: controller,
            onSelected: picked.add,
            requestFocusOnTap: false,
            dropdownMenuEntries: _sizes,
          ),
        ]),
      ),
    );
    await _settle();
    final select =
        _all('select.funi-dropdown-select').single as web.HTMLSelectElement;
    String shown() =>
        _all('.funi-dropdown-text').map((e) => e.textContent).join();
    expect(controller.text, 'Medium size');
    expect(shown(), 'Medium size');
    expect(select.value, '1');
    final field = _all('.funi-dropdown-menu .funi-field').single;
    expect(field.classList.contains('funi-field-float'), isTrue);
    _pick(select, 2);
    await _settle();
    expect(picked, ['l']);
    expect(controller.text, 'Large');
    expect(shown(), 'Large');
    // Cleared by the app: the field is empty, its label down.
    controller.clear();
    await _settle();
    expect(shown(), '');
    expect(select.value, '');
    expect(field.classList.contains('funi-field-float'), isFalse);
  });

  testClient('a fixed width, the width of the parent, a disabled menu', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(const [
          funi.DropdownMenu<String>(width: 240, dropdownMenuEntries: _sizes),
          funi.DropdownMenu<String>(
            expandedInsets: funi.EdgeInsets.symmetric(horizontal: 10),
            dropdownMenuEntries: _sizes,
          ),
          funi.DropdownMenu<String>(
            enabled: false,
            hintText: 'Pick',
            requestFocusOnTap: false,
            helperText: 'Any size',
            dropdownMenuEntries: _sizes,
          ),
        ], align: funi.CrossAxisAlignment.stretch),
      ),
    );
    await _settle();
    final boxes = _all('.funi-dropdown-menu .funi-field-box');
    expect(_rect(boxes[0]).width, 240);
    expect(_rect(boxes[1]).width, 380);
    expect(_rect(boxes[1]).left - _rect(boxes[0]).left, 10);
    // The first two typed (inputs), the third a `<select>`.
    final disabled =
        _all('select.funi-dropdown-select').single as web.HTMLSelectElement;
    expect(disabled.disabled, isTrue);
    expect(
      _all('.funi-field-hint', boxes[2].parentElement).single.textContent,
      'Pick',
    );
    // A stretched column: the menu keeps its width, at the start.
    expect(_rect(boxes[2]).width, lessThan(380));
  });

  testClient('the width of the parent in a column at the start, a helper '
      'on one line', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(const [
          funi.DropdownMenu<String>(
            expandedInsets: funi.EdgeInsets.zero,
            helperText: 'A helper longer than the field, on one line',
            dropdownMenuEntries: _sizes,
          ),
          funi.DropdownMenu<String>(
            helperText: 'A helper longer than the field, on one line',
            dropdownMenuEntries: _sizes,
          ),
        ]),
      ),
    );
    await _settle();
    final boxes = _all('.funi-dropdown-menu .funi-field-box');
    expect(_rect(boxes[0]).width, 400);
    // The helper does not widen the field (Flutter: its widest entry).
    expect(_rect(boxes[1]).width, lessThan(250));
    for (final helper in _all('.funi-field-helper')) {
      expect(_rect(helper).height, lessThan(20));
    }
  });

  testClient('a press opens Material 3\'s menu under the field, the picked '
      'entry highlighted, the keys pick', (tester) async {
    final picked = <String?>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.DropdownMenu<String>(
            label: const funi.Text('Size'),
            initialSelection: 'm',
            onSelected: picked.add,
            requestFocusOnTap: false,
            dropdownMenuEntries: const [
              ..._sizes,
              funi.DropdownMenuEntry(
                value: 'x',
                label: 'Extra',
                enabled: false,
              ),
            ],
          ),
        ]),
      ),
    );
    await _settle();
    final select =
        _all('select.funi-dropdown-select').single as web.HTMLSelectElement;
    final box = _all('.funi-dropdown-menu .funi-field-box').single;
    String arrow() =>
        _all('.funi-field-suffix path', box).single.getAttribute('d')!;
    expect(_menu(), isNull);
    expect(arrow(), iconSvgPaths['arrow_drop_down']);

    // The press: the menu, not the list of the browser; the focus in the
    // `<select>`.
    final focusCalls = _focusCalls;
    expect(_press(select), isFalse);
    expect(_focusCalls, focusCalls + 1);
    await _settle();
    final menu = _menu()!;
    expect(menu.matches(':popover-open'), isTrue);
    expect(menu.getAttribute('role'), 'listbox');
    expect(menu.getAttribute('aria-label'), 'Size');
    expect(arrow(), iconSvgPaths['arrow_drop_up']);
    final rows = _all('.funi-menu-item', menu);
    expect(
      [for (final row in rows) row.textContent],
      ['Small', 'Medium size', 'Large', 'Extra'],
    );
    expect(
      [for (final row in rows) row.getAttribute('aria-selected')],
      ['false', 'true', 'false', 'false'],
    );
    expect(rows[3].getAttribute('aria-disabled'), 'true');
    expect(_highlighted(), 1);
    expect(select.getAttribute('aria-expanded'), 'true');
    expect(select.getAttribute('aria-activedescendant'), rows[1].id);

    // Under the box of the field, as wide, 8 at least from the edge of the
    // window (Flutter's).
    final left = _rect(box).left;
    expect(_rect(menu).left, closeTo(left < 8 ? 8 : left, 0.6));
    expect(_rect(menu).top, closeTo(_rect(box).bottom, 0.6));
    expect(_rect(menu).width, closeTo(_rect(box).width, 0.6));
    // Material 3's menu: surfaceContainer, elevation 3, a 4 radius, 8 above
    // and below; rows 48 high, 12 on their sides, in labelLarge, onSurface.
    final scheme = theme.colorScheme;
    expect(_computed(menu, 'background-color'), _rgb(scheme.surfaceContainer));
    expect(_computed(menu, 'border-top-left-radius'), '4px');
    expect(_computed(menu, 'padding-top'), '8px');
    expect(_computed(menu, 'box-shadow'), isNot('none'));
    expect(_rect(rows[0]).height, 48);
    expect(_rect(rows[0]).top - _rect(menu).top, closeTo(8, 0.01));
    expect(_computed(rows[0], 'padding-left'), '12px');
    expect(
      _computed(rows[0], 'font-size'),
      pxCss(theme.textTheme.labelLarge.fontSize!),
    );
    expect(_computed(rows[0], 'color'), _rgb(scheme.onSurface));
    expect(_computed(rows[3], 'color'), startsWith('rgba('));
    // The highlight: onSurface at 12%.
    final onSurface = scheme.onSurface;
    expect(
      _computed(rows[1], 'background-color', '::before'),
      startsWith(
        'rgba(${onSurface.red}, ${onSurface.green}, ${onSurface.blue}, 0.1',
      ),
    );
    expect(
      _computed(rows[0], 'background-color', '::before'),
      'rgba(0, 0, 0, 0)',
    );

    // The keys: down (the disabled entry skipped, round the end), Enter
    // picks; the menu closed, the field and the `<select>` on it.
    _key(select, 'ArrowDown');
    await _settle();
    expect(_highlighted(), 2);
    expect(select.getAttribute('aria-activedescendant'), rows[2].id);
    _key(select, 'ArrowDown');
    await _settle();
    expect(_highlighted(), 0);
    _key(select, 'End');
    await _settle();
    expect(_highlighted(), 2);
    _key(select, 'Home');
    await _settle();
    expect(_highlighted(), 0);
    _key(select, 'Enter');
    await _settle();
    expect(picked, ['s']);
    expect(_menu(), isNull);
    expect(select.value, '0');
    expect(select.hasAttribute('aria-expanded'), isFalse);
    expect(_all('.funi-dropdown-text').single.textContent, 'Small');
    expect(arrow(), iconSvgPaths['arrow_drop_down']);

    // Space opens it, a letter goes to its entry, Escape closes it.
    _key(select, ' ');
    await _settle();
    expect(_highlighted(), 0);
    _key(select, 'l');
    await _settle();
    expect(_highlighted(), 2);
    _key(select, 'Escape');
    await _settle();
    expect(_menu(), isNull);
    expect(picked, ['s']);
  });

  testClient('the menu: a click picks (not a disabled entry), a press '
      'again or the focus leaving close it', (tester) async {
    final picked = <String?>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.DropdownMenu<String>(
            onSelected: picked.add,
            requestFocusOnTap: false,
            dropdownMenuEntries: const [
              ..._sizes,
              funi.DropdownMenuEntry(
                value: 'x',
                label: 'Extra',
                enabled: false,
              ),
            ],
          ),
        ]),
      ),
    );
    await _settle();
    final select =
        _all('select.funi-dropdown-select').single as web.HTMLSelectElement;
    _press(select);
    await _settle();
    // Nothing picked yet: no highlight.
    expect(_highlighted(), -1);
    var rows = _all('.funi-menu-item', _menu());
    rows[3].click();
    await _settle();
    expect(picked, isEmpty);
    expect(_menu(), isNotNull);
    rows[2].click();
    await _settle();
    expect(picked, ['l']);
    expect(_menu(), isNull);
    expect(select.value, '2');

    // A press again closes it.
    _press(select);
    await _settle();
    expect(_highlighted(), 2);
    _press(select);
    await _settle();
    expect(_menu(), isNull);

    // The focus leaving closes it.
    _press(select);
    await _settle();
    rows = _all('.funi-menu-item', _menu());
    expect(rows, hasLength(4));
    _blur(select);
    await _settle();
    expect(_menu(), isNull);
    expect(picked, ['l']);
  });

  testClient('the menu above the field when the room is there, its height, '
      'scrolled to the picked entry', (tester) async {
    final height = web.window.innerHeight;
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.SizedBox(height: height - 120.0),
          funi.DropdownMenu<int>(
            menuHeight: 200,
            initialSelection: 15,
            requestFocusOnTap: false,
            dropdownMenuEntries: [
              for (var i = 0; i < 20; i++)
                funi.DropdownMenuEntry(value: i, label: 'Entry $i'),
            ],
          ),
        ]),
      ),
    );
    await _settle();
    final select =
        _all('select.funi-dropdown-select').single as web.HTMLSelectElement;
    final box = _all('.funi-dropdown-menu .funi-field-box').single;
    _press(select);
    await _settle();
    final menu = _menu()!;
    expect(_rect(menu).bottom, closeTo(_rect(box).top, 0.6));
    expect(_rect(menu).height, closeTo(200, 0.6));
    expect(menu.scrollTop, greaterThan(0));
    final row = _all('.funi-menu-item', menu)[15];
    expect(_rect(row).top, greaterThanOrEqualTo(_rect(menu).top));
    expect(_rect(row).bottom, lessThanOrEqualTo(_rect(menu).bottom));
  });
  testClient('on a desktop the text is typed: the first entry containing it '
      'highlighted, Enter picks it', (tester) async {
    final picked = <String?>[];
    final controller = funi.TextEditingController();
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.DropdownMenu<String>(
            label: const funi.Text('Size'),
            controller: controller,
            onSelected: picked.add,
            dropdownMenuEntries: _sizes,
          ),
        ]),
      ),
    );
    await _settle();
    expect(_all('select.funi-dropdown-select'), isEmpty);
    final input =
        _all('input.funi-dropdown-input').single as web.HTMLInputElement;
    expect(input.getAttribute('role'), 'combobox');
    expect(input.getAttribute('aria-expanded'), 'false');
    expect(input.getAttribute('aria-autocomplete'), 'none');
    // The field of the `<select>` one: 56 high, the label at 16.
    final box = _all('.funi-dropdown-menu .funi-field-box').single;
    expect(_rect(box).height, 56);
    expect(
      _rect(_all('.funi-field-label', box).single).left - _rect(box).left,
      closeTo(16, 0.6),
    );
    expect(_rect(input).left - _rect(box).left, closeTo(16, 0.6));

    // Typed: the menu open, all its entries (no filter by default), the
    // first one containing the text highlighted (case ignored).
    _type(input, 'AR');
    await _settle();
    expect(controller.text, 'AR');
    final rows = _all('.funi-menu-item', _menu());
    expect(
      [for (final row in rows) row.textContent],
      ['Small', 'Medium size', 'Large'],
    );
    expect(_highlighted(), 2);
    expect(input.getAttribute('aria-expanded'), 'true');
    expect(input.getAttribute('aria-activedescendant'), rows[2].id);
    // Enter picks it: its label in the field, the menu closed.
    _key(input, 'Enter');
    await _settle();
    expect(picked, ['l']);
    expect(controller.text, 'Large');
    expect(input.value, 'Large');
    expect(_menu(), isNull);
    expect(input.getAttribute('aria-expanded'), 'false');

    // A text in no entry: none highlighted, Enter tells null, the text
    // kept (Flutter's).
    _type(input, 'xyz');
    await _settle();
    expect(_highlighted(), -1);
    _key(input, 'Enter');
    await _settle();
    expect(picked, ['l', null]);
    expect(input.value, 'xyz');
    // Cleared by the app: the input follows.
    controller.text = 'Small';
    await _settle();
    expect(input.value, 'Small');
  });

  testClient('enableFilter: the menu keeps the entries containing the text, '
      'the arrows move in them, a press shows them all', (tester) async {
    final picked = <String?>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        _app([
          funi.DropdownMenu<String>(
            label: const funi.Text('Size'),
            enableFilter: true,
            onSelected: picked.add,
            dropdownMenuEntries: const [
              ..._sizes,
              funi.DropdownMenuEntry(
                value: 'x',
                label: 'Extra large',
                enabled: false,
              ),
            ],
          ),
        ]),
      ),
    );
    await _settle();
    final input =
        _all('input.funi-dropdown-input').single as web.HTMLInputElement;
    final box = _all('.funi-dropdown-menu .funi-field-box').single;
    expect(input.getAttribute('aria-autocomplete'), 'list');
    List<String?> shown() => [
      for (final row in _all('.funi-menu-item', _menu())) row.textContent,
    ];

    // 'E': the three entries containing it, the first highlighted; under
    // the field, as high as its rows.
    _type(input, 'E');
    await _settle();
    expect(shown(), ['Medium size', 'Large', 'Extra large']);
    expect(_highlighted(), 0);
    var menu = _menu()!;
    expect(_rect(menu).top, closeTo(_rect(box).bottom, 0.6));
    expect(_rect(menu).height, closeTo(8 + 3 * 48 + 8, 0.6));
    // 'Ex': one row, the menu as high.
    _type(input, 'Ex');
    await _settle();
    expect(shown(), ['Extra large']);
    expect(_rect(_menu()!).height, closeTo(8 + 48 + 8, 0.6));
    // The disabled entry is not highlighted.
    expect(_highlighted(), -1);
    _type(input, 'e');
    await _settle();
    expect(shown(), ['Medium size', 'Large', 'Extra large']);

    // The arrows: in the rows kept, the disabled one skipped (round the
    // end), the label of the row in the field.
    _key(input, 'ArrowDown');
    await _settle();
    expect(_highlighted(), 1);
    expect(input.value, 'Large');
    expect(shown(), hasLength(3));
    _key(input, 'ArrowDown');
    await _settle();
    expect(_highlighted(), 0);
    expect(input.value, 'Medium size');
    _key(input, 'ArrowUp');
    await _settle();
    expect(_highlighted(), 1);
    _key(input, 'Enter');
    await _settle();
    expect(picked, ['l']);
    expect(_menu(), isNull);

    // A press on the arrow: all the entries, the picked one highlighted;
    // the focus in the text.
    final arrow = _all('.funi-field-suffix', box).single;
    final focusCalls = _focusCalls;
    expect(_pressField(arrow, input), isFalse);
    await _settle();
    expect(_focusCalls, focusCalls + 1);
    expect(shown(), ['Small', 'Medium size', 'Large', 'Extra large']);
    expect(_highlighted(), 2);
    // A press again closes it.
    _pressField(arrow, input);
    await _settle();
    expect(_menu(), isNull);

    // A text in no entry: no menu; one again: the menu back.
    _type(input, 'zz');
    await _settle();
    expect(_menu(), isNull);
    expect(input.getAttribute('aria-expanded'), 'true');
    _type(input, 'm');
    await _settle();
    menu = _menu()!;
    expect(menu.matches(':popover-open'), isTrue);
    expect(shown(), ['Small', 'Medium size']);
    expect(_rect(menu).top, closeTo(_rect(box).bottom, 0.6));
    // A click picks.
    _all('.funi-menu-item', menu)[1].click();
    await _settle();
    expect(picked, ['l', 'm']);
    expect(input.value, 'Medium size');

    // Escape closes, nothing picked, the text kept.
    _type(input, 'x');
    await _settle();
    expect(_menu(), isNotNull);
    _key(input, 'Escape');
    await _settle();
    expect(_menu(), isNull);
    expect(picked, ['l', 'm']);
    expect(input.value, 'x');
  });

  testClient('selectOnly or requestFocusOnTap false: a button, the '
      '`<select>`', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(const [
          funi.DropdownMenu<String>(
            selectOnly: true,
            dropdownMenuEntries: _sizes,
          ),
          funi.DropdownMenu<String>(
            requestFocusOnTap: false,
            dropdownMenuEntries: _sizes,
          ),
        ]),
      ),
    );
    await _settle();
    expect(_all('select.funi-dropdown-select'), hasLength(2));
    expect(_all('input.funi-dropdown-input'), isEmpty);
  });
}
