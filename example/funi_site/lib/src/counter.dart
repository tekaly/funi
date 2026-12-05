import 'package:funi_ui/funi_ui_material.dart';

import 'site_scope.dart';
import 'site_style.dart';

// The page shows the source of Counter and _CounterState
// ([counterSource], wrapped to fit a phone): a test checks that it is this
// code.

/// The counter of the page: the code it shows, running.
class Counter extends StatefulWidget {
  /// Creates the counter.
  const Counter({super.key});

  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  var _count = 0;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => setState(() => _count++),
    child: CounterFace(_count),
  );
}

/// The code of [Counter], as the page shows it.
const counterSource = r'''
class Counter extends StatefulWidget {
  const Counter({super.key});

  @override
  State<Counter> createState() =>
      _CounterState();
}

class _CounterState
    extends State<Counter> {
  var _count = 0;

  @override
  Widget build(BuildContext context) =>
      InkWell(
        onTap: () =>
            setState(() => _count++),
        child: CounterFace(_count),
      );
}''';

/// What the counter looks like: a pill of the accent, its count.
class CounterFace extends StatelessWidget {
  /// Creates the face of [count].
  const CounterFace(this.count, {super.key});

  /// The taps so far.
  final int count;

  @override
  Widget build(BuildContext context) {
    final style = SiteStyle.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: style.flutterBlue,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, size: 20, color: style.onFlutterBlue),
          const SizedBox(width: 8),
          Text(
            SiteScope.of(context).copy.tapped(count),
            style: style.label.copyWith(color: style.onFlutterBlue),
          ),
        ],
      ),
    );
  }
}
