import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui/services.dart';
import 'package:funi_ui/vector_shape.dart';
import 'package:test/test.dart';

void main() {
  test('Color', () {
    const color = Color(0xFF6750A4);
    expect(color.alpha, 0xff);
    expect(color.red, 0x67);
    expect(color.green, 0x50);
    expect(color.blue, 0xa4);
    expect(const Color.fromARGB(255, 0x67, 0x50, 0xa4), color);
    expect(color.withAlpha(0x80).toARGB32(), 0x806750A4);
  });

  test('TextStyle merge', () {
    const base = TextStyle(fontSize: 14, color: Colors.black);
    expect(
      base.merge(const TextStyle(fontSize: 28)),
      const TextStyle(fontSize: 28, color: Colors.black),
    );
    expect(base.merge(null), base);
    const link = TextStyle(
      fontStyle: FontStyle.italic,
      decoration: TextDecoration.underline,
      decorationColor: Colors.white,
      backgroundColor: Colors.black,
    );
    expect(
      base.merge(link),
      const TextStyle(
        fontSize: 14,
        color: Colors.black,
        fontStyle: FontStyle.italic,
        decoration: TextDecoration.underline,
        decorationColor: Colors.white,
        backgroundColor: Colors.black,
      ),
    );
    expect(base.merge(link).hashCode, isNot(base.hashCode));
  });

  test('TextDecoration', () {
    final both = TextDecoration.combine(const [
      TextDecoration.underline,
      TextDecoration.lineThrough,
    ]);
    expect(both.contains(TextDecoration.underline), isTrue);
    expect(both.contains(TextDecoration.overline), isFalse);
    expect(both.contains(TextDecoration.none), isTrue);
    expect(
      TextDecoration.combine(const [TextDecoration.underline]),
      TextDecoration.underline,
    );
    expect(TextDecoration.underline.toString(), 'TextDecoration.underline');
    expect(both.toString(), 'TextDecoration.combine([underline, lineThrough])');
  });

  test('TextSpan', () {
    final link = TapGestureRecognizer()..onTap = () {};
    final span = TextSpan(
      text: 'Read ',
      children: [
        const TextSpan(text: 'the'),
        TextSpan(text: ' white paper', recognizer: link),
      ],
    );
    expect(span.toPlainText(), 'Read the white paper');
    expect(const Text.rich(TextSpan(text: 'a')).data, isNull);
    expect(const Text('a').textSpan, isNull);
    link.dispose();
    expect(link.onTap, isNull);
  });

  test('ThemeData value equality', () {
    // A build creates a new theme each time: equal values, no rebuild of
    // the dependents (InheritedWidget.updateShouldNotify).
    ThemeData theme() => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    );
    expect(theme(), theme());
    expect(theme().hashCode, theme().hashCode);
    expect(
      theme(),
      isNot(
        ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
      ),
    );
    expect(ThemeData.fallback().brightness, Brightness.light);
    expect(
      ThemeData(brightness: Brightness.dark).colorScheme.brightness,
      Brightness.dark,
    );
  });

  test('Widget.canUpdate', () {
    expect(Widget.canUpdate(const Text('a'), const Text('b')), isTrue);
    expect(
      Widget.canUpdate(const Text('a', key: ValueKey(1)), const Text('a')),
      isFalse,
    );
    expect(Widget.canUpdate(const Text('a'), const Center()), isFalse);
  });

  test('BoxConstraints: bounded or not', () {
    expect(const BoxConstraints(maxWidth: 400).hasBoundedWidth, isTrue);
    expect(const BoxConstraints(maxWidth: 400).hasBoundedHeight, isFalse);
    expect(const BoxConstraints(maxHeight: 300).hasBoundedHeight, isTrue);
    expect(const BoxConstraints().hasBoundedWidth, isFalse);
  });

  test('change notifier, synchronous future', () {
    final notifier = ChangeNotifier();
    final calls = <String>[];
    void second() => calls.add('second');
    void first() {
      calls.add('first');
      // A listener removed during a notification is not called.
      notifier.removeListener(second);
    }

    notifier
      ..addListener(first)
      ..addListener(second);
    // ignore: invalid_use_of_protected_member
    notifier.notifyListeners();
    expect(calls, ['first']);
    notifier.dispose();
    // ignore: invalid_use_of_protected_member
    notifier.notifyListeners();
    expect(calls, ['first']);

    // then() runs at once.
    String? value;
    SynchronousFuture(
      RouteInformation(uri: Uri(path: '/a')).uri.path,
    ).then((path) => value = path);
    expect(value, '/a');
  });
  test('image providers, list builders', () {
    expect(
      const AssetImage('assets/a.webp', package: 'p').keyName,
      'packages/p/assets/a.webp',
    );
    expect(const AssetImage('assets/a.webp').keyName, 'assets/a.webp');
    expect(
      Image.asset('assets/a.webp', package: 'p').image,
      const AssetImage('assets/a.webp', package: 'p'),
    );
    expect(const AssetImage('a', package: 'p'), isNot(const AssetImage('a')));
    expect(
      Image.network('https://example.test/a.png').image,
      const NetworkImage('https://example.test/a.png'),
    );

    final built = <String>[];
    final list = ListView.separated(
      itemCount: 3,
      itemBuilder: (context, index) {
        built.add('item $index');
        return const SizedBox();
      },
      separatorBuilder: (context, index) {
        built.add('separator $index');
        return const SizedBox();
      },
    );
    expect(list.itemCount, 5);
    for (var index = 0; index < 5; index++) {
      list.itemBuilder!(_NoContext(), index);
    }
    expect(built, ['item 0', 'separator 0', 'item 1', 'separator 1', 'item 2']);
    expect(
      ListView.separated(
        itemCount: 0,
        itemBuilder: (context, index) => const SizedBox(),
        separatorBuilder: (context, index) => const SizedBox(),
      ).itemCount,
      0,
    );
    expect(const ListView().itemBuilder, isNull);
  });

  test('VectorShape: its box, its scale, where its space starts', () {
    const path = 'M0 0H24V12Z';
    const box = Size(24, 12);
    // Neither size: the space itself.
    const plain = VectorShape(path, viewBox: box);
    expect(plain.size, box);
    expect(plain.scale, 1);
    expect(plain.origin, Offset.zero);
    expect(plain.strokeWidth, 1);
    expect(plain.color, isNull);
    // One size: the other keeps the proportions.
    const wide = VectorShape(path, viewBox: box, width: 48);
    expect(wide.size, const Size(48, 24));
    expect(wide.scale, 2);
    const tall = VectorShape(path, viewBox: box, height: 6);
    expect(tall.size, const Size(12, 6));
    expect(tall.scale, 0.5);
    // Both: scaled to fit, centered.
    const square = VectorShape(path, viewBox: box, width: 60, height: 60);
    expect(square.size, const Size(60, 60));
    expect(square.scale, 2.5);
    expect(square.origin, const Offset(0, 15));
    const flat = VectorShape(path, viewBox: box, width: 60, height: 10);
    expect(flat.scale, closeTo(10 / 12, 1e-9));
    expect(flat.origin.dx, closeTo(20, 1e-9));
    expect(flat.origin.dy, 0);
    // An empty space draws nothing and divides nothing.
    const empty = VectorShape(path, viewBox: Size.zero, width: 10);
    expect(empty.size, const Size(10, 0));
    expect(empty.scale, 0);
  });
  test('MediaQuery: less motion asked by the system', () {
    const data = MediaQueryData();
    expect(data.disableAnimations, isFalse);
    final less = data.copyWith(disableAnimations: true);
    expect(less.disableAnimations, isTrue);
    expect(less, isNot(data));
    expect(less, const MediaQueryData(disableAnimations: true));
    expect(
      less.hashCode,
      const MediaQueryData(disableAnimations: true).hashCode,
    );
    // A copy keeps it.
    expect(less.copyWith(size: const Size(1, 2)).disableAnimations, isTrue);
    // Read through a context: false without a MediaQuery above.
    final none = _MediaContext(null);
    expect(MediaQuery.disableAnimationsOf(none), isFalse);
    expect(MediaQuery.maybeDisableAnimationsOf(none), isNull);
    final asked = _MediaContext(less);
    expect(MediaQuery.disableAnimationsOf(asked), isTrue);
    expect(MediaQuery.maybeDisableAnimationsOf(asked), isTrue);
    expect(MediaQuery.maybeDisableAnimationsOf(_MediaContext(data)), isFalse);
    // A change of it alone tells the widgets that read it.
    const child = SizedBox();
    expect(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: child,
      ).updateShouldNotify(const MediaQuery(data: data, child: child)),
      isTrue,
    );
  });

  test('Semantics: an image, a live region; ExcludeSemantics', () {
    const plain = Semantics(label: 'a');
    expect([plain.image, plain.liveRegion], [null, null]);
    expect(plain.container, isFalse);
    expect(const Semantics(container: true).container, isTrue);
    const picture = Semantics(label: 'a', image: true, liveRegion: true);
    expect([picture.image, picture.liveRegion], [true, true]);
    expect(const ExcludeSemantics().excluding, isTrue);
    expect(const ExcludeSemantics(excluding: false).excluding, isFalse);
  });

  test('FocusNode: asks what a renderer gave it', () {
    final node = FocusNode(debugLabel: 'next');
    expect(node.debugLabel, 'next');
    // No control has it: no focus, nothing to take away.
    expect([node.hasFocus, node.hasPrimaryFocus], [false, false]);
    node.unfocus();
    // Asked for before a control has it: given when one does, once.
    node.requestFocus();
    final control = _FakeFocus();
    funiAttachFocusNode(node, control);
    expect(control.requests, 1);
    expect([node.hasFocus, node.hasPrimaryFocus], [true, true]);
    final other = _FakeFocus();
    funiAttachFocusNode(node, other);
    expect(other.requests, 0);
    // Its listeners are told by the renderer.
    var changes = 0;
    node.addListener(() => changes++);
    funiFocusNodeChanged(node);
    expect(changes, 1);
    // The last control given is the one asked.
    node.requestFocus();
    expect([control.requests, other.requests], [1, 1]);
    node.unfocus();
    expect([control.focused, other.focused], [true, false]);
    funiDetachFocusNode(node, other);
    expect(node.hasFocus, isTrue);
    node.unfocus();
    expect(node.hasFocus, isFalse);
    // An unfocus forgets a focus asked for and not given yet.
    funiDetachFocusNode(node, control);
    node.requestFocus();
    node.unfocus();
    funiAttachFocusNode(node, control);
    expect(control.requests, 1);
    // Disposed: its controls are told, its listeners gone.
    node.dispose();
    expect([control.disposed, other.disposed], [true, false]);
    funiFocusNodeChanged(node);
    expect(changes, 1);
  });

  test('focusNode: on the buttons, the icon buttons, an ink well', () {
    final node = FocusNode();
    void press() {}
    const label = Text('a');
    final withNode = <Object?>[
      TextButton(focusNode: node, onPressed: press, child: label).focusNode,
      TextButton.icon(
        focusNode: node,
        onPressed: press,
        icon: label,
        label: label,
      ).focusNode,
      ElevatedButton(focusNode: node, onPressed: press, child: label).focusNode,
      FilledButton(focusNode: node, onPressed: press, child: label).focusNode,
      FilledButton.tonal(
        focusNode: node,
        onPressed: press,
        child: label,
      ).focusNode,
      OutlinedButton(focusNode: node, onPressed: press, child: label).focusNode,
      IconButton(focusNode: node, onPressed: press, icon: label).focusNode,
      IconButton.filled(
        focusNode: node,
        onPressed: press,
        icon: label,
      ).focusNode,
      InkWell(focusNode: node, onTap: press, child: label).focusNode,
    ];
    expect(withNode, everyElement(same(node)));
    expect(TextButton(onPressed: press, child: label).focusNode, isNull);
    expect(const InkWell().focusNode, isNull);
  });

  test('ExcludeFocus: excluding unless told', () {
    const child = Text('shown');
    const excluded = ExcludeFocus(child: child);
    expect(excluded.excluding, isTrue);
    expect(excluded.child, same(child));
    expect(
      const ExcludeFocus(excluding: false, child: child).excluding,
      isFalse,
    );
  });

  test('CallbackShortcuts: a key and its modifiers', () {
    const plain = SingleActivator(LogicalKeyboardKey.arrowLeft);
    expect(plain.trigger, LogicalKeyboardKey.arrowLeft);
    expect(
      [plain.control, plain.shift, plain.alt, plain.meta],
      [false, false, false, false],
    );
    expect(plain.includeRepeats, isTrue);
    expect('$plain', 'SingleActivator(LogicalKeyboardKey.arrowLeft)');
    const save = SingleActivator(
      LogicalKeyboardKey.keyS,
      control: true,
      shift: true,
      includeRepeats: false,
    );
    expect(
      '$save',
      'SingleActivator(control + shift + LogicalKeyboardKey.keyS, no repeats)',
    );
    var calls = 0;
    final shortcuts = CallbackShortcuts(
      bindings: {plain: () => calls++},
      child: const SizedBox(),
    );
    // The activator is the key of its callback as it is, not by its value.
    shortcuts.bindings[plain]!();
    expect(calls, 1);
    // One kind of activator: a renderer maps each.
    const ShortcutActivator activator = plain;
    expect(switch (activator) {
      SingleActivator() => 'single',
    }, 'single');
  });
}

/// A context below a [MediaQuery] of [data], or below none.
class _MediaContext implements BuildContext {
  _MediaContext(this.data);

  final MediaQueryData? data;

  @override
  T? dependOnInheritedWidgetOfExactType<T extends InheritedWidget>() {
    final data = this.data;
    return data == null
        ? null
        : MediaQuery(data: data, child: const SizedBox()) as T;
  }

  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// A context for the builders that do not use it.
class _NoContext implements BuildContext {
  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// What a renderer gives a focus node, for a test: the focus is given at
/// once.
class _FakeFocus implements FuniFocusAttachment {
  var requests = 0;
  var focused = false;
  var disposed = false;

  @override
  bool get hasFocus => focused;

  @override
  bool get hasPrimaryFocus => focused;

  @override
  void requestFocus() {
    requests++;
    focused = true;
  }

  @override
  void unfocus() => focused = false;

  @override
  void nodeDisposed() => disposed = true;
}
