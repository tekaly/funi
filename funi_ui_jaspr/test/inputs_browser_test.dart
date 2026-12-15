// The text field, the checkbox and the switch in a real page (`dart test -p
// chrome`): the geometry funi_ui_flutter's inputs_test checks against
// Flutter's own TextField (InputDecoratorLayout), the controller in step,
// the toggles.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

funi.Widget _app(funi.Widget child, {funi.ThemeData? theme}) =>
    funi.MaterialApp(
      theme: theme,
      home: funi.Column(
        crossAxisAlignment: funi.CrossAxisAlignment.start,
        children: [funi.SizedBox(width: 300, child: child)],
      ),
    );

web.DOMRect _rect(String selector) =>
    web.document.querySelector(selector)!.getBoundingClientRect();

double _round(num value) => (value * 10).round() / 10;

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 400));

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
    testClient('text field layout, $name: Flutter\'s', (tester) async {
      final controller = funi.TextEditingController();
      tester.pumpComponent(
        funiUiJaspr.component(
          _app(funi.TextField(controller: controller, decoration: decoration)),
        ),
      );
      await _settle();
      final layout = InputDecoratorLayout.of(
        decoration,
        inputHeight: 24,
        labelFontSize: 16,
        labelHeight: 16,
      );
      final box = _rect('.funi-field-box');
      final input = _rect('.funi-field-input');
      expect(_round(box.width), 300);
      expect(_round(box.height), layout.containerHeight, reason: 'height');
      expect(_round(input.top - box.top), layout.inputTop, reason: 'top');
      expect(_round(input.left - box.left), layout.inputStart);
      expect(_round(box.right - input.right), layout.inputEnd);
      expect(_round(input.height), 24);
      if (decoration.labelText == null) {
        return;
      }
      final rest = _rect('.funi-field-label');
      expect(_round(rest.left - box.left), layout.labelStart);
      expect(_round(rest.height), 16);
      expect(_round(rest.top - box.top), (layout.containerHeight - 16) / 2);
      controller.text = 'Text';
      await _settle();
      final floating = _rect('.funi-field-label');
      expect(_round(floating.left - box.left), layout.floatingLabelStart);
      expect(_round(floating.top - box.top), layout.floatingLabelTop);
      expect(_round(floating.height), 12);
      expect(
        (web.document.querySelector('.funi-field-input')!
                as web.HTMLInputElement)
            .value,
        'Text',
      );
    });
  }

  // funi_ui_flutter's inputs_test measures the same field in Flutter.
  for (final lines in [1, 3]) {
    testClient('text field: each line in whole pixels, $lines lines', (
      tester,
    ) async {
      // 14 at 1.43 is 20.02: Flutter lays each line out 20 high.
      const decoration = funi.InputDecoration(
        labelText: label,
        border: funi.OutlineInputBorder(),
      );
      tester.pumpComponent(
        funiUiJaspr.component(
          _app(
            funi.TextField(
              style: const funi.TextStyle(fontSize: 14, height: 1.43),
              decoration: decoration,
              minLines: lines,
              maxLines: lines,
            ),
          ),
        ),
      );
      await _settle();
      final layout = InputDecoratorLayout.of(
        decoration,
        inputHeight: 20.0 * lines,
        labelFontSize: 16,
        labelHeight: 16,
      );
      final box = _rect('.funi-field-box');
      final input = _rect('.funi-field-input');
      // Exact: the browser keeps 1/64 px, 20.02 would be 20.015625.
      expect(input.height, 20 * lines);
      expect(box.height, layout.containerHeight);
      expect(input.top - box.top, layout.inputTop);
    });
  }

  testClient('text field: the helper line, the counter', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          const funi.TextField(
            maxLength: 20,
            decoration: funi.InputDecoration(
              labelText: label,
              helperText: 'Helper',
              border: funi.OutlineInputBorder(),
            ),
          ),
        ),
      ),
    );
    await _settle();
    final layout = InputDecoratorLayout.of(
      const funi.InputDecoration(
        labelText: label,
        border: funi.OutlineInputBorder(),
      ),
      inputHeight: 24,
      labelFontSize: 16,
      labelHeight: 16,
    );
    final box = _rect('.funi-field-box');
    final helper = _rect('.funi-field-helper');
    expect(
      _round(helper.top - box.top),
      layout.containerHeight + InputDecoratorLayout.supportingTop,
    );
    expect(_round(helper.left - box.left), layout.supportingStart);
    expect(
      web.document.querySelector('.funi-field-counter')!.textContent,
      '0/20',
    );
  });

  testClient('text field: the controller and the input in step', (
    tester,
  ) async {
    final changes = <String>[];
    final submitted = <String>[];
    final controller = funi.TextEditingController(text: 'one');
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.TextField(
            controller: controller,
            onChanged: changes.add,
            onSubmitted: submitted.add,
          ),
        ),
      ),
    );
    await _settle();
    final input =
        web.document.querySelector('.funi-field-input')!
            as web.HTMLInputElement;
    expect(input.value, 'one');
    input.value = 'two';
    input.dispatchEvent(web.Event('input', web.EventInit(bubbles: true)));
    expect(controller.text, 'two');
    expect(changes, ['two']);
    controller.text = 'three';
    await _settle();
    expect(input.value, 'three');
    expect(changes, ['two']);
    input.dispatchEvent(
      web.KeyboardEvent(
        'keydown',
        web.KeyboardEventInit(key: 'Enter', bubbles: true),
      ),
    );
    expect(submitted, ['three']);
  });

  testClient('text field: a press on its suffix button keeps the focus', (
    tester,
  ) async {
    var taps = 0;
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.TextField(
            decoration: funi.InputDecoration(
              labelText: label,
              suffixIcon: funi.IconButton(onPressed: () => taps++, icon: icon),
            ),
          ),
        ),
      ),
    );
    await _settle();
    final button = web.document.querySelector('.funi-field button')!;
    final box = web.document.querySelector('.funi-field-box')!;
    // As Flutter's field: the icons are in its tap region, a press on
    // them does not move the focus (no default action), a press elsewhere
    // in the box focuses the input.
    bool mouseDown(web.Element target) => target.dispatchEvent(
      web.MouseEvent(
        'mousedown',
        web.MouseEventInit(bubbles: true, cancelable: true),
      ),
    );
    expect(mouseDown(button), isFalse);
    expect(mouseDown(box), isFalse);
    expect(
      web.document.activeElement,
      web.document.querySelector('.funi-field-input'),
    );
    (button as web.HTMLElement).click();
    expect(taps, 1);
  });

  testClient('Form: validate through a GlobalKey, the error shown', (
    tester,
  ) async {
    final formKey = funi.GlobalKey<funi.FormState>();
    tester.pumpComponent(
      funiUiJaspr.component(
        _app(
          funi.Form(
            key: formKey,
            child: funi.TextFormField(
              decoration: const funi.InputDecoration(labelText: 'Name'),
              validator: (value) => (value ?? '').isEmpty ? 'Required' : null,
            ),
          ),
        ),
      ),
    );
    await _settle();
    expect(formKey.currentState!.validate(), isFalse);
    await _settle();
    expect(
      web.document.querySelector('.funi-field-helper')!.textContent,
      'Required',
    );
    expect(web.document.querySelector('.funi-field-error'), isNotNull);
  });

  testClient('Checkbox and Switch: sizes, taps, aria', (tester) async {
    final values = <Object?>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.Checkbox(value: false, onChanged: values.add),
              funi.Switch(value: true, onChanged: values.add),
            ],
          ),
        ),
      ),
    );
    await _settle();
    final checkbox = web.document.querySelector('[role=checkbox]')!;
    final toggle = web.document.querySelector('[role=switch]')!;
    expect(checkbox.getAttribute('aria-checked'), 'false');
    expect(toggle.getAttribute('aria-checked'), 'true');
    final box = checkbox.getBoundingClientRect();
    expect([box.width, box.height], [48, 48]);
    final track = toggle.getBoundingClientRect();
    expect([track.width, track.height], [60, 48]);
    final thumb = _rect('.funi-switch-thumb');
    // On: a 24 thumb centered 40 from the left, 24 from the top.
    expect(_round(thumb.width), 24);
    expect(_round(thumb.left - track.left + thumb.width / 2), 40);
    (checkbox as web.HTMLElement).click();
    (toggle as web.HTMLElement).click();
    expect(values, [true, false]);
  });

  testClient('a button side: over the edge, no room taken (Flutter)', (
    tester,
  ) async {
    const label = funi.Text('A longer label');
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Column(
            crossAxisAlignment: funi.CrossAxisAlignment.start,
            children: [
              funi.IconButton(onPressed: () {}, icon: icon),
              funi.IconButton.outlined(onPressed: () {}, icon: icon),
              funi.TextButton(onPressed: () {}, child: label),
              funi.OutlinedButton(onPressed: () {}, child: label),
            ],
          ),
        ),
      ),
    );
    await _settle();
    final buttons = web.document.querySelectorAll('.funi-button');
    final [plain, outlined, text, outlinedText] = [
      for (var index = 0; index < buttons.length; index++)
        (buttons.item(index)! as web.Element).getBoundingClientRect(),
    ];
    // Flutter's: 40 x 40, a side or not (8 of padding around 24).
    expect([plain.width, plain.height], [40, 40]);
    expect([outlined.width, outlined.height], [40, 40]);
    // 12 of padding each side for a text button, 24 for an outlined one:
    // 24 more, its side inside.
    expect(_round(outlinedText.width - text.width), 24);
    expect([text.height, outlinedText.height], [40, 40]);
  });
}
