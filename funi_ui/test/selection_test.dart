// What the form controls compute without a renderer: the html tokens of the
// autofill hints, the side of the control of a list tile, the item and the
// hint of a dropdown field, the place of its arrow.
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:test/test.dart';

void main() {
  test('autofill hints: their html autocomplete tokens', () {
    expect(autofillHintHtmlToken(AutofillHints.email), 'email');
    expect(autofillHintHtmlToken(AutofillHints.givenName), 'given-name');
    expect(autofillHintHtmlToken(AutofillHints.familyName), 'family-name');
    expect(autofillHintHtmlToken(AutofillHints.telephoneNumber), 'tel');
    expect(autofillHintHtmlToken(AutofillHints.postalCode), 'postal-code');
    expect(autofillHintHtmlToken(AutofillHints.birthday), 'bday');
    expect(
      autofillHintHtmlToken(AutofillHints.organizationName),
      'organization',
    );
    expect(
      autofillHintHtmlToken(AutofillHints.streetAddressLine1),
      'address-line1',
    );
    // Not in the map of Flutter's web engine, which leaves them as they
    // are (a browser then ignores them).
    expect(autofillHintHtmlToken(AutofillHints.addressCity), 'address-level2');
    expect(autofillHintHtmlToken(AutofillHints.addressState), 'address-level1');
    // An html token, or a hint of the app: as it is.
    expect(autofillHintHtmlToken('address-level2'), 'address-level2');
    expect(autofillHintHtmlToken('section-a'), 'section-a');
  });

  test('list tiles with a control: its side, its state', () {
    const title = Text('Title');
    void onChanged(bool? value) {}
    // A radio before the title, a checkbox and a switch after, unless told.
    expect(
      const RadioListTile<int>(value: 1, title: title).controlLeading,
      isTrue,
    );
    expect(
      CheckboxListTile(value: true, onChanged: onChanged).controlLeading,
      isFalse,
    );
    expect(
      SwitchListTile(value: true, onChanged: onChanged).controlLeading,
      isFalse,
    );
    expect(
      CheckboxListTile(
        value: true,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
      ).controlLeading,
      isTrue,
    );
    expect(
      const RadioListTile<int>(
        value: 1,
        controlAffinity: ListTileControlAffinity.trailing,
      ).controlLeading,
      isFalse,
    );
    expect(
      CheckboxListTile(
        value: true,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.platform,
      ).controlLeading,
      isFalse,
    );

    // Disabled without a callback, or when told: its checkbox is too.
    expect(CheckboxListTile(value: true, onChanged: onChanged).isEnabled, true);
    expect(
      const CheckboxListTile(value: true, onChanged: null).isEnabled,
      isFalse,
    );
    final off = CheckboxListTile(
      value: null,
      tristate: true,
      onChanged: onChanged,
      enabled: false,
    );
    expect(off.isEnabled, isFalse);
    expect(off.checkbox.enabled, isFalse);
    expect(off.checkbox.value, isNull);
    expect(off.checkbox.tristate, isTrue);
    expect(const SwitchListTile(value: true, onChanged: null).isEnabled, false);
  });

  test('chips: enabled by their callback', () {
    expect(
      const FilterChip(label: Text('a'), onSelected: null).isEnabled,
      false,
    );
    expect(
      FilterChip(label: const Text('a'), onSelected: (_) {}).isEnabled,
      isTrue,
    );
    expect(
      const FilterChip(label: Text('a'), onSelected: null).selected,
      false,
    );
    expect(const ChoiceChip(label: Text('a'), selected: true).isEnabled, false);
    // A style of the chip over the theme's.
    final style = resolveChipStyle(
      FilterChip(
        label: const Text('a'),
        selected: true,
        showCheckmark: false,
        selectedColor: const Color(0xFF00FF00),
        labelStyle: const TextStyle(fontSize: 20),
        side: const BorderSide(color: Color(0xFFFF0000), width: 2),
        onSelected: (_) {},
      ),
      ThemeData(),
    );
    expect(style.background, const Color(0xFF00FF00));
    expect(style.showCheckmark, isFalse);
    expect(style.labelStyle.fontSize, 20);
    expect(
      style.labelStyle.fontWeight,
      ThemeData().textTheme.labelLarge.fontWeight,
    );
    expect(style.side.width, 2);
  });

  test('dropdown field: its item, its hint, enabled or not', () {
    const items = [
      DropdownMenuItem<Object?>(value: 'a', child: Text('Alpha')),
      DropdownMenuItem<Object?>(value: 'b', child: Text('Beta')),
    ];
    void onChanged(Object? value) {}
    final field = RawDropdownField(
      items: items,
      value: 'b',
      onChanged: onChanged,
    );
    expect(field.isEnabled, isTrue);
    expect(field.selectedItem, same(items[1]));
    expect(field.effectiveHint, isNull);
    // The value of no item: none selected.
    expect(
      RawDropdownField(
        items: items,
        value: 'z',
        onChanged: onChanged,
      ).selectedItem,
      isNull,
    );
    // No callback, or no item: disabled.
    expect(
      const RawDropdownField(items: items, onChanged: null).isEnabled,
      isFalse,
    );
    expect(
      RawDropdownField(items: const [], onChanged: onChanged).isEnabled,
      isFalse,
    );
    expect(
      RawDropdownField(items: null, onChanged: onChanged).isEnabled,
      false,
    );
    // The hint: the widget, else the text of the decoration; that of a
    // disabled field when it has one.
    const hint = Text('Hint');
    const disabledHint = Text('Disabled');
    expect(
      RawDropdownField(
        items: items,
        hint: hint,
        disabledHint: disabledHint,
        onChanged: onChanged,
      ).effectiveHint,
      same(hint),
    );
    expect(
      const RawDropdownField(
        items: items,
        hint: hint,
        disabledHint: disabledHint,
        onChanged: null,
      ).effectiveHint,
      same(disabledHint),
    );
    expect(
      const RawDropdownField(
        items: items,
        hint: hint,
        onChanged: null,
      ).effectiveHint,
      same(hint),
    );
    final fromDecoration = RawDropdownField(
      items: items,
      decoration: const InputDecoration(hintText: 'Pick'),
      onChanged: onChanged,
    ).effectiveHint;
    expect((fromDecoration! as Text).data, 'Pick');
  });

  test('field layout: a trailing control (the arrow of a dropdown)', () {
    InputDecoratorLayout layout(
      InputDecoration decoration, {
      double trailingWidth = 24,
    }) => InputDecoratorLayout.of(
      decoration,
      inputHeight: 24,
      labelFontSize: 16,
      labelHeight: 16,
      trailingWidth: trailingWidth,
    );
    // Flutter's dropdown: the arrow at the padding of the field, the text 4
    // before it.
    final underline = layout(const InputDecoration(labelText: 'Label'));
    expect(underline.trailingEnd, 0);
    expect(underline.inputEnd, 28);
    final outline = layout(
      const InputDecoration(labelText: 'Label', border: OutlineInputBorder()),
    );
    expect(outline.trailingEnd, 12);
    expect(outline.inputEnd, 40);
    expect(outline.containerHeight, 56);
    // None: the layout of a text field.
    final plain = layout(
      const InputDecoration(labelText: 'Label', border: OutlineInputBorder()),
      trailingWidth: 0,
    );
    expect(plain.inputEnd, 16);
    expect(plain.containerHeight, outline.containerHeight);
    expect(plain.inputTop, outline.inputTop);
    expect(plain.inputStart, outline.inputStart);
  });
}
