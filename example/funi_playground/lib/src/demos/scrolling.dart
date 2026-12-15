import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// The number of parts of the ensureVisible demo.
const playgroundScrollParts = 8;

/// A box whose content scrolls: SingleChildScrollView, vertical and
/// horizontal; Scrollable.ensureVisible.
class ScrollDemo extends StatefulWidget {
  /// Creates the demo.
  const ScrollDemo({super.key});

  @override
  State<ScrollDemo> createState() => _ScrollDemoState();
}

class _ScrollDemoState extends State<ScrollDemo> {
  // A GlobalKey gives the context of a stateful widget only.
  final _parts = [
    for (var index = 0; index < playgroundScrollParts; index++)
      GlobalKey<_ScrollPartState>(),
  ];

  void _show(int index) {
    final context = _parts[index].currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = [
      scheme.primaryContainer,
      scheme.secondaryContainer,
      scheme.tertiaryContainer,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'SingleChildScrollView',
          padding: EdgeInsets.zero,
          note: 'SizedBox(height: 160, child: SingleChildScrollView(...))',
          child: SizedBox(
            height: 160,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.scrollText, style: theme.textTheme.bodyLarge),
            ),
          ),
        ),
        DemoSection(
          'scrollDirection: Axis.horizontal',
          padding: EdgeInsets.zero,
          note: l10n.scrollHorizontalNote,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                for (var index = 0; index < 12; index++) ...[
                  if (index > 0) const SizedBox(width: 8),
                  DemoBox(
                    colors[index % colors.length],
                    width: 96,
                    height: 56,
                    label: '${index + 1}',
                  ),
                ],
              ],
            ),
          ),
        ),
        DemoSection(
          'Scrollable.ensureVisible',
          note: l10n.ensureVisibleNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (var index = 0; index < playgroundScrollParts; index++)
                    TextButton(
                      onPressed: () => _show(index),
                      child: Text(l10n.scrollPart(index + 1)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (
                        var index = 0;
                        index < playgroundScrollParts;
                        index++
                      )
                        _ScrollPart(
                          key: _parts[index],
                          title: l10n.scrollPart(index + 1),
                          color: colors[index % colors.length],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A part of the ensureVisible demo: stateful, for its GlobalKey.
class _ScrollPart extends StatefulWidget {
  const _ScrollPart({super.key, required this.title, required this.color});

  final String title;
  final Color color;

  @override
  State<_ScrollPart> createState() => _ScrollPartState();
}

class _ScrollPartState extends State<_ScrollPart> {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Container(
      height: 72,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          widget.title,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    ),
  );
}

/// The number of items of the lazy list.
const playgroundListCount = 1000;

/// ListView.builder (1,000 items built on demand) and a ListView of
/// children.
class ListDemo extends StatelessWidget {
  /// Creates the demo.
  const ListDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget number(int value) => Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Center(
        child: Text(
          '$value',
          style: theme.textTheme.labelMedium.copyWith(
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.listLazy,
          padding: EdgeInsets.zero,
          note: l10n.listBuilderText(playgroundListCount),
          child: SizedBox(
            height: 320,
            child: ListView.builder(
              itemCount: playgroundListCount,
              itemBuilder: (context, index) => ListTile(
                leading: number(index + 1),
                title: Text(l10n.listItem(index + 1)),
              ),
            ),
          ),
        ),
        DemoSection(
          l10n.listFixed,
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 200,
            child: ListView(
              children: [
                for (var index = 1; index <= 6; index++)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.chevron_right),
                    title: Text(l10n.listItem(index)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
