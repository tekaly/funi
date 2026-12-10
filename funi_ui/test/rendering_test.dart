import 'package:funi_ui/funi_ui.dart';
import 'package:test/test.dart';

class _NoContext implements BuildContext {
  @override
  Widget get widget => const SizedBox();

  @override
  bool get mounted => true;

  @override
  T? dependOnInheritedWidgetOfExactType<T extends InheritedWidget>() => null;
}

void main() {
  test('without a renderer: no box, no frame', () async {
    expect(_NoContext().findRenderObject(), isNull);
    var calls = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => calls++);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 0);
  });
}
