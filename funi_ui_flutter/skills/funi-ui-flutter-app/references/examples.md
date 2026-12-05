# funi-ui-flutter-app: more examples

Examples of the [funi-ui-flutter-app](../SKILL.md) skill, each a complete file.

## A store of the shared package, implemented by the runner app

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// Declared in the shared package: where the counter is kept.
abstract interface class CounterStore {
  int get count;
  set count(int value);
}

/// In the runner app: in memory here, a preferences plugin in a real app.
class MemoryCounterStore implements CounterStore {
  @override
  int count = 0;
}

class CounterApp extends StatefulWidget {
  const CounterApp({super.key, required this.store});

  final CounterStore store;

  @override
  State<CounterApp> createState() => _CounterAppState();
}

class _CounterAppState extends State<CounterApp> {
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(child: Text('${widget.store.count}')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add',
        onPressed: () => setState(() => widget.store.count++),
        child: const Icon(Icons.add),
      ),
    ),
  );
}

void main() => funiUiFlutter.runApp(CounterApp(store: MemoryCounterStore()));
```
