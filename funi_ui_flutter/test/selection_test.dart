// The controls of a form, text fields apart: the autofill group, the radio
// buttons, the list tiles with a control, the chips and the dropdown field
// are Flutter's own, and what funi computes for the html renderer (colors,
// the layout of the dropdown field) is what Flutter shows.
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

/// [child] 300 wide, at the top left of a Material app.
Future<void> _pump(WidgetTester tester, funi.Widget child) async {
  // From scratch: no animation from the widgets of the pump before.
  await tester.pumpWidget(const m.SizedBox());
  await tester.pumpWidget(
    funiUiFlutter.widget(
      funi.MaterialApp(
        home: funi.Material(
          child: funi.Align(
            alignment: funi.Alignment.topLeft,
            child: funi.SizedBox(width: 300, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

funi.Color _funiColor(m.Color color) => funi.Color(color.toARGB32());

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
  testWidgets('AutofillGroup: native, the hints of its fields', (tester) async {
    await _pump(
      tester,
      const funi.AutofillGroup(
        child: funi.Column(
          children: [
            funi.TextField(autofillHints: [funi.AutofillHints.givenName]),
            funi.TextField(autofillHints: [funi.AutofillHints.addressCity]),
          ],
        ),
      ),
    );
    expect(find.byType(m.AutofillGroup), findsOneWidget);
    final fields = tester.widgetList<m.TextField>(find.byType(m.TextField));
    expect(
      [for (final field in fields) field.autofillHints],
      [
        [funi.AutofillHints.givenName],
        [funi.AutofillHints.addressCity],
      ],
    );
  });

  test('autofill hints: Flutter\'s names, their html tokens', () {
    expect(funi.AutofillHints.givenName, m.AutofillHints.givenName);
    expect(funi.AutofillHints.addressCity, m.AutofillHints.addressCity);
    expect(funi.AutofillHints.telephoneNumber, m.AutofillHints.telephoneNumber);
    expect(
      funi.autofillHintHtmlToken(funi.AutofillHints.givenName),
      'given-name',
    );
    expect(
      funi.autofillHintHtmlToken(funi.AutofillHints.telephoneNumber),
      'tel',
    );
    // Not in Flutter's web engine map: the html token of a city.
    expect(
      funi.autofillHintHtmlToken(funi.AutofillHints.addressCity),
      'address-level2',
    );
    // A token already, or an unknown hint: as it is.
    expect(funi.autofillHintHtmlToken('address-level2'), 'address-level2');
    expect(funi.autofillHintHtmlToken('custom'), 'custom');
  });

  testWidgets('RadioGroup and Radio: native, a tap picks a value', (
    tester,
  ) async {
    String? picked = 'a';
    await _pump(
      tester,
      _Host(
        (setState) => funi.RadioGroup<String>(
          groupValue: picked,
          onChanged: (value) => setState(() => picked = value),
          child: const funi.Row(
            children: [
              funi.Radio<String>(value: 'a'),
              funi.Radio<String>(value: 'b'),
              funi.Radio<String>(value: 'c', enabled: false),
            ],
          ),
        ),
      ),
    );
    final radios = find.byType(m.Radio<Object?>);
    expect(radios, findsNWidgets(3));
    expect(tester.getSize(radios.first), const m.Size(48, 48));
    await tester.tap(radios.at(1));
    await tester.pumpAndSettle();
    expect(picked, 'b');
    expect(
      tester
          .widget<m.RadioGroup<Object?>>(find.byType(m.RadioGroup<Object?>))
          .groupValue,
      'b',
    );
    // A disabled radio is not picked.
    await tester.tap(radios.at(2));
    await tester.pumpAndSettle();
    expect(picked, 'b');
  });

  test('radio colors: the Material 3 defaults', () {
    final theme = funi.ThemeData();
    final colors = theme.colorScheme;
    ({funi.Color fill, funi.Color? overlay}) resolve(
      Set<funi.WidgetState> states, {
      funi.Color? activeColor,
    }) => funi.resolveRadioColors(activeColor, null, theme, states);
    expect(resolve({}).fill, colors.onSurfaceVariant);
    expect(resolve({}).overlay, isNull);
    expect(resolve({funi.WidgetState.selected}).fill, colors.primary);
    expect(resolve({funi.WidgetState.hovered}).fill, colors.onSurface);
    expect(
      resolve({funi.WidgetState.hovered}).overlay,
      colors.onSurface.withValues(alpha: 0.08),
    );
    expect(
      resolve({funi.WidgetState.selected, funi.WidgetState.hovered}).overlay,
      colors.primary.withValues(alpha: 0.08),
    );
    expect(
      resolve({funi.WidgetState.selected, funi.WidgetState.disabled}).fill,
      colors.onSurface.withValues(alpha: 0.38),
    );
    const red = funi.Color(0xFFFF0000);
    expect(resolve({funi.WidgetState.selected}, activeColor: red).fill, red);
    expect(resolve({}, activeColor: red).fill, colors.onSurfaceVariant);
  });

  testWidgets('list tiles with a control: native, a tap on the tile', (
    tester,
  ) async {
    bool? checked = false;
    var on = false;
    String? picked;
    await _pump(
      tester,
      _Host(
        (setState) => funi.RadioGroup<String>(
          groupValue: picked,
          onChanged: (value) => setState(() => picked = value),
          child: funi.Column(
            children: [
              funi.CheckboxListTile(
                value: checked,
                onChanged: (value) => setState(() => checked = value),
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
            ],
          ),
        ),
      ),
    );
    expect(find.byType(m.CheckboxListTile), findsNWidgets(2));
    expect(find.byType(m.SwitchListTile), findsOneWidget);
    expect(find.byType(m.RadioListTile<Object?>), findsOneWidget);
    // What the html renderer reproduces: a 56 tile, the control shrunk
    // (40 high), a checkbox and a switch after the title, a radio before.
    expect(
      tester.getRect(find.byType(m.CheckboxListTile).first),
      const m.Rect.fromLTWH(0, 0, 300, 56),
    );
    expect(
      tester.getRect(find.byType(m.Checkbox).first),
      const m.Rect.fromLTWH(236, 8, 40, 40),
    );
    expect(
      tester.getRect(find.byType(m.Switch)),
      const m.Rect.fromLTWH(216, 64, 60, 40),
    );
    expect(
      tester.getRect(find.byType(m.Radio<Object?>)),
      const m.Rect.fromLTWH(16, 120, 40, 40),
    );
    expect(tester.getTopLeft(find.text('Radio')).dx, 72);
    await tester.tap(find.text('Check'));
    await tester.tap(find.text('Switch'));
    await tester.tap(find.text('Radio'));
    await tester.tap(find.text('Disabled'));
    await tester.pumpAndSettle();
    expect(checked, isTrue);
    expect(on, isTrue);
    expect(picked, 'a');
  });

  testWidgets('chips: native, funi\'s resolved style is Flutter\'s', (
    tester,
  ) async {
    final selection = <String>{'b'};
    funi.Widget chips(void Function(funi.VoidCallback) setState) => funi.Wrap(
      children: [
        for (final id in ['a', 'b'])
          funi.FilterChip(
            label: funi.Text('Filter $id'),
            selected: selection.contains(id),
            onSelected: (on) =>
                setState(() => on ? selection.add(id) : selection.remove(id)),
          ),
        const funi.FilterChip(label: funi.Text('Off'), onSelected: null),
        funi.ChoiceChip(
          label: const funi.Text('Choice'),
          selected: true,
          onSelected: (_) {},
        ),
      ],
    );
    await _pump(tester, _Host(chips));
    expect(find.byType(m.FilterChip), findsNWidgets(3));
    expect(find.byType(m.ChoiceChip), findsOneWidget);

    // The chips as funi resolves them, against what Flutter paints.
    final theme = funi.ThemeData();
    final context = tester.element(find.byType(m.RawChip).first);
    final funiChips = <funi.SelectableChip>[
      funi.FilterChip(label: const funi.Text('a'), onSelected: (_) {}),
      funi.FilterChip(
        label: const funi.Text('b'),
        selected: true,
        onSelected: (_) {},
      ),
      const funi.FilterChip(label: funi.Text('Off'), onSelected: null),
      funi.ChoiceChip(
        label: const funi.Text('Choice'),
        selected: true,
        onSelected: (_) {},
      ),
    ];
    final labels = ['Filter a', 'Filter b', 'Off', 'Choice'];
    expect(m.Theme.of(context).useMaterial3, isTrue);
    for (final (index, chip) in funiChips.indexed) {
      final style = funi.resolveChipStyle(chip, theme);
      final rawChip = find.byType(m.RawChip).at(index);
      final material = tester.widget<m.Material>(
        find.descendant(of: rawChip, matching: find.byType(m.Material)).first,
      );
      final shape = material.shape! as m.RoundedRectangleBorder;
      final reason = labels[index];
      expect(_funiColor(shape.side.color), style.side.color, reason: reason);
      expect(shape.side.width, style.side.width, reason: reason);
      expect(shape.borderRadius, m.BorderRadius.circular(8), reason: reason);
      final labelStyle = m.DefaultTextStyle.of(
        tester.element(find.text(labels[index])),
      ).style;
      expect(
        _funiColor(labelStyle.color!),
        style.labelStyle.color,
        reason: reason,
      );
      expect(labelStyle.fontSize, style.labelStyle.fontSize, reason: reason);
      // The visible chip: 38 high in its 48 tap target, its label 17 from
      // its side (37 after a check mark), as the html renderer lays it out.
      final chipRect = tester.getRect(rawChip);
      final materialRect = tester.getRect(
        find.descendant(of: rawChip, matching: find.byType(m.Material)).first,
      );
      expect(chipRect.height, 48, reason: reason);
      expect(materialRect.height, 38, reason: reason);
      expect(materialRect.top - chipRect.top, 5, reason: reason);
      expect(
        tester.getTopLeft(find.text(labels[index])).dx - chipRect.left,
        chip.selected ? 37 : 17,
        reason: reason,
      );
      expect(
        chipRect.width - tester.getSize(find.text(labels[index])).width,
        chip.selected ? 54 : 34,
        reason: reason,
      );
    }

    await tester.tap(find.text('Filter a'));
    await tester.pumpAndSettle();
    expect(selection, {'a', 'b'});
    await tester.tap(find.text('Filter b'));
    await tester.pumpAndSettle();
    expect(selection, {'a'});
  });

  testWidgets('a short chip: a tap target 48 wide, the chip in its middle', (
    tester,
  ) async {
    // A short label: the tap target is 48 wide at least, the chip in its
    // middle (the html renderer does the same).
    await _pump(
      tester,
      funi.Align(
        alignment: funi.Alignment.topLeft,
        child: funi.ChoiceChip(
          label: const funi.Text(''),
          selected: false,
          onSelected: (_) {},
        ),
      ),
    );
    final shortChip = tester.getRect(find.byType(m.RawChip));
    final shortBox = tester.getRect(
      find
          .descendant(
            of: find.byType(m.RawChip),
            matching: find.byType(m.Material),
          )
          .first,
    );
    expect(shortChip.size, const m.Size(48, 48));
    expect(shortBox.width, 34);
    expect(shortBox.left - shortChip.left, 7);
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
      testWidgets('dropdown field layout, $name, $value: funi\'s', (
        tester,
      ) async {
        await _pump(
          tester,
          funi.DropdownButtonFormField<String>(
            initialValue: value,
            decoration: decoration,
            items: const [
              funi.DropdownMenuItem(value: 'a', child: funi.Text('Alpha')),
              funi.DropdownMenuItem(value: 'b', child: funi.Text('Beta')),
            ],
            onChanged: (_) {},
          ),
        );
        // The layout the html renderer uses.
        final layout = funi.InputDecoratorLayout.of(
          decoration,
          inputHeight: 24,
          labelFontSize: 16,
          labelHeight: 16,
          trailingWidth: 24,
        );
        final helper = decoration.helperText == null ? 0 : 20;
        final field = tester.getRect(find.byType(m.InputDecorator));
        expect(field.width, 300);
        expect(field.height, layout.containerHeight + helper);
        // The selected item (or the place of it) and the arrow.
        final content = tester.getRect(
          find.descendant(
            of: find.byType(m.DropdownButton<Object?>),
            matching: find.byType(m.Row),
          ),
        );
        expect(content.left, layout.inputStart, reason: 'start');
        expect(content.top, layout.inputTop, reason: 'top');
        expect(300 - content.right, layout.inputEnd, reason: 'end');
        expect(content.height, 24);
        final arrow = tester.getRect(find.byIcon(m.Icons.arrow_drop_down));
        expect(arrow.size, const m.Size(24, 24));
        expect(300 - arrow.right, layout.trailingEnd, reason: 'arrow end');
        expect(
          arrow.top,
          (layout.containerHeight - 24) / 2,
          reason: 'arrow top',
        );
        if (value != null) {
          expect(tester.getTopLeft(find.text('Beta')), content.topLeft);
          // The style of the selected item: the theme's titleMedium.
          final style = m.DefaultTextStyle.of(
            tester.element(find.text('Beta')),
          ).style;
          final titleMedium = funi.ThemeData().textTheme.titleMedium;
          expect(style.fontSize, titleMedium.fontSize);
          expect(style.fontWeight!.value, titleMedium.fontWeight!.value);
          expect(style.height, titleMedium.height);
        } else if (decoration.labelText != null) {
          // No item: the label in the field, as an empty text field.
          expect(tester.getTopLeft(find.text('Label')).dx, layout.labelStart);
        }
      });
    }
  }

  testWidgets('DropdownButtonFormField: picked, validated, reset by its Form', (
    tester,
  ) async {
    final formKey = funi.GlobalKey<funi.FormState>();
    final changes = <String?>[];
    String? saved;
    await _pump(
      tester,
      funi.Form(
        key: formKey,
        child: funi.DropdownButtonFormField<String>(
          decoration: const funi.InputDecoration(labelText: 'Label'),
          hint: const funi.Text('Pick one'),
          items: const [
            funi.DropdownMenuItem(value: 'a', child: funi.Text('Alpha')),
            funi.DropdownMenuItem(value: 'b', child: funi.Text('Beta')),
          ],
          onChanged: changes.add,
          onSaved: (value) => saved = value,
          validator: (value) => value == null ? 'Required' : null,
        ),
      ),
    );
    expect(find.text('Pick one'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);

    // Flutter's menu.
    await tester.tap(find.byType(m.DropdownButton<Object?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta').last);
    await tester.pumpAndSettle();
    expect(changes, ['b']);
    expect(find.text('Beta'), findsOneWidget);
    expect(formKey.currentState!.validate(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNothing);
    formKey.currentState!.save();
    expect(saved, 'b');

    formKey.currentState!.reset();
    await tester.pumpAndSettle();
    expect(changes, ['b', null]);
    expect(find.text('Beta'), findsNothing);
    expect(find.text('Pick one'), findsOneWidget);
  });
}
