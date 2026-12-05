import 'package:funi_ui/funi_ui_material.dart';

import '../l10n.dart';

/// The 15 styles of a text theme, by their names.
List<(String, TextStyle)> textStyles(TextTheme theme) => [
  ('displayLarge', theme.displayLarge),
  ('displayMedium', theme.displayMedium),
  ('displaySmall', theme.displaySmall),
  ('headlineLarge', theme.headlineLarge),
  ('headlineMedium', theme.headlineMedium),
  ('headlineSmall', theme.headlineSmall),
  ('titleLarge', theme.titleLarge),
  ('titleMedium', theme.titleMedium),
  ('titleSmall', theme.titleSmall),
  ('bodyLarge', theme.bodyLarge),
  ('bodyMedium', theme.bodyMedium),
  ('bodySmall', theme.bodySmall),
  ('labelLarge', theme.labelLarge),
  ('labelMedium', theme.labelMedium),
  ('labelSmall', theme.labelSmall),
];

/// The typography tab: every style of the text theme.
class TypographyPage extends StatelessWidget {
  /// Creates the page.
  const TypographyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          l10n.typographyText,
          style: theme.textTheme.bodyMedium.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        for (final (name, style) in textStyles(theme.textTheme)) ...[
          const SizedBox(height: 16),
          Text(
            '$name · ${style.fontSize?.round()} · w${style.fontWeight?.value}',
            style: theme.textTheme.labelSmall.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.typographySample,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
