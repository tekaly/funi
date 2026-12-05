import 'package:funi_ui/funi_ui_material.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../routes.dart';
import '../scope.dart';
import '../themes.dart';

/// The home: a card about funi, then the demos by group.
class HomePage extends StatelessWidget {
  /// Creates the home.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scope = PlaygroundScope.of(context);
    final radius = PlaygroundTokens.of(context).radius;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const _HeroCard(),
        for (final group in PlaygroundGroup.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
            child: Text(
              l10n.groupLabel(group),
              style: theme.textTheme.titleMedium.copyWith(
                color: scheme.primary,
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            color: scheme.surface,
            elevation: 0,
            child: Column(
              children: [
                for (final (index, demo)
                    in playgroundDemos
                        .where((demo) => demo.group == group)
                        .indexed) ...[
                  if (index > 0)
                    Divider(
                      height: 1,
                      indent: 56,
                      color: scheme.outlineVariant,
                    ),
                  ListTile(
                    leading: Icon(demo.icon, color: scheme.primary),
                    title: Text(demo.title),
                    subtitle: Text(demo.description(l10n)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        scope.navigator.open(PlaygroundRoute.demo(demo.id)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = PlaygroundTokens.of(context);
    final scope = PlaygroundScope.of(context);
    final settings = scope.settings.value;
    final renderer = scope.renderer;
    final onHero = tokens.onHero;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tokens.heroStart, tokens.heroEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeTitle,
            style: theme.textTheme.headlineSmall.copyWith(
              color: onHero,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.homeText,
            style: theme.textTheme.bodyMedium.copyWith(color: onHero),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (renderer != null) _HeroChip(l10n.homeRenderer(renderer)),
              _HeroChip(
                l10n.homeTheme(
                  l10n.presetLabel(playgroundPreset(settings.preset)),
                  l10n.modeLabel(settings.themeMode),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final onHero = PlaygroundTokens.of(context).onHero;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      decoration: BoxDecoration(
        color: onHero.withAlpha(0x26),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: onHero.withAlpha(0x59)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium.copyWith(color: onHero),
      ),
    );
  }
}
