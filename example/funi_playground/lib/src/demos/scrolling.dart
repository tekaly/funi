import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// A box whose content scrolls: SingleChildScrollView.
class ScrollDemo extends StatelessWidget {
  /// Creates the demo.
  const ScrollDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DemoSection(
      'SingleChildScrollView',
      padding: EdgeInsets.zero,
      note: 'SizedBox(height: 160, child: SingleChildScrollView(...))',
      child: SizedBox(
        height: 160,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(
            l10n.scrollText,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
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
