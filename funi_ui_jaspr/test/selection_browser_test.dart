// The controls of a form, text fields apart, in a real page (`dart test -p
// chrome`): the autofill group, the radio buttons, the list tiles with a
// control, the chips and the dropdown field, at the geometry
// funi_ui_flutter's selection_test checks on Flutter's own widgets.
@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'src/focus_here.dart';

funi.Widget _app(funi.Widget child) => funi.MaterialApp(
  home: funi.Column(
    crossAxisAlignment: funi.CrossAxisAlignment.start,
    children: [funi.SizedBox(width: 300, child: child)],
  ),
);

web.Element _one(String selector) => web.document.querySelector(selector)!;

List<web.HTMLElement> _all(String selector) {
  final nodes = web.document.querySelectorAll(selector);
  return [
    for (var i = 0; i < nodes.length; i++) nodes.item(i)! as web.HTMLElement,
  ];
}

web.DOMRect _rect(String selector) => _one(selector).getBoundingClientRect();

double _round(num value) => (value * 10).round() / 10;

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 400));

/// What a browser says of an opaque [color].
String _rgb(funi.Color color) =>
    'rgb(${color.red}, ${color.green}, ${color.blue})';

String _computed(web.Element element, String property) =>
    web.window.getComputedStyle(element).getPropertyValue(property);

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

void _key(web.Element element, String key) => element.dispatchEvent(
  web.KeyboardEvent(
    'keydown',
    web.KeyboardEventInit(key: key, bubbles: true, cancelable: true),
  ),
);

/// A stateful host of [builder], rebuilt by its `setState`.
class _Host extends funi.StatefulWidget {
  const _Host(this.builder);

  final funi.Widget Function(void Function(funi.VoidCallback) setState) builder;

  @override
  funi.State<_Host> createState() => _HostState();
}

class _HostState extends funi.State<_Host> {
  @override
  funi.Widget build(funi.BuildContext context) => widget.builder(setState);
}

void main() {
  testClient('AutofillGroup: a form, the autocomplete of its fields', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.AutofillGroup(
            child: funi.Column(
              children: [
                funi.TextField(autofillHints: [funi.AutofillHints.givenName]),
                funi.TextField(
                  autofillHints: [
                    funi.AutofillHints.email,
                    funi.AutofillHints.username,
                  ],
                ),
                funi.TextField(autofillHints: [funi.AutofillHints.addressCity]),
                funi.TextField(),
                funi.AutofillGroup(
                  child: funi.TextField(
                    autofillHints: [funi.AutofillHints.postalCode],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await _settle();
    // One form (a group in a group is a box), never submitted.
    final forms = _all('form');
    expect(forms, hasLength(1));
    expect(forms.single.hasAttribute('novalidate'), isTrue);
    final submit = web.Event(
      'submit',
      web.EventInit(bubbles: true, cancelable: true),
    );
    forms.single.dispatchEvent(submit);
    expect(submit.defaultPrevented, isTrue);
    final inputs = _all('form input');
    expect(inputs, hasLength(5));
    // The html token of the first hint (Flutter on the web), the name too.
    expect(
      [for (final input in inputs) input.getAttribute('autocomplete')],
      ['given-name', 'email', 'address-level2', null, 'postal-code'],
    );
    expect(
      [for (final input in inputs) input.getAttribute('name')],
      ['given-name', 'email', 'address-level2', null, 'postal-code'],
    );
  });

  testClient('RadioGroup and Radio: sizes, a tap, the arrow keys', (
    tester,
  ) async {
    String? picked = 'a';
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          _Host(
            (setState) => funi.RadioGroup<String>(
              groupValue: picked,
              onChanged: (value) => setState(() => picked = value),
              child: const funi.Row(
                children: [
                  funi.Radio<String>(value: 'a'),
                  funi.Radio<String>(value: 'b'),
                  funi.Radio<String>(value: 'c', enabled: false),
                  funi.Radio<String>(value: 'd'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _settle();
    expect(_all('[role=radiogroup]'), hasLength(1));
    var radios = _all('[role=radio]');
    expect(radios, hasLength(4));
    final box = radios.first.getBoundingClientRect();
    expect([box.width, box.height], [48, 48]);
    // Flutter's painting: an 18 circle (a 2 ring), a 9 dot, in the middle.
    final ring = _rect('.funi-radio-ring');
    expect([ring.width, ring.height], [18, 18]);
    expect(_round(ring.left - box.left), 15);
    expect(_round(ring.top - box.top), 15);
    expect(_computed(_one('.funi-radio-ring'), 'border-top-width'), '2px');
    final dot = _rect('.funi-radio-on .funi-radio-dot');
    expect([_round(dot.width), _round(dot.height)], [9, 9]);
    final colors = funi.ThemeData().colorScheme;
    expect(
      _computed(_one('.funi-radio-on .funi-radio-ring'), 'border-top-color'),
      _rgb(colors.primary),
    );
    expect(
      _computed(radios[1].firstElementChild!, 'border-top-color'),
      _rgb(colors.onSurfaceVariant),
    );
    List<String?> checked() => [
      for (final radio in _all('[role=radio]'))
        radio.getAttribute('aria-checked'),
    ];
    expect(checked(), ['true', 'false', 'false', 'false']);
    // Tab stops on the selected radio only.
    expect(
      [for (final radio in radios) radio.getAttribute('tabindex')],
      ['0', '-1', null, '-1'],
    );
    expect(radios[2].hasAttribute('disabled'), isTrue);

    radios[1].click();
    await _settle();
    expect(picked, 'b');
    expect(checked(), ['false', 'true', 'false', 'false']);
    // A disabled radio is not picked.
    radios = _all('[role=radio]');
    radios[2].click();
    await _settle();
    expect(picked, 'b');

    // The arrows: the next enabled radio, around the group.
    radios[1].focus();
    _key(radios[1], 'ArrowRight');
    await _settle();
    expect(picked, 'd');
    if (focusHere()) {
      expect(web.document.activeElement, _all('[role=radio]')[3]);
    }
    _key(_all('[role=radio]')[3], 'ArrowDown');
    await _settle();
    expect(picked, 'a');
    _key(_all('[role=radio]')[0], 'ArrowLeft');
    await _settle();
    expect(picked, 'd');
  });

  testClient('list tiles with a control: Flutter\'s layout, the tile taps', (
    tester,
  ) async {
    bool? isChecked = false;
    var on = false;
    String? picked;
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          _Host(
            (setState) => funi.RadioGroup<String>(
              groupValue: picked,
              onChanged: (value) => setState(() => picked = value),
              child: funi.Column(
                children: [
                  funi.CheckboxListTile(
                    value: isChecked,
                    onChanged: (value) => setState(() => isChecked = value),
                    title: const funi.Text('Check'),
                  ),
                  funi.SwitchListTile(
                    value: on,
                    onChanged: (value) => setState(() => on = value),
                    title: const funi.Text('Switch'),
                  ),
                  const funi.RadioListTile<String>(
                    value: 'a',
                    title: funi.Text('Radio'),
                  ),
                  const funi.CheckboxListTile(
                    value: true,
                    onChanged: null,
                    title: funi.Text('Disabled'),
                  ),
                  funi.CheckboxListTile(
                    value: true,
                    onChanged: (_) {},
                    title: const funi.Text('Two lines'),
                    subtitle: const funi.Text('Subtitle'),
                    secondary: const funi.Icon(funi.Icons.add),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _settle();
    final tiles = _all('.funi-list-tile');
    expect(tiles, hasLength(5));
    expect(
      [for (final tile in tiles) tile.getAttribute('role')],
      ['checkbox', 'switch', 'radio', 'checkbox', 'checkbox'],
    );
    expect(
      [for (final tile in tiles) tile.getAttribute('aria-checked')],
      ['false', 'false', 'false', 'true', 'true'],
    );
    expect(
      [for (final tile in tiles) tile.getAttribute('tabindex')],
      ['0', '0', '0', null, '0'],
    );
    expect(tiles[3].getAttribute('aria-disabled'), 'true');
    // Only the tiles are controls: what is in them is their look.
    expect(_all('.funi-list-tile button'), isEmpty);

    /// The rect of [selector] in tile [index], from the top left of the tile.
    List<double> inTile(int index, String selector) {
      final tile = tiles[index].getBoundingClientRect();
      final rect = tiles[index]
          .querySelector(selector)!
          .getBoundingClientRect();
      return [
        _round(rect.left - tile.left),
        _round(rect.top - tile.top),
        _round(rect.width),
        _round(rect.height),
      ];
    }

    // Flutter's (selection_test of funi_ui_flutter): a 56 tile, the control
    // shrunk (40 high), a checkbox and a switch after the title, a radio
    // before.
    for (final index in [0, 1, 2, 3]) {
      final tile = tiles[index].getBoundingClientRect();
      expect([_round(tile.width), _round(tile.height)], [300, 56]);
    }
    expect(inTile(0, '.funi-checkbox'), [236, 8, 40, 40]);
    expect(inTile(0, '.funi-list-tile-title').first, 16);
    expect(inTile(1, '.funi-switch'), [216, 8, 60, 40]);
    // Off: a 16 thumb, centered 20 from the left of the switch and from its
    // top.
    final toggle = tiles[1].querySelector('.funi-switch')!;
    final thumb = tiles[1].querySelector('.funi-switch-thumb')!;
    final toggleRect = toggle.getBoundingClientRect();
    final thumbRect = thumb.getBoundingClientRect();
    expect(_round(thumbRect.width), 16);
    expect(_round(thumbRect.top - toggleRect.top + thumbRect.height / 2), 20);
    expect(inTile(2, '.funi-radio'), [16, 8, 40, 40]);
    expect(inTile(2, '.funi-list-tile-title').first, 72);
    // A subtitle and a secondary icon: 72, the icon before, the box after.
    expect(_round(tiles[4].getBoundingClientRect().height), 72);
    expect(inTile(4, '.funi-checkbox'), [236, 16, 40, 40]);
    expect(inTile(4, '.funi-icon'), [16, 24, 24, 24]);
    expect(inTile(4, '.funi-list-tile-title').first, 56);

    for (final tile in tiles) {
      tile.click();
    }
    await _settle();
    expect(isChecked, isTrue);
    expect(on, isTrue);
    expect(picked, 'a');
    expect(
      [
        for (final tile in _all('.funi-list-tile'))
          tile.getAttribute('aria-checked'),
      ],
      ['true', 'true', 'true', 'true', 'true'],
    );
    // The keyboard: Space toggles the tile.
    _key(_all('.funi-list-tile')[0], ' ');
    await _settle();
    expect(isChecked, isFalse);
  });

  testClient('chips: Flutter\'s geometry and colors, a tap', (tester) async {
    final selection = <String>{'b'};
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          _Host(
            (setState) => funi.Wrap(
              children: [
                for (final id in ['a', 'b'])
                  funi.FilterChip(
                    label: funi.Text('Filter $id'),
                    selected: selection.contains(id),
                    onSelected: (on) => setState(
                      () => on ? selection.add(id) : selection.remove(id),
                    ),
                  ),
                const funi.FilterChip(
                  label: funi.Text('Off'),
                  onSelected: null,
                ),
                funi.ChoiceChip(
                  label: const funi.Text('Choice'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await _settle();
    final chips = _all('.funi-chip');
    expect(chips, hasLength(4));
    expect(
      [for (final chip in chips) chip.getAttribute('aria-pressed')],
      ['false', 'true', 'false', 'true'],
    );
    expect(chips[2].hasAttribute('disabled'), isTrue);
    final theme = funi.ThemeData();
    final colors = theme.colorScheme;
    for (final (index, chip) in chips.indexed) {
      final selected = index == 1 || index == 3;
      final reason = 'chip $index';
      final tap = chip.getBoundingClientRect();
      final boxElement = chip.querySelector('.funi-chip-box')!;
      final box = boxElement.getBoundingClientRect();
      final label = chip.querySelector('.funi-text')!.getBoundingClientRect();
      // The visible chip: 38 high in its 48 tap target, its label 17 from
      // its side (37 after a check mark), 20 high.
      expect(_round(tap.height), 48, reason: reason);
      expect(_round(box.height), 38, reason: reason);
      expect(_round(box.top - tap.top), 5, reason: reason);
      expect(_round(box.width), _round(tap.width), reason: reason);
      expect(_round(label.height), 20, reason: reason);
      expect(_round(label.top - tap.top), 14, reason: reason);
      expect(_round(label.left - tap.left), selected ? 37 : 17, reason: reason);
      expect(
        _round(tap.width - label.width),
        selected ? 54 : 34,
        reason: reason,
      );
      expect(_computed(boxElement, 'border-top-width'), '1px', reason: reason);
      expect(
        _computed(boxElement, 'border-top-left-radius'),
        '8px',
        reason: reason,
      );
      final check = chip.querySelector('.funi-chip-check');
      expect(check != null, selected, reason: reason);
      if (check != null) {
        final slot = check.getBoundingClientRect();
        expect(
          [
            _round(slot.left - tap.left),
            _round(slot.top - tap.top),
            slot.width,
            slot.height,
          ],
          [9, 14, 20, 20],
          reason: reason,
        );
      }
    }
    final labelStyle = theme.textTheme.labelLarge;
    final label = chips[0].querySelector('.funi-chip-label')!;
    expect(_computed(label, 'font-size'), '${labelStyle.fontSize!.round()}px');
    expect(_computed(label, 'font-weight'), '${labelStyle.fontWeight!.value}');
    // Unselected, selected, disabled.
    expect(_computed(label, 'color'), _rgb(colors.onSurfaceVariant));
    expect(
      _computed(chips[0].querySelector('.funi-chip-box')!, 'border-top-color'),
      _rgb(colors.outlineVariant),
    );
    final selectedBox = chips[1].querySelector('.funi-chip-box')!;
    expect(
      _computed(selectedBox, 'background-color'),
      _rgb(colors.secondaryContainer),
    );
    expect(_computed(selectedBox, 'border-top-color'), 'rgba(0, 0, 0, 0)');
    expect(
      _computed(chips[1].querySelector('.funi-chip-label')!, 'color'),
      _rgb(colors.onSecondaryContainer),
    );
    expect(
      _computed(chips[1].querySelector('.funi-chip-check')!, 'color'),
      _rgb(colors.onSecondaryContainer),
    );
    final offLabel = chips[2].querySelector('.funi-chip-label')!;
    expect(_computed(offLabel, 'color'), _rgb(colors.onSurface));
    expect(_computed(offLabel, 'opacity'), '0.38');

    chips[0].click();
    await _settle();
    expect(selection, {'a', 'b'});
  });

  testClient('a short chip: a tap target 48 wide, the chip in its middle', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.Align(
            alignment: funi.Alignment.topLeft,
            child: funi.ChoiceChip(
              label: const funi.Text('S'),
              selected: false,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await _settle();
    final tap = _rect('.funi-chip');
    final box = _rect('.funi-chip-box');
    final label = _rect('.funi-chip .funi-text');
    expect([_round(tap.width), _round(tap.height)], [48, 48]);
    // Flutter's (selection_test of funi_ui_flutter): the label and 34.
    expect(_round(box.width), _round(label.width + 34));
    expect(box.width, lessThan(48));
    expect(_round(box.left - tap.left), _round((48 - box.width) / 2));
    expect(_round(box.top - tap.top), 5);
  });

  testClient('chips: a tap toggles them', (tester) async {
    final selection = <String>{'a', 'b'};
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          _Host(
            (setState) => funi.Wrap(
              children: [
                for (final id in ['a', 'b'])
                  funi.FilterChip(
                    label: funi.Text('Filter $id'),
                    selected: selection.contains(id),
                    onSelected: (on) => setState(
                      () => on ? selection.add(id) : selection.remove(id),
                    ),
                  ),
                const funi.FilterChip(
                  label: funi.Text('Off'),
                  onSelected: null,
                ),
                funi.ChoiceChip(
                  label: const funi.Text('Choice'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await _settle();
    _all('.funi-chip')[1].click();
    await _settle();
    expect(selection, {'a'});
    expect(
      [
        for (final chip in _all('.funi-chip'))
          chip.getAttribute('aria-pressed'),
      ],
      ['true', 'false', 'false', 'true'],
    );
  });

  final decorations = <String, funi.InputDecoration>{
    'underline': const funi.InputDecoration(labelText: 'Label'),
    'filled': const funi.InputDecoration(labelText: 'Label', filled: true),
    'outline': const funi.InputDecoration(
      labelText: 'Label',
      border: funi.OutlineInputBorder(),
    ),
    'outline prefix': const funi.InputDecoration(
      labelText: 'Label',
      border: funi.OutlineInputBorder(),
      prefixIcon: funi.Icon(funi.Icons.add),
    ),
    'underline prefix': const funi.InputDecoration(
      labelText: 'Label',
      prefixIcon: funi.Icon(funi.Icons.add),
    ),
    'outline helper': const funi.InputDecoration(
      labelText: 'Label',
      border: funi.OutlineInputBorder(),
      helperText: 'Help',
    ),
    'no label': const funi.InputDecoration(),
    'dense outline': const funi.InputDecoration(
      labelText: 'Label',
      border: funi.OutlineInputBorder(),
      isDense: true,
    ),
  };
  for (final MapEntry(key: name, value: decoration) in decorations.entries) {
    for (final value in [null, 'b']) {
      testClient('dropdown field layout, $name, $value: Flutter\'s', (
        tester,
      ) async {
        tester.pumpComponent(
          funiUiJaspr.component(
            _app(
              funi.DropdownButtonFormField<String>(
                initialValue: value,
                decoration: decoration,
                items: const [
                  funi.DropdownMenuItem(value: 'a', child: funi.Text('Alpha')),
                  funi.DropdownMenuItem(value: 'b', child: funi.Text('Beta')),
                ],
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await _settle();
        // The layout funi_ui_flutter's selection_test checks on Flutter's
        // DropdownButtonFormField.
        final layout = InputDecoratorLayout.of(
          decoration,
          inputHeight: 24,
          labelFontSize: 16,
          labelHeight: 16,
          trailingWidth: 24,
        );
        final box = _rect('.funi-field-box');
        expect(_round(box.width), 300);
        expect(_round(box.height), layout.containerHeight, reason: 'height');
        final content = _rect('.funi-dropdown-value');
        expect(_round(content.left - box.left), layout.inputStart);
        expect(_round(content.top - box.top), layout.inputTop, reason: 'top');
        expect(_round(box.right - content.right), layout.inputEnd);
        expect(_round(content.height), 24);
        final arrow = _rect('.funi-dropdown-icon .funi-icon');
        expect([arrow.width, arrow.height], [24, 24]);
        expect(_round(box.right - arrow.right), layout.trailingEnd);
        expect(
          _round(arrow.top - box.top),
          (layout.containerHeight - 24) / 2,
          reason: 'arrow top',
        );
        // The list of the browser, over the whole box.
        final select = _one('select') as web.HTMLSelectElement;
        final selectRect = select.getBoundingClientRect();
        expect(
          [
            selectRect.left,
            selectRect.top,
            selectRect.width,
            selectRect.height,
          ],
          [box.left, box.top, box.width, box.height],
        );
        expect(select.value, value == null ? '' : '1');
        if (value != null) {
          final text = _one('.funi-dropdown-value .funi-text');
          expect(text.textContent, 'Beta');
          final rect = text.getBoundingClientRect();
          expect(_round(rect.left), _round(content.left));
          expect(_round(rect.top), _round(content.top));
          expect(_round(rect.height), 24);
          // The theme's titleMedium.
          final style = funi.ThemeData().textTheme.titleMedium;
          expect(_computed(text, 'font-size'), '${style.fontSize!.round()}px');
          expect(_computed(text, 'font-weight'), '${style.fontWeight!.value}');
          if (decoration.labelText != null) {
            final label = _rect('.funi-field-label');
            expect(_round(label.left - box.left), layout.floatingLabelStart);
            expect(_round(label.top - box.top), layout.floatingLabelTop);
          }
        } else {
          expect(_one('.funi-dropdown-value').textContent, isEmpty);
          if (decoration.labelText != null) {
            // No item: the label in the field, as an empty text field.
            final label = _rect('.funi-field-label');
            expect(_round(label.left - box.left), layout.labelStart);
            expect(
              _round(label.top - box.top),
              (layout.containerHeight - 16) / 2,
            );
          }
        }
      });
    }
  }

  testClient('DropdownButtonFormField: picked, validated, reset by its Form', (
    tester,
  ) async {
    final formKey = funi.GlobalKey<funi.FormState>();
    final changes = <String?>[];
    var taps = 0;
    String? saved;
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.Form(
            key: formKey,
            child: funi.DropdownButtonFormField<String>(
              decoration: const funi.InputDecoration(labelText: 'Label'),
              hint: const funi.Text('Pick one'),
              items: [
                const funi.DropdownMenuItem(
                  value: 'a',
                  child: funi.Text('Alpha'),
                ),
                funi.DropdownMenuItem(
                  value: 'b',
                  onTap: () => taps++,
                  child: const funi.Text('Beta'),
                ),
                const funi.DropdownMenuItem(
                  value: 'c',
                  enabled: false,
                  child: funi.Text('Gamma'),
                ),
              ],
              onChanged: changes.add,
              onSaved: (value) => saved = value,
              validator: (value) => value == null ? 'Required' : null,
            ),
          ),
        ),
      ),
    );
    await _settle();
    web.HTMLSelectElement select() => _one('select') as web.HTMLSelectElement;
    // The options: none (hidden), then the items.
    final options = _all('select option');
    expect(
      [for (final option in options) option.textContent],
      ['', 'Alpha', 'Beta', 'Gamma'],
    );
    expect(
      [for (final option in options) option.hasAttribute('disabled')],
      [true, false, false, true],
    );
    expect(select().value, '');
    // A hint: shown in the field, the label floating over it.
    expect(_one('.funi-dropdown-value').textContent, 'Pick one');
    expect(_one('.funi-field').classList.contains('funi-field-float'), isTrue);
    // The label names the list.
    expect(_one('label').getAttribute('for'), select().id);

    expect(formKey.currentState!.validate(), isFalse);
    await _settle();
    expect(_one('.funi-field-helper').textContent, 'Required');
    expect(select().getAttribute('aria-invalid'), 'true');

    // A disabled item is not picked (a browser does not let the user).
    select().value = '2';
    select().dispatchEvent(web.Event('change', web.EventInit(bubbles: true)));
    await _settle();
    expect(changes, isEmpty);
    expect(select().value, '');

    // The user picks Beta in the list of the browser.
    select().value = '1';
    select().dispatchEvent(web.Event('change', web.EventInit(bubbles: true)));
    await _settle();
    expect(changes, ['b']);
    expect(taps, 1);
    expect(_one('.funi-dropdown-value').textContent, 'Beta');
    expect(select().value, '1');
    expect(formKey.currentState!.validate(), isTrue);
    await _settle();
    expect(web.document.querySelector('.funi-field-helper'), isNull);
    formKey.currentState!.save();
    expect(saved, 'b');

    formKey.currentState!.reset();
    await _settle();
    expect(changes, ['b', null]);
    expect(_one('.funi-dropdown-value').textContent, 'Pick one');
    expect(select().value, '');
  });

  testClient('dropdown field: disabled without onChanged', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.DropdownButtonFormField<String>(
            initialValue: 'a',
            decoration: const funi.InputDecoration(labelText: 'Label'),
            items: const [
              funi.DropdownMenuItem(value: 'a', child: funi.Text('Alpha')),
            ],
            onChanged: null,
          ),
        ),
      ),
    );
    await _settle();
    expect((_one('select') as web.HTMLSelectElement).disabled, isTrue);
    expect(
      _one('.funi-field').classList.contains('funi-field-disabled'),
      isTrue,
    );
    // Flutter's disabled color: black at 38%.
    expect(
      _computed(_one('.funi-dropdown-value'), 'color'),
      'rgba(0, 0, 0, 0.38)',
    );
  });

  testClient('DropdownButtonFormField: its menu, Flutter\'s (the canvas, '
      'rows in the style of the field)', (tester) async {
    final theme = funi.ThemeData();
    final changes = <String?>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.DropdownButtonFormField<String>(
            initialValue: 'b',
            decoration: const funi.InputDecoration(labelText: 'Label'),
            items: const [
              funi.DropdownMenuItem(value: 'a', child: funi.Text('Alpha')),
              funi.DropdownMenuItem(value: 'b', child: funi.Text('Beta')),
              funi.DropdownMenuItem(
                value: 'c',
                enabled: false,
                child: funi.Text('Gamma'),
              ),
            ],
            onChanged: changes.add,
          ),
        ),
      ),
    );
    await _settle();
    final select = _one('select') as web.HTMLSelectElement;
    final focusCalls = _focusCalls;
    final pressed = _press(select);
    expect(pressed, isFalse);
    // The focus in the `<select>`.
    expect(_focusCalls, focusCalls + 1);
    await _settle();
    final menu = _one('.funi-menu');
    final box = _rect('.funi-field-box');
    expect(menu.getAttribute('aria-label'), 'Label');
    expect(menu.getBoundingClientRect().top, closeTo(box.bottom, 0.6));
    // 8 at least from the edge of the window (Flutter's).
    expect(
      menu.getBoundingClientRect().left,
      closeTo(box.left < 8 ? 8 : box.left, 0.6),
    );
    expect(
      menu.getBoundingClientRect().width,
      greaterThanOrEqualTo(box.width - 0.6),
    );
    // Flutter's DropdownButton menu: the canvas, a 2 radius, rows 48 high,
    // 16 on their sides, in titleMedium; the selected one highlighted.
    expect(_computed(menu, 'background-color'), _rgb(theme.canvasColor));
    expect(_computed(menu, 'border-top-left-radius'), '2px');
    final rows = _all('.funi-menu-item');
    expect(
      [for (final row in rows) row.textContent],
      ['Alpha', 'Beta', 'Gamma'],
    );
    expect(rows[0].getBoundingClientRect().height, 48);
    expect(_computed(rows[0], 'padding-left'), '16px');
    expect(
      _computed(rows[0], 'font-size'),
      '${theme.textTheme.titleMedium.fontSize!.round()}px',
    );
    expect(rows[1].classList.contains('funi-menu-item-highlighted'), isTrue);
    expect(rows[2].getAttribute('aria-disabled'), 'true');
    // Up from Beta: Alpha; Enter picks it.
    _key(select, 'ArrowUp');
    await _settle();
    expect(rows[0].isConnected, isTrue);
    expect(_one('.funi-menu-item-highlighted').textContent, 'Alpha');
    _key(select, 'Enter');
    await _settle();
    expect(changes, ['a']);
    expect(_all('.funi-menu'), isEmpty);
    expect(select.value, '0');
    // A click on an item.
    _press(select);
    await _settle();
    _all('.funi-menu-item')[1].click();
    await _settle();
    expect(changes, ['a', 'b']);
    expect(select.value, '1');
  });
}
