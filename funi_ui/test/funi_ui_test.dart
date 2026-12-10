import 'package:funi_ui/funi_ui_material.dart';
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
}

/// A context for the builders that do not use it.
class _NoContext implements BuildContext {
  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
