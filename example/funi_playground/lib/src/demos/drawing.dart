import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/vector_shape.dart';

import '../kit.dart';
import '../l10n.dart';

/// A five pointed star, in a 24 x 24 space.
const playgroundStarPath =
    'M12 17.27L18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24'
    'l5.46 4.73L5.82 21z';

/// A heart of curves, in a 24 x 24 space.
const playgroundHeartPath =
    'M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3'
    'c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5'
    'c0 3.78-3.4 6.86-8.55 11.54L12 21.35z';

/// A mouse arrow, in a 16 x 24 space.
const playgroundArrowPath =
    'M2 2V18.2L5.8 14.6L8.9 21.6L11.4 20.5L8.4 13.7H13.7Z';

/// Two arcs, an open path, in a 24 x 24 space.
const playgroundArcPath = 'M4 14a8 8 0 1 1 16 0M8 14a4 4 0 1 1 8 0';

/// VectorShape: a drawing from the data of an svg path, filled, outlined,
/// at several sizes.
class VectorShapeDemo extends StatelessWidget {
  /// Creates the demo.
  const VectorShapeDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const space = Size(24, 24);
    Widget labeled(String label, Widget child) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(height: 6),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
    // The box of a shape, outlined: its size, the shape centered in it.
    Widget outlined(Widget child) => Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.shapeFillOutline,
          note:
              'VectorShape(pathData, viewBox: Size(24, 24), color: ..., '
              'strokeColor: ...)',
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              labeled(
                'color',
                VectorShape(
                  playgroundStarPath,
                  viewBox: space,
                  width: 56,
                  color: scheme.primary,
                  semanticLabel: l10n.shapeStar,
                ),
              ),
              labeled(
                'strokeColor',
                VectorShape(
                  playgroundStarPath,
                  viewBox: space,
                  width: 56,
                  strokeColor: scheme.primary,
                  strokeWidth: 1.5,
                ),
              ),
              labeled(
                'color + strokeColor',
                VectorShape(
                  playgroundStarPath,
                  viewBox: space,
                  width: 56,
                  color: scheme.tertiaryContainer,
                  strokeColor: scheme.tertiary,
                  strokeWidth: 1.5,
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.shapeSizes,
          note: l10n.shapeSizesNote,
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              labeled(
                'width: 24',
                outlined(
                  VectorShape(
                    playgroundHeartPath,
                    viewBox: space,
                    width: 24,
                    color: scheme.error,
                  ),
                ),
              ),
              labeled(
                'width: 48',
                outlined(
                  VectorShape(
                    playgroundHeartPath,
                    viewBox: space,
                    width: 48,
                    color: scheme.error,
                  ),
                ),
              ),
              labeled(
                'height: 72',
                outlined(
                  VectorShape(
                    playgroundHeartPath,
                    viewBox: space,
                    height: 72,
                    color: scheme.error,
                  ),
                ),
              ),
              labeled(
                'width: 112, height: 56',
                outlined(
                  VectorShape(
                    playgroundHeartPath,
                    viewBox: space,
                    width: 112,
                    height: 56,
                    color: scheme.error,
                  ),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.shapeCommands,
          note: l10n.shapeCommandsNote,
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              labeled(
                'M V L H Z',
                VectorShape(
                  playgroundArrowPath,
                  viewBox: const Size(16, 24),
                  height: 64,
                  color: scheme.onSurface,
                  strokeColor: scheme.surface,
                  strokeWidth: 1.5,
                ),
              ),
              labeled(
                'a (arcs)',
                VectorShape(
                  playgroundArcPath,
                  viewBox: space,
                  width: 64,
                  strokeColor: scheme.secondary,
                  strokeWidth: 2,
                ),
              ),
              labeled(
                'C c (curves)',
                VectorShape(
                  playgroundHeartPath,
                  viewBox: space,
                  width: 64,
                  color: scheme.secondaryContainer,
                  strokeColor: scheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// CircularProgressIndicator: values, spinning, sizes and colors.
class ProgressDemo extends StatelessWidget {
  /// Creates the demo.
  const ProgressDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget labeled(String label, Widget child) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(height: 6),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.progressValues,
          note: 'CircularProgressIndicator(value: 0.6)',
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              for (final value in [0.0, 0.25, 0.6, 1.0])
                labeled(
                  '$value',
                  CircularProgressIndicator(
                    value: value,
                    semanticsLabel: l10n.progressLabel,
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          l10n.progressSpinning,
          note: 'CircularProgressIndicator()',
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.progressLabel,
            ),
          ),
        ),
        DemoSection(
          l10n.progressStyle,
          note: 'backgroundColor, color, strokeWidth, SizedBox.square',
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CircularProgressIndicator(
                value: 0.7,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.tertiary,
              ),
              CircularProgressIndicator(
                value: 0.4,
                strokeWidth: 8,
                color: scheme.error,
              ),
              const SizedBox.square(
                dimension: 56,
                child: CircularProgressIndicator(value: 0.85),
              ),
              FilledButton.icon(
                onPressed: null,
                icon: const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                label: Text(l10n.progressSaving),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
