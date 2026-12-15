import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';
import '../scope.dart';
import '../themes.dart';

/// The demo whose page shows a floating button.
const scaffoldDemoId = 'scaffold';

/// Scaffold (this page), AppBar, FloatingActionButton.
class ScaffoldDemo extends StatelessWidget {
  /// Creates the demo.
  const ScaffoldDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fabTaps = PlaygroundScope.of(context).fabTaps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.scaffoldFrame,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.scaffoldText),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: fabTaps,
                builder: (context, child) => Text(
                  l10n.fabTaps(fabTaps.value),
                  style: theme.textTheme.titleMedium.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.appBars,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBar(
                title: Text(l10n.appBarTitle),
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                actions: const [
                  Icon(Icons.notifications_outlined),
                  SizedBox(width: 16),
                ],
              ),
              const SizedBox(height: 8),
              AppBar(
                title: Text(l10n.appBarCentered),
                centerTitle: true,
                toolbarHeight: 48,
              ),
              const SizedBox(height: 8),
              AppBar(
                leading: IconButton(
                  tooltip: l10n.appBarClose,
                  icon: const Icon(Icons.close),
                  onPressed: () {},
                ),
                title: Text(l10n.appBarLeading),
                centerTitle: false,
                backgroundColor: scheme.surfaceContainerHighest,
                foregroundColor: scheme.onSurface,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Material elevations, an ink well, cards.
class MaterialDemo extends StatelessWidget {
  /// Creates the demo.
  const MaterialDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = PlaygroundTokens.of(context).radius;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.materialElevation,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final elevation in [0.0, 1.0, 3.0, 6.0, 12.0])
                Material(
                  elevation: elevation,
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(radius),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Center(
                      child: Text(
                        '${elevation.round()}',
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        DemoSection(l10n.inkWell, child: const _InkSample()),
        DemoSection(
          l10n.cards,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.cardDefault),
                ),
              ),
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.cardElevated),
                ),
              ),
              Card(
                color: scheme.primaryContainer,
                shape: const RoundedRectangleBorder(),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.cardColored,
                    style: TextStyle(color: scheme.onPrimaryContainer),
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

class _InkSample extends StatefulWidget {
  const _InkSample();

  @override
  State<_InkSample> createState() => _InkSampleState();
}

class _InkSampleState extends State<_InkSample> {
  var _taps = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(PlaygroundTokens.of(context).radius);
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: radius,
      child: InkWell(
        onTap: () => setState(() => _taps++),
        borderRadius: radius,
        child: SizedBox(
          height: 72,
          child: Center(
            child: Text(
              context.l10n.inkTaps(_taps),
              style: theme.textTheme.titleMedium.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ListTile: leading, title, subtitle, trailing; dense, three lines,
/// selected, disabled.
class ListTileDemo extends StatefulWidget {
  /// Creates the demo.
  const ListTileDemo({super.key});

  @override
  State<ListTileDemo> createState() => _ListTileDemoState();
}

class _ListTileDemoState extends State<ListTileDemo> {
  var _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      (Icons.mail_outlined, l10n.tileTitle, l10n.tileSubtitle),
      (Icons.calendar_today_outlined, 'Agenda', null),
      (Icons.notifications_outlined, 'Notifications', null),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'ListTile',
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.mail_outlined),
                title: Text(l10n.tileTitle),
                subtitle: Text(l10n.tileSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.info_outlined),
                title: Text(l10n.tileDense),
                subtitle: const Text('dense: true'),
              ),
              ListTile(
                isThreeLine: true,
                leading: const Icon(Icons.article_outlined),
                title: Text(l10n.tileThreeLine),
                subtitle: Text(l10n.tileThreeLineSubtitle),
              ),
              ListTile(
                enabled: false,
                leading: const Icon(Icons.school_outlined),
                title: Text(l10n.tileDisabled),
                subtitle: const Text('enabled: false'),
                onTap: () {},
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.tileSelect,
          padding: EdgeInsets.zero,
          note: 'selected: true',
          child: Column(
            children: [
              for (final (index, (icon, title, subtitle)) in rows.indexed)
                ListTile(
                  selected: index == _selected,
                  leading: Icon(icon),
                  title: Text(title),
                  subtitle: subtitle == null ? null : Text(subtitle),
                  onTap: () => setState(() => _selected = index),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Divider: thickness, indents, color, height.
class DividerDemo extends StatelessWidget {
  /// Creates the demo.
  const DividerDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget label(String text) => Text(text, style: theme.textTheme.labelMedium);
    return DemoSection(
      'Divider',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('Divider()'),
          const Divider(),
          label('Divider(thickness: 4, color: primary)'),
          Divider(thickness: 4, color: scheme.primary),
          label('Divider(indent: 32, endIndent: 32)'),
          const Divider(indent: 32, endIndent: 32),
          label('Divider(height: 40)'),
          const Divider(height: 40),
          label('...'),
        ],
      ),
    );
  }
}
