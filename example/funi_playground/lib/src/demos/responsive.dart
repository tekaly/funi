import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/responsive.dart';

import '../kit.dart';
import '../l10n.dart';

/// ResponsiveGrid and ResponsiveRow: as many columns as fit, children side
/// by side while they fit, laid out by css before any script in html.
class ResponsiveDemo extends StatelessWidget {
  /// Creates the demo.
  const ResponsiveDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget card(String title, String text, {Color? color}) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(text, style: theme.textTheme.bodySmall),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'ResponsiveGrid',
          note: l10n.responsiveGridNote,
          child: ResponsiveGrid(
            minItemWidth: 160,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var index = 1; index <= 5; index++)
                card(
                  l10n.responsiveItem(index),
                  // The items of a row are as tall as its tallest.
                  index == 2 ? l10n.responsiveLongText : l10n.responsiveText,
                ),
            ],
          ),
        ),
        DemoSection(
          'ResponsiveRow',
          note: l10n.responsiveRowNote,
          child: ResponsiveRow(
            spacing: 12,
            runSpacing: 12,
            children: [
              ResponsiveRowChild(
                minWidth: 180,
                child: card(
                  l10n.responsiveSide,
                  l10n.responsiveSideText,
                  color: scheme.secondaryContainer,
                ),
              ),
              ResponsiveRowChild(
                minWidth: 280,
                flex: 2,
                child: card(
                  l10n.responsiveMain,
                  l10n.responsiveLongText,
                  color: scheme.primaryContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
