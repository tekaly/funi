import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// The width from which the card puts its picture beside its text.
const layoutBuilderCardWideWidth = 340.0;

/// LayoutBuilder: a card laid out by the room its parent gives (not by the
/// window), the constraints received, and what html gives of them.
class LayoutBuilderDemo extends StatelessWidget {
  /// Creates the demo.
  const LayoutBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.layoutBuilderWidths,
          note:
              'LayoutBuilder(builder: (context, constraints) => '
              'constraints.maxWidth >= 340 ? Row(...) : Column(...))',
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SeedCard(),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(width: 260, child: _SeedCard()),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.layoutBuilderConstraints,
          note: l10n.layoutBuilderResizeNote,
          child: LayoutBuilder(
            builder: (context, constraints) => Text(
              'maxWidth: ${_size(constraints.maxWidth)}, '
              'maxHeight: ${_size(constraints.maxHeight)}',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
        DemoSection(
          l10n.layoutBuilderHtml,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outlined, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.layoutBuilderHtmlText,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A size of the constraints: its pixels, or ∞.
String _size(double value) => value.isFinite ? '${value.round()}' : '∞';

/// The card: its picture beside its text when its column gives it room
/// enough, above otherwise; the width it got below.
class _SeedCard extends StatelessWidget {
  const _SeedCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.round();
        final wide = constraints.maxWidth >= layoutBuilderCardWideWidth;
        final picture = Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Icon(Icons.eco, color: scheme.onTertiaryContainer),
          ),
        );
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.layoutBuilderCardTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.layoutBuilderCardText, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              wide
                  ? l10n.layoutBuilderSideBySide(width)
                  : l10n.layoutBuilderStacked(width),
              style: theme.textTheme.labelSmall.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        );
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    picture,
                    const SizedBox(width: 12),
                    Expanded(child: text),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(alignment: Alignment.centerLeft, child: picture),
                    const SizedBox(height: 12),
                    text,
                  ],
                ),
        );
      },
    );
  }
}
