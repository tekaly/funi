// CallbackShortcuts with Flutter (its own `CallbackShortcuts`): what
// funi_ui_jaspr's shortcuts_browser_test.dart expects of a keydown
// listener, the same scenarios.
import 'package:flutter/services.dart' as sv;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/services.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

/// What the keys and the buttons did, in order.
final _log = <String>[];

funi.Widget _button(String name) => funi.TextButton(
  key: funi.ValueKey(name),
  onPressed: () => _log.add('press $name'),
  child: funi.Text(name),
);

/// Two buttons in a box of shortcuts, a third one out of it.
funi.Widget _app({bool repeats = true}) => funi.MaterialApp(
  home: funi.Column(
    children: [
      funi.CallbackShortcuts(
        bindings: {
          const funi.SingleActivator(funi.LogicalKeyboardKey.arrowLeft): () =>
              _log.add('left'),
          funi.SingleActivator(
            funi.LogicalKeyboardKey.arrowRight,
            includeRepeats: repeats,
          ): () =>
              _log.add('right'),
          const funi.SingleActivator(funi.LogicalKeyboardKey.space): () =>
              _log.add('space'),
          const funi.SingleActivator(
            funi.LogicalKeyboardKey.keyS,
            control: true,
          ): () =>
              _log.add('save'),
        },
        child: funi.Row(children: [_button('one'), _button('two')]),
      ),
      _button('out'),
    ],
  ),
);

/// A box of shortcuts in another one, a button in each.
funi.Widget _nested() => funi.MaterialApp(
  home: funi.CallbackShortcuts(
    bindings: {
      const funi.SingleActivator(funi.LogicalKeyboardKey.arrowRight): () =>
          _log.add('outer right'),
      const funi.SingleActivator(funi.LogicalKeyboardKey.arrowLeft): () =>
          _log.add('outer left'),
    },
    child: funi.Row(
      children: [
        _button('one'),
        funi.CallbackShortcuts(
          bindings: {
            const funi.SingleActivator(
              funi.LogicalKeyboardKey.arrowRight,
            ): () =>
                _log.add('inner right'),
          },
          child: _button('two'),
        ),
      ],
    ),
  ),
);

/// A count the up arrow adds to: each key rebuilds the box.
class _Counter extends funi.StatefulWidget {
  const _Counter();

  @override
  funi.State<_Counter> createState() => _CounterState();
}

class _CounterState extends funi.State<_Counter> {
  var _count = 0;

  @override
  funi.Widget build(funi.BuildContext context) => funi.CallbackShortcuts(
    bindings: {
      const funi.SingleActivator(funi.LogicalKeyboardKey.arrowUp): () =>
          setState(() => _count++),
    },
    child: funi.Row(children: [_button('one'), funi.Text('count $_count')]),
  );
}

/// Gives the focus to the button [name], as a Tab reaching it does.
Future<void> _focus(WidgetTester tester, String name) async {
  m.Focus.of(tester.element(find.text(name))).requestFocus();
  await tester.pump();
}

/// A key with a modifier held.
Future<void> _with(
  WidgetTester tester,
  List<sv.LogicalKeyboardKey> modifiers,
  sv.LogicalKeyboardKey key,
) async {
  for (final modifier in modifiers) {
    await tester.sendKeyDownEvent(modifier);
  }
  await tester.sendKeyEvent(key);
  for (final modifier in modifiers.reversed) {
    await tester.sendKeyUpEvent(modifier);
  }
}

void main() {
  setUp(_log.clear);

  testWidgets('the focus out of the box: its keys do nothing', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowRight);
    expect(_log, isEmpty);
    await _focus(tester, 'out');
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowLeft);
    expect(_log, isEmpty);
  });

  testWidgets('the focus in the box: the key of a binding calls it', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    await _focus(tester, 'one');
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowRight);
    expect(_log, ['right']);
    await _focus(tester, 'two');
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowRight);
    expect(_log, ['right', 'left', 'right']);
    // A key without a binding: nothing.
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowUp);
    expect(_log, ['right', 'left', 'right']);
  });

  testWidgets('a binding takes its key from the button; the others reach it', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    await _focus(tester, 'one');
    // The space bar presses a focused button: not one bound above it.
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(_log, ['space']);
    // Enter is not bound: the button is pressed.
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_log, ['space', 'press one']);
    // Out of the box the space bar presses.
    await _focus(tester, 'out');
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(_log, ['space', 'press one', 'press out']);
  });

  testWidgets('the modifiers held are exactly those asked', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    await _focus(tester, 'one');
    await _with(tester, [
      sv.LogicalKeyboardKey.shiftLeft,
    ], sv.LogicalKeyboardKey.arrowRight);
    await _with(tester, [
      sv.LogicalKeyboardKey.controlLeft,
    ], sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.keyS);
    expect(_log, isEmpty);
    await _with(tester, [
      sv.LogicalKeyboardKey.controlLeft,
    ], sv.LogicalKeyboardKey.keyS);
    expect(_log, ['save']);
    await _with(tester, [
      sv.LogicalKeyboardKey.controlLeft,
      sv.LogicalKeyboardKey.shiftLeft,
    ], sv.LogicalKeyboardKey.keyS);
    await _with(tester, [
      sv.LogicalKeyboardKey.controlLeft,
      sv.LogicalKeyboardKey.altLeft,
    ], sv.LogicalKeyboardKey.keyS);
    expect(_log, ['save']);
  });

  testWidgets('a key held down repeats, unless its binding leaves them out', (
    tester,
  ) async {
    await tester.pumpWidget(funiUiFlutter.widget(_app()));
    await _focus(tester, 'one');
    await tester.sendKeyDownEvent(sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyRepeatEvent(sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyRepeatEvent(sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(sv.LogicalKeyboardKey.arrowRight);
    expect(_log, ['right', 'right', 'right']);
    _log.clear();
    await tester.pumpWidget(funiUiFlutter.widget(_app(repeats: false)));
    await _focus(tester, 'one');
    await tester.sendKeyDownEvent(sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyRepeatEvent(sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyRepeatEvent(sv.LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(sv.LogicalKeyboardKey.arrowRight);
    expect(_log, ['right']);
  });

  testWidgets('a box in a box: the nearest binding of the key', (tester) async {
    await tester.pumpWidget(funiUiFlutter.widget(_nested()));
    await _focus(tester, 'two');
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowRight);
    expect(_log, ['inner right']);
    // The inner box does not bind the left arrow: the outer one has it.
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowLeft);
    expect(_log, ['inner right', 'outer left']);
    await _focus(tester, 'one');
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowRight);
    expect(_log, ['inner right', 'outer left', 'outer right']);
  });

  testWidgets('a callback that rebuilds: the focus stays, the next key too', (
    tester,
  ) async {
    await tester.pumpWidget(
      funiUiFlutter.widget(const funi.MaterialApp(home: _Counter())),
    );
    await _focus(tester, 'one');
    final focused = m.FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(find.text('count 1'), findsOneWidget);
    expect(m.FocusManager.instance.primaryFocus, focused);
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(sv.LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(find.text('count 3'), findsOneWidget);
  });

  test('the keys funi knows are keys of Flutter, of the same name', () {
    final known = funi.LogicalKeyboardKey.knownLogicalKeys.toList();
    expect(known, hasLength(50));
    for (final key in known) {
      final flutter = sv.LogicalKeyboardKey.findKeyByKeyId(key.keyId);
      expect(flutter, isNotNull, reason: '$key');
      // `LogicalKeyboardKey.arrowLeft` and Flutter's `Arrow Left`.
      expect(
        flutter!.debugName!.replaceAll(' ', '').toLowerCase(),
        '$key'.split('.').last.toLowerCase(),
        reason: '$key',
      );
    }
  });
}
