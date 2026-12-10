// CallbackShortcuts in a real page (`dart test -p chrome`), a keydown
// listener on a box: what funi_ui_flutter's shortcuts_test.dart expects of
// Flutter's `CallbackShortcuts`, the same scenarios. Then ExcludeFocus,
// the `inert` attribute.
//
// A key made by a script does not press a button (the browser does not
// trust it): whether the page took a key is read on the event (its default
// prevented), which is what keeps a real space bar from pressing.
@TestOn('browser')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/services.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// What the keys and the buttons did, in order.
final _log = <String>[];

funi.Widget _button(String name) => funi.TextButton(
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

/// A button, two more in an [funi.ExcludeFocus], and a last one that
/// turns it off and on.
class _Excluder extends funi.StatefulWidget {
  const _Excluder({this.excluding = true});

  /// Whether it excludes at first.
  final bool excluding;

  @override
  funi.State<_Excluder> createState() => _ExcluderState();
}

class _ExcluderState extends funi.State<_Excluder> {
  late var _excluding = widget.excluding;

  @override
  funi.Widget build(funi.BuildContext context) => funi.Column(
    children: [
      _button('one'),
      funi.ExcludeFocus(
        excluding: _excluding,
        child: funi.Row(children: [_button('two'), _button('three')]),
      ),
      funi.TextButton(
        onPressed: () => setState(() => _excluding = !_excluding),
        child: const funi.Text('toggle'),
      ),
    ],
  );
}

/// The element at the middle of the button [name], for a pointer.
web.Element? _under(String name) {
  final rect = _buttonOf(name).getBoundingClientRect();
  return web.document.elementFromPoint(
    rect.left + rect.width / 2,
    rect.top + rect.height / 2,
  );
}

/// The button [name] of the page.
web.HTMLElement _buttonOf(String name) {
  final buttons = web.document.querySelectorAll('button');
  for (var index = 0; index < buttons.length; index++) {
    final button = buttons.item(index)! as web.HTMLElement;
    if (button.textContent?.trim() == name) {
      return button;
    }
  }
  throw StateError('no button $name');
}

/// Gives the focus to the button [name], as a Tab reaching it does.
void _focus(String name) {
  final button = _buttonOf(name)..focus();
  expect(web.document.activeElement, button);
}

/// Sends [key] (the `key` of a web keyboard event) to what has the focus,
/// the body without one; whether the page took it: its default, a press
/// for a space bar on a button, is prevented.
bool _key(
  String key, {
  String type = 'keydown',
  bool shift = false,
  bool control = false,
  bool alt = false,
  bool meta = false,
  bool repeat = false,
  bool composing = false,
}) {
  final event = web.KeyboardEvent(
    type,
    web.KeyboardEventInit(
      key: key,
      bubbles: true,
      cancelable: true,
      shiftKey: shift,
      ctrlKey: control,
      altKey: alt,
      metaKey: meta,
      repeat: repeat,
      isComposing: composing,
    ),
  );
  (web.document.activeElement ?? web.document.body!).dispatchEvent(event);
  return event.defaultPrevented;
}

void main() {
  setUp(() {
    _log.clear();
    // Nothing keeps the focus of the test before.
    (web.document.activeElement as web.HTMLElement?)?.blur();
  });

  testClient('the focus out of the box: its keys do nothing', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    expect(_key('ArrowRight'), isFalse);
    expect(_log, isEmpty);
    _focus('out');
    expect(_key('ArrowRight'), isFalse);
    expect(_key('ArrowLeft'), isFalse);
    expect(_log, isEmpty);
  });

  testClient('the focus in the box: the key of a binding calls it', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    _focus('one');
    expect(_key('ArrowRight'), isTrue);
    expect(_log, ['right']);
    _focus('two');
    expect(_key('ArrowLeft'), isTrue);
    expect(_key('ArrowRight'), isTrue);
    expect(_log, ['right', 'left', 'right']);
    // A key without a binding: nothing, left to the browser.
    expect(_key('ArrowUp'), isFalse);
    expect(_log, ['right', 'left', 'right']);
  });

  testClient('a binding takes its key from the button; the others reach it', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    _focus('one');
    // The space bar presses a focused button: not one bound above it,
    // neither going down nor going up (a browser presses on one or the
    // other).
    expect(_key(' '), isTrue);
    expect(_key(' ', type: 'keyup'), isTrue);
    expect(_log, ['space']);
    // Enter is not bound: left to the button.
    expect(_key('Enter'), isFalse);
    expect(_key('Enter', type: 'keyup'), isFalse);
    _buttonOf('one').click();
    expect(_log, ['space', 'press one']);
    // Out of the box the space bar is left to the button.
    _focus('out');
    expect(_key(' '), isFalse);
    expect(_key(' ', type: 'keyup'), isFalse);
    expect(_log, ['space', 'press one']);
  });

  testClient('the modifiers held are exactly those asked', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    _focus('one');
    expect(_key('ArrowRight', shift: true), isFalse);
    expect(_key('ArrowRight', control: true), isFalse);
    expect(_key('s'), isFalse);
    expect(_log, isEmpty);
    expect(_key('s', control: true), isTrue);
    expect(_log, ['save']);
    expect(_key('S', control: true, shift: true), isFalse);
    expect(_key('s', control: true, alt: true), isFalse);
    expect(_key('s', control: true, meta: true), isFalse);
    expect(_log, ['save']);
    // A letter is its key, whatever Caps Lock makes of it.
    expect(_key('S', control: true), isTrue);
    expect(_log, ['save', 'save']);
  });

  testClient('a key held down repeats, unless its binding leaves them out', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    _focus('one');
    expect(_key('ArrowRight'), isTrue);
    expect(_key('ArrowRight', repeat: true), isTrue);
    expect(_key('ArrowRight', repeat: true), isTrue);
    expect(_log, ['right', 'right', 'right']);
  });

  testClient('the repeats left out', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app(repeats: false)));
    _focus('one');
    expect(_key('ArrowRight'), isTrue);
    expect(_key('ArrowRight', repeat: true), isFalse);
    expect(_key('ArrowRight', repeat: true), isFalse);
    expect(_log, ['right']);
  });

  testClient('a box in a box: the nearest binding of the key', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_nested()));
    _focus('two');
    expect(_key('ArrowRight'), isTrue);
    expect(_log, ['inner right']);
    // The inner box does not bind the left arrow: the outer one has it.
    expect(_key('ArrowLeft'), isTrue);
    expect(_log, ['inner right', 'outer left']);
    _focus('one');
    expect(_key('ArrowRight'), isTrue);
    expect(_log, ['inner right', 'outer left', 'outer right']);
  });

  testClient('a callback that rebuilds: the focus stays, the next key too', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(const funi.MaterialApp(home: _Counter())),
    );
    _focus('one');
    expect(_key('ArrowUp'), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.body!.textContent, contains('count 1'));
    expect(web.document.activeElement, _buttonOf('one'));
    expect(_key('ArrowUp'), isTrue);
    expect(_key('ArrowUp'), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(web.document.body!.textContent, contains('count 3'));
  });

  testClient('ExcludeFocus: what is in it cannot take the focus', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(const funi.MaterialApp(home: _Excluder())),
    );
    final box = _buttonOf('two').closest('[inert]')!;
    expect((box as web.HTMLElement).inert, isTrue);
    expect(box.contains(_buttonOf('three')), isTrue);
    expect(box.contains(_buttonOf('one')), isFalse);
    expect(box.contains(_buttonOf('toggle')), isFalse);
    // A script cannot press Tab: what Tab passes over is what cannot be
    // given the focus. Asked for, it stays where it is.
    _focus('one');
    _buttonOf('two').focus();
    expect(web.document.activeElement, _buttonOf('one'));
    _buttonOf('three').focus();
    expect(web.document.activeElement, _buttonOf('one'));
    _focus('toggle');
  });

  testClient('ExcludeFocus: what had the focus loses it; off, as without', (
    tester,
  ) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(home: _Excluder(excluding: false)),
      ),
    );
    expect(_buttonOf('two').closest('[inert]'), isNull);
    _focus('two');
    // Turned on with the focus in it: the focus leaves (the click of a
    // script does not move the focus).
    _buttonOf('toggle').click();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(_buttonOf('two').closest('[inert]'), isNotNull);
    expect(web.document.activeElement, isNot(_buttonOf('two')));
    _buttonOf('two').focus();
    expect(web.document.activeElement, isNot(_buttonOf('two')));
    // Off again: it can be given.
    _buttonOf('toggle').click();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(_buttonOf('two').closest('[inert]'), isNull);
    _focus('three');
    expect(_log, isEmpty);
  });

  testClient('ExcludeFocus in html: inert, the pointer goes with the focus', (
    tester,
  ) async {
    // With Flutter a tap still presses and a screen reader still reads
    // (shortcuts_test.dart): html has one tool for the three.
    tester.pumpComponent(
      funiUiJaspr.component(const funi.MaterialApp(home: _Excluder())),
    );
    final box = _buttonOf('two').closest('[inert]')!;
    // What a pointer finds at the middle of the button is not in the box.
    final under = _under('two');
    expect(under, isNotNull);
    expect(box.contains(under), isFalse);
    // Off: the button itself, or what is in it.
    _buttonOf('toggle').click();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(_buttonOf('two').contains(_under('two')), isTrue);
  });

  testClient('a text being composed keeps its keys', (tester) async {
    tester.pumpComponent(funiUiJaspr.component(_app()));
    _focus('one');
    expect(_key('ArrowRight', composing: true), isFalse);
    expect(_log, isEmpty);
  });
}
