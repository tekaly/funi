import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';
import '../themes.dart';

/// Row and Column alignments, Flexible, Expanded, Spacer.
class FlexDemo extends StatelessWidget {
  /// Creates the demo.
  const FlexDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final boxes = [
      DemoBox(scheme.primary),
      DemoBox(scheme.secondary),
      DemoBox(scheme.tertiary),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'Row(mainAxisAlignment: ...)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final alignment in MainAxisAlignment.values) ...[
                Text(alignment.name, style: theme.textTheme.labelMedium),
                const SizedBox(height: 4),
                Container(
                  color: demoBackground(context),
                  child: Row(mainAxisAlignment: alignment, children: boxes),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        DemoSection(
          'Column(crossAxisAlignment: ...)',
          child: Row(
            children: [
              for (final (index, alignment)
                  in CrossAxisAlignment.values.indexed) ...[
                if (index > 0) const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        alignment.name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(4),
                        color: demoBackground(context),
                        child: Column(
                          crossAxisAlignment: alignment,
                          children: [
                            DemoBox(scheme.primary, width: 24, height: 20),
                            const SizedBox(height: 4),
                            DemoBox(scheme.secondary, width: 48, height: 20),
                            const SizedBox(height: 4),
                            DemoBox(scheme.tertiary, width: 36, height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        DemoSection(
          'Expanded, Flexible, Spacer',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Expanded(flex: 1), Expanded(flex: 2)',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: DemoBox(scheme.primary, width: null, label: '1'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: DemoBox(scheme.secondary, width: null, label: '2'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Flexible (60 wide), Expanded',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(child: DemoBox(scheme.primary, width: 60)),
                  const SizedBox(width: 8),
                  Expanded(child: DemoBox(scheme.tertiary, width: null)),
                ],
              ),
              const SizedBox(height: 12),
              Text('Spacer', style: theme.textTheme.labelMedium),
              const SizedBox(height: 4),
              Row(
                children: [
                  DemoBox(scheme.primary),
                  const Spacer(),
                  DemoBox(scheme.secondary),
                  const Spacer(flex: 2),
                  DemoBox(scheme.tertiary),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Center, SizedBox, Padding, IntrinsicHeight.
class BoxDemo extends StatelessWidget {
  /// Creates the demo.
  const BoxDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget labeled(String label, Widget child) => Column(
      children: [
        child,
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'Center, SizedBox, Padding',
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              labeled(
                'Center',
                Container(
                  width: 96,
                  height: 96,
                  color: demoBackground(context),
                  child: Center(child: DemoBox(scheme.primary)),
                ),
              ),
              labeled(
                'SizedBox(80, 48)',
                Container(
                  color: demoBackground(context),
                  child: SizedBox(
                    width: 80,
                    height: 48,
                    child: DemoBox(scheme.secondary, width: null, height: null),
                  ),
                ),
              ),
              labeled(
                'Padding(all: 16)',
                Container(
                  color: demoBackground(context),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: DemoBox(scheme.tertiary),
                  ),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          'IntrinsicHeight',
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    color: scheme.primaryContainer,
                    child: Text(
                      l10n.intrinsicShort,
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    color: scheme.secondaryContainer,
                    child: Text(
                      l10n.intrinsicLong,
                      style: TextStyle(color: scheme.onSecondaryContainer),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Container: color, borders, corners, shadows, gradient, constraints.
class ContainerDemo extends StatelessWidget {
  /// Creates the demo.
  const ContainerDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = PlaygroundTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.containerColor,
          child: Row(
            children: [
              for (final (index, color) in [
                scheme.primary,
                scheme.primaryContainer,
                scheme.secondaryContainer,
                scheme.inversePrimary,
              ].indexed) ...[
                if (index > 0) const SizedBox(width: 8),
                Expanded(child: Container(height: 48, color: color)),
              ],
            ],
          ),
        ),
        DemoSection(
          l10n.containerBorder,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outline),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.primary, width: 3),
                  borderRadius: BorderRadius.circular(tokens.radius),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  borderRadius: BorderRadius.circular(36),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.containerShadow,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final blur in [2.0, 8.0, 20.0])
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.shadow.withAlpha(0x40),
                        offset: Offset(0, blur / 2),
                        blurRadius: blur,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${blur.round()}',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          l10n.containerGradient,
          child: Container(
            height: 96,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tokens.radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [tokens.heroStart, tokens.heroEnd],
              ),
            ),
          ),
        ),
        DemoSection(
          l10n.containerConstraints,
          child: Container(
            color: demoBackground(context),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(minHeight: 64, maxWidth: 220),
              color: scheme.primaryContainer,
              child: Text(
                l10n.containerConstraintsText,
                style: TextStyle(color: scheme.onPrimaryContainer),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Wrap: children on several runs, the alignments of the runs.
class WrapDemo extends StatelessWidget {
  /// Creates the demo.
  const WrapDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = l10n.wrapWords.split(' ');
    Widget chip(String word) => Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        word,
        style: theme.textTheme.labelLarge.copyWith(
          color: scheme.onSecondaryContainer,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.wrapSpacing,
          note: 'Wrap(spacing: 8, runSpacing: 8)',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final word in words) chip(word)],
          ),
        ),
        DemoSection(
          l10n.wrapAlignment,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final alignment in [
                WrapAlignment.start,
                WrapAlignment.center,
                WrapAlignment.end,
                WrapAlignment.spaceBetween,
              ]) ...[
                Text(alignment.name, style: theme.textTheme.labelMedium),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(6),
                  color: demoBackground(context),
                  child: Wrap(
                    alignment: alignment,
                    spacing: 6,
                    runSpacing: 6,
                    children: [for (final word in words.take(5)) chip(word)],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
