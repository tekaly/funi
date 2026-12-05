// The DropdownMenu of funi on Flutter: Flutter's own, its width rule (the
// one the html renderer follows) pinned in the test font (a glyph is as
// wide as the font size), the picks, the controller kept in step.
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

const _sizes = [
  funi.DropdownMenuEntry(value: 's', label: 'Small'),
  funi.DropdownMenuEntry(value: 'm', label: 'Medium'),
  funi.DropdownMenuEntry(value: 'l', label: 'Large'),
];

Future<void> _pump(WidgetTester tester, funi.Widget menu) async {
  await tester.pumpWidget(
    funiUiFlutter.widget(
      funi.MaterialApp(
        home: funi.Scaffold(
          body: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [menu],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

m.Size _fieldSize(WidgetTester tester) =>
    tester.getSize(find.byType(m.TextField));

void main() {
  testWidgets('Flutter\'s DropdownMenu, its width: the widest entry', (
    tester,
  ) async {
    await _pump(
      tester,
      const funi.DropdownMenu<String>(
        label: funi.Text('Size'),
        dropdownMenuEntries: _sizes,
      ),
    );
    expect(find.byType(m.DropdownMenu<Object?>), findsOneWidget);
    // Medium in labelLarge (6 x 14, its letter spacing 6 x 0.1) in its
    // menu button (12 + 4 before, 12 after), the arrow (56), the start
    // (16).
    final size = _fieldSize(tester);
    expect(size.width, closeTo(16 + 84.6 + 12 + 56 + 16, 0.01));
    expect(size.height, 56);
  });

  testWidgets('its width: the label, the leading icon, 112 at least', (
    tester,
  ) async {
    await _pump(
      tester,
      const funi.DropdownMenu<String>(
        label: funi.Text('Your size'),
        leadingIcon: funi.Icon(funi.Icons.search),
        dropdownMenuEntries: _sizes,
      ),
    );
    // The label in bodyLarge (9 x 16, its letter spacing 9 x 0.5, 4 on
    // each side), the arrow, the leading icon (24, 8 on each side).
    expect(_fieldSize(tester).width, closeTo(4 + 148.5 + 4 + 56 + 40, 0.01));
    // A new menu (a key): Flutter measures the entries of its first build
    // only, an update keeps that width.
    await _pump(
      tester,
      const funi.DropdownMenu<String>(
        key: funi.ValueKey('short'),
        showTrailingIcon: false,
        dropdownMenuEntries: [funi.DropdownMenuEntry(value: 'a', label: 'A')],
      ),
    );
    expect(_fieldSize(tester).width, 112);
    await _pump(
      tester,
      const funi.DropdownMenu<String>(
        key: funi.ValueKey('fixed'),
        width: 240,
        dropdownMenuEntries: _sizes,
      ),
    );
    expect(_fieldSize(tester).width, 240);
  });

  testWidgets('a pick: the label in the field, the value told, typed', (
    tester,
  ) async {
    final picked = <String?>[];
    final controller = funi.TextEditingController();
    await _pump(
      tester,
      funi.DropdownMenu<String>(
        initialSelection: 'm',
        controller: controller,
        onSelected: picked.add,
        dropdownMenuEntries: _sizes,
      ),
    );
    expect(controller.text, 'Medium');
    await tester.tap(find.byType(m.TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(m.MenuItemButton, 'Large').last);
    await tester.pumpAndSettle();
    expect(picked, ['l']);
    expect(controller.text, 'Large');
    // The controller of the app: cleared, the field is.
    controller.clear();
    await tester.pump();
    expect(
      tester.widget<m.TextField>(find.byType(m.TextField)).controller!.text,
      '',
    );
  });

  testWidgets('a disabled menu, its helper and error', (tester) async {
    await _pump(
      tester,
      const funi.DropdownMenu<String>(
        enabled: false,
        helperText: 'Pick one',
        errorText: 'Required',
        dropdownMenuEntries: _sizes,
      ),
    );
    final menu = tester.widget<m.DropdownMenu<Object?>>(
      find.byType(m.DropdownMenu<Object?>),
    );
    expect(menu.enabled, isFalse);
    expect(menu.errorText, 'Required');
    expect(find.text('Required'), findsOneWidget);
  });
  testWidgets('the text typed: its filter, its search, editable or not', (
    tester,
  ) async {
    await _pump(
      tester,
      const funi.DropdownMenu<String>(
        enableFilter: true,
        enableSearch: false,
        requestFocusOnTap: true,
        dropdownMenuEntries: _sizes,
      ),
    );
    var menu = tester.widget<m.DropdownMenu<Object?>>(
      find.byType(m.DropdownMenu<Object?>),
    );
    expect(menu.enableFilter, isTrue);
    expect(menu.enableSearch, isFalse);
    expect(menu.requestFocusOnTap, isTrue);
    expect(menu.selectOnly, isFalse);
    await _pump(
      tester,
      const funi.DropdownMenu<String>(
        selectOnly: true,
        dropdownMenuEntries: _sizes,
      ),
    );
    menu = tester.widget<m.DropdownMenu<Object?>>(
      find.byType(m.DropdownMenu<Object?>),
    );
    expect(menu.enableFilter, isFalse);
    expect(menu.enableSearch, isTrue);
    expect(menu.selectOnly, isTrue);
  });
}
