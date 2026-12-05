import 'package:funi_ui/funi_ui_material.dart';

import '../l10n.dart';
import '../scope.dart';
import '../themes.dart';

/// The roles of the color scheme, by pairs (a color and the one on it).
List<(String, Color, Color?)> colorRoles(ColorScheme scheme) => [
  ('primary', scheme.primary, scheme.onPrimary),
  ('primaryContainer', scheme.primaryContainer, scheme.onPrimaryContainer),
  ('secondary', scheme.secondary, scheme.onSecondary),
  (
    'secondaryContainer',
    scheme.secondaryContainer,
    scheme.onSecondaryContainer,
  ),
  ('tertiary', scheme.tertiary, scheme.onTertiary),
  ('error', scheme.error, scheme.onError),
  ('surface', scheme.surface, scheme.onSurface),
  ('surfaceContainerLow', scheme.surfaceContainerLow, scheme.onSurface),
  ('surfaceContainerHighest', scheme.surfaceContainerHighest, scheme.onSurface),
  ('inverseSurface', scheme.inverseSurface, scheme.onInverseSurface),
  ('inversePrimary', scheme.inversePrimary, null),
  ('onSurfaceVariant', scheme.onSurfaceVariant, null),
  ('outline', scheme.outline, null),
  ('outlineVariant', scheme.outlineVariant, null),
  ('shadow', scheme.shadow, null),
];

/// The colors tab: every role of the color scheme of the theme.
class ColorsPage extends StatelessWidget {
  /// Creates the page.
  const ColorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = PlaygroundScope.of(context).settings.value;
    final radius = PlaygroundTokens.of(context).radius;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          l10n.colorsText(
            l10n.presetLabel(playgroundPreset(settings.preset)),
            l10n.modeLabel(settings.themeMode),
          ),
          style: theme.textTheme.bodyMedium.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (name, color, on) in colorRoles(scheme))
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  color: color,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: theme.textTheme.labelLarge.copyWith(
                            color: on ?? onColorFor(color),
                          ),
                        ),
                      ),
                      Text(
                        hexOf(color),
                        style: theme.textTheme.labelMedium.copyWith(
                          color: on ?? onColorFor(color),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
