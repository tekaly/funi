import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

/// A field of [decoration] 300 wide, at the top left of a Material app.
Future<void> _pumpField(
  WidgetTester tester,
  funi.InputDecoration decoration, {
  funi.ThemeData? theme,
  funi.TextEditingController? controller,
  bool? enabled,
}) => tester.pumpWidget(
  funiUiFlutter.widget(
    funi.MaterialApp(
      theme: theme,
      home: funi.Material(
        child: funi.Align(
          alignment: funi.Alignment.topLeft,
          child: funi.SizedBox(
            width: 300,
            child: funi.TextField(
              controller: controller,
              decoration: decoration,
              enabled: enabled,
            ),
          ),
        ),
      ),
    ),
  ),
);

/// The style a text is painted with (its default style merged).
m.TextStyle _paintedStyle(WidgetTester tester, String text) => tester
    .widget<m.RichText>(
      find.descendant(of: find.text(text), matching: find.byType(m.RichText)),
    )
    .text
    .style!;

funi.Color? _color(m.TextStyle style) =>
    style.color == null ? null : funi.Color(style.color!.toARGB32());

void main() {
  const label = 'Label';
  const icon = funi.Icon(funi.Icons.add);
  final decorations = <String, funi.InputDecoration>{
    'underline': const funi.InputDecoration(labelText: label),
    'filled': const funi.InputDecoration(labelText: label, filled: true),
    'outline': const funi.InputDecoration(
      labelText: label,
      border: funi.OutlineInputBorder(),
    ),
    'outline prefix': const funi.InputDecoration(
      labelText: label,
      border: funi.OutlineInputBorder(),
      prefixIcon: icon,
    ),
    'filled suffix': const funi.InputDecoration(
      labelText: label,
      filled: true,
      suffixIcon: icon,
    ),
    'underline prefix': const funi.InputDecoration(
      labelText: label,
      prefixIcon: icon,
    ),
    'no label': const funi.InputDecoration(hintText: 'Hint'),
    'dense filled': const funi.InputDecoration(
      labelText: label,
      filled: true,
      isDense: true,
    ),
    'outline padded': const funi.InputDecoration(
      labelText: label,
      border: funi.OutlineInputBorder(),
      contentPadding: funi.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    'none': const funi.InputDecoration(
      labelText: label,
      border: funi.InputBorder.none,
    ),
  };

  for (final MapEntry(key: name, value: decoration) in decorations.entries) {
    testWidgets('text field layout, $name: funi\'s is Flutter\'s', (
      tester,
    ) async {
      final controller = funi.TextEditingController();
      await _pumpField(tester, decoration, controller: controller);
      await tester.pumpAndSettle();
      final layout = funi.InputDecoratorLayout.of(
        decoration,
        inputHeight: 24,
        labelFontSize: 16,
        labelHeight: 16,
      );
      final box = tester.getRect(find.byType(m.InputDecorator));
      final input = tester.getRect(find.byType(m.EditableText));
      expect(box.height, layout.containerHeight, reason: 'height');
      expect(input.top, layout.inputTop, reason: 'input top');
      expect(input.left, layout.inputStart, reason: 'input start');
      expect(300 - input.right, layout.inputEnd, reason: 'input end');
      if (decoration.labelText == null) {
        return;
      }
      // At rest: vertically centered.
      final rest = tester.getRect(find.text(label));
      expect(rest.left, layout.labelStart, reason: 'label start');
      expect(rest.top, (layout.containerHeight - 16) / 2, reason: 'label top');
      // Floating, over a text.
      controller.text = 'Text';
      await tester.pumpAndSettle();
      final floating = tester.getRect(find.text(label));
      expect(floating.left, layout.floatingLabelStart, reason: 'float start');
      expect(floating.top, layout.floatingLabelTop, reason: 'float top');
      expect(floating.height, 12, reason: 'float scale');
    });
  }

  testWidgets('text field: each line in whole pixels, as a text', (
    tester,
  ) async {
    // 14 at 1.43 is 20.02: Flutter lays each line out 20 high.
    const decoration = funi.InputDecoration(
      labelText: label,
      border: funi.OutlineInputBorder(),
    );
    for (final lines in [1, 3]) {
      await tester.pumpWidget(
        funiUiFlutter.widget(
          funi.MaterialApp(
            home: funi.Material(
              child: funi.Align(
                alignment: funi.Alignment.topLeft,
                child: funi.SizedBox(
                  width: 300,
                  child: funi.TextField(
                    style: const funi.TextStyle(fontSize: 14, height: 1.43),
                    decoration: decoration,
                    minLines: lines,
                    maxLines: lines,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final layout = funi.InputDecoratorLayout.of(
        decoration,
        inputHeight: 20.0 * lines,
        labelFontSize: 16,
        labelHeight: 16,
      );
      final input = tester.getRect(find.byType(m.EditableText));
      final box = tester.getRect(find.byType(m.InputDecorator));
      expect(input.height, 20.0 * lines, reason: '$lines lines');
      expect(box.height, layout.containerHeight, reason: '$lines lines');
      expect(input.top, layout.inputTop, reason: '$lines lines');
    }
  });

  testWidgets('text field: the helper line under the field', (tester) async {
    for (final decoration in [
      const funi.InputDecoration(labelText: label, helperText: 'Helper'),
      const funi.InputDecoration(
        labelText: label,
        helperText: 'Helper',
        border: funi.OutlineInputBorder(),
      ),
    ]) {
      await _pumpField(tester, decoration);
      final layout = funi.InputDecoratorLayout.of(
        decoration,
        inputHeight: 24,
        labelFontSize: 16,
        labelHeight: 16,
      );
      final helper = tester.getRect(find.text('Helper'));
      expect(
        helper.top,
        layout.containerHeight + funi.InputDecoratorLayout.supportingTop,
      );
      expect(helper.left, layout.supportingStart);
    }
  });

  final festenaoLike = funi.ThemeData(
    inputDecorationTheme: const funi.InputDecorationTheme(
      filled: true,
      fillColor: funi.Color(0xFFFAFAFA),
      contentPadding: funi.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: funi.OutlineInputBorder(),
      focusedBorder: funi.OutlineInputBorder(
        borderSide: funi.BorderSide(color: funi.Color(0xFF0000AA), width: 2),
      ),
      labelStyle: funi.TextStyle(fontSize: 14, color: funi.Color(0xFF555555)),
      floatingLabelStyle: funi.TextStyle(
        color: funi.Color(0xFF0000AA),
        fontWeight: funi.FontWeight.w600,
      ),
      hintStyle: funi.TextStyle(color: funi.Color(0xFF999999)),
    ),
  );

  for (final (name, theme) in [
    ('Material 3', funi.ThemeData()),
    ('dark', funi.ThemeData(brightness: funi.Brightness.dark)),
    ('a theme', festenaoLike),
  ]) {
    testWidgets('text field styles, $name: funi\'s are Flutter\'s', (
      tester,
    ) async {
      Future<void> check(
        funi.InputDecoration decoration,
        Set<funi.WidgetState> states, {
        String? text,
      }) async {
        final controller = funi.TextEditingController(text: text);
        await _pumpField(
          tester,
          decoration,
          theme: theme,
          controller: controller,
          enabled: !states.contains(funi.WidgetState.disabled),
        );
        if (states.contains(funi.WidgetState.focused)) {
          await tester.tap(find.byType(m.TextField));
        }
        await tester.pumpAndSettle();
        final resolved = funi.ResolvedInputDecoration.resolve(
          theme,
          decoration.applyDefaults(theme.inputDecorationTheme),
          states,
        );
        final floating =
            text != null || states.contains(funi.WidgetState.focused);
        final labelStyle = floating
            ? resolved.floatingLabelStyle
            : resolved.labelStyle;
        final painted = _paintedStyle(tester, label);
        final reason = '$states ${floating ? 'floating' : 'rest'}';
        expect(_color(painted), labelStyle.color, reason: 'label $reason');
        expect(painted.fontSize, labelStyle.fontSize, reason: reason);
        expect(
          painted.fontWeight?.value,
          labelStyle.fontWeight?.value,
          reason: reason,
        );
        final error = decoration.errorText;
        if (error != null) {
          final errorStyle = _paintedStyle(tester, error);
          expect(_color(errorStyle), resolved.errorStyle.color);
          expect(errorStyle.fontSize, resolved.errorStyle.fontSize);
        } else if (decoration.helperText != null) {
          final helper = _paintedStyle(tester, decoration.helperText!);
          expect(_color(helper), resolved.helperStyle.color, reason: reason);
        }
        if (text != null) {
          final input = tester
              .widget<m.EditableText>(find.byType(m.EditableText))
              .style;
          expect(_color(input), resolved.inputStyle.color, reason: reason);
          expect(input.fontSize, resolved.inputStyle.fontSize);
        } else if (floating && decoration.hintText != null) {
          final hint = _paintedStyle(tester, decoration.hintText!);
          expect(_color(hint), resolved.hintStyle.color, reason: reason);
        }
      }

      const plain = funi.InputDecoration(
        labelText: label,
        hintText: 'Hint',
        helperText: 'Helper',
      );
      const error = funi.InputDecoration(labelText: label, errorText: 'Error');
      await check(plain, {});
      await check(plain, {}, text: 'Text');
      await check(plain, {funi.WidgetState.focused});
      await check(plain, {funi.WidgetState.disabled}, text: 'Text');
      await check(error, {funi.WidgetState.error});
      await check(error, {
        funi.WidgetState.error,
        funi.WidgetState.focused,
      }, text: 'Text');
    });
  }

  testWidgets('text field: the controller and the native field in step', (
    tester,
  ) async {
    final changes = <String>[];
    final submitted = <String>[];
    final controller = funi.TextEditingController(text: 'one');
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Material(
            child: funi.TextField(
              controller: controller,
              onChanged: changes.add,
              onSubmitted: submitted.add,
            ),
          ),
        ),
      ),
    );
    final native = tester.widget<m.TextField>(find.byType(m.TextField));
    expect(native.controller!.text, 'one');
    await tester.enterText(find.byType(m.TextField), 'two');
    expect(controller.text, 'two');
    expect(changes, ['two']);
    controller.text = 'three';
    await tester.pump();
    expect(native.controller!.text, 'three');
    // Code changes are not user changes.
    expect(changes, ['two']);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, ['three']);
  });

  testWidgets('Form: validate, save and reset through a GlobalKey', (
    tester,
  ) async {
    final formKey = funi.GlobalKey<funi.FormState>();
    final saved = <String?>[];
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Material(
            child: funi.Form(
              key: formKey,
              child: funi.Column(
                children: [
                  funi.TextFormField(
                    initialValue: 'a',
                    decoration: const funi.InputDecoration(labelText: 'Name'),
                    validator: (value) =>
                        (value ?? '').length < 3 ? 'Too short' : null,
                    onSaved: saved.add,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(formKey.currentState, isA<funi.FormState>());
    expect(find.text('Too short'), findsNothing);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Too short'), findsOneWidget);

    await tester.enterText(find.byType(m.TextField), 'abcd');
    expect(formKey.currentState!.validate(), isTrue);
    await tester.pump();
    expect(find.text('Too short'), findsNothing);
    formKey.currentState!.save();
    expect(saved, ['abcd']);

    formKey.currentState!.reset();
    await tester.pump();
    expect(
      tester.widget<m.TextField>(find.byType(m.TextField)).controller!.text,
      'a',
    );
  });

  testWidgets('Checkbox and Switch: native, their theme converted', (
    tester,
  ) async {
    final values = <Object?>[];
    final theme = funi.ThemeData(
      checkboxTheme: funi.CheckboxThemeData(
        fillColor: funi.WidgetStateProperty.resolveWith(
          (states) => states.contains(funi.WidgetState.selected)
              ? const funi.Color(0xFF112233)
              : null,
        ),
      ),
      switchTheme: const funi.SwitchThemeData(
        trackColor: funi.WidgetStatePropertyAll(funi.Color(0xFF445566)),
      ),
    );
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          theme: theme,
          home: funi.Material(
            child: funi.Column(
              crossAxisAlignment: funi.CrossAxisAlignment.start,
              children: [
                funi.Checkbox(
                  value: false,
                  onChanged: values.add,
                  semanticLabel: 'Eggs',
                ),
                funi.Switch(value: true, onChanged: values.add),
                const funi.Checkbox(value: true, onChanged: null),
              ],
            ),
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(m.Checkbox).first);
    final flutterTheme = m.Theme.of(context);
    expect(
      flutterTheme.checkboxTheme.fillColor!.resolve({m.WidgetState.selected}),
      const m.Color(0xFF112233),
    );
    expect(
      flutterTheme.switchTheme.trackColor!.resolve({}),
      const m.Color(0xFF445566),
    );
    // The semantic label passed on.
    expect(
      tester.widget<m.Checkbox>(find.byType(m.Checkbox).first).semanticLabel,
      'Eggs',
    );
    // The padded tap targets.
    expect(tester.getSize(find.byType(m.Checkbox).first), const m.Size(48, 48));
    expect(tester.getSize(find.byType(m.Switch)), const m.Size(60, 48));
    await tester.tap(find.byType(m.Checkbox).first);
    await tester.tap(find.byType(m.Switch));
    await tester.tap(find.byType(m.Checkbox).last);
    expect(values, [true, false]);
  });

  test('checkbox and switch colors: the Material 3 defaults', () {
    final theme = funi.ThemeData();
    final colors = theme.colorScheme;
    final checkbox = funi.Checkbox(value: true, onChanged: (_) {});
    final checked = funi.resolveCheckboxColors(checkbox, theme, {
      funi.WidgetState.selected,
    });
    expect(checked.fill, colors.primary);
    expect(checked.check, colors.onPrimary);
    final unchecked = funi.resolveCheckboxColors(checkbox, theme, {});
    expect(
      unchecked.side,
      funi.BorderSide(width: 2, color: colors.onSurfaceVariant),
    );
    final on = funi.resolveSwitchColors(
      funi.Switch(value: true, onChanged: (_) {}),
      theme,
      {funi.WidgetState.selected},
    );
    expect(on.track, colors.primary);
    expect(on.thumb, colors.onPrimary);
  });
}
