import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';
import '../scope.dart';
import '../themes.dart';

/// A ValueNotifier and a ListenableBuilder: a counter.
class ListenableDemo extends StatefulWidget {
  /// Creates the demo.
  const ListenableDemo({super.key});

  @override
  State<ListenableDemo> createState() => _ListenableDemoState();
}

class _ListenableDemoState extends State<ListenableDemo> {
  final _counter = ValueNotifier(0);

  @override
  void dispose() {
    _counter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DemoSection(
      l10n.counter,
      note: 'ListenableBuilder(listenable: counter, builder: ..., child: ...)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListenableBuilder(
            listenable: _counter,
            builder: (context, child) => Row(
              children: [
                Text(
                  '${_counter.value}',
                  style: theme.textTheme.displaySmall.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: child!),
              ],
            ),
            child: Text(
              l10n.builtOnce,
              style: theme.textTheme.bodySmall.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PillButton(
                icon: Icons.remove,
                label: l10n.decrement,
                onTap: () => _counter.value--,
              ),
              PillButton(
                icon: Icons.add,
                label: l10n.increment,
                onTap: () => _counter.value++,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Theme.of, a Theme around a part of the page, a theme extension.
class ThemeDemo extends StatelessWidget {
  /// Creates the demo.
  const ThemeDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'Theme.of(context)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoRow('brightness', theme.brightness.name),
              InfoRow('colorScheme.primary', hexOf(theme.colorScheme.primary)),
              InfoRow('colorScheme.surface', hexOf(theme.colorScheme.surface)),
              InfoRow(
                'textTheme.bodyMedium.fontSize',
                '${theme.textTheme.bodyMedium.fontSize}',
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.themeOverride,
          note:
              'Theme(data: theme.copyWith(colorScheme: '
              'ColorScheme.fromSeed(...)), child: ...)',
          child: Theme(
            data: theme.copyWith(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFB3261E),
                brightness: theme.brightness,
              ),
            ),
            child: const _ThemedSample(),
          ),
        ),
        DemoSection(
          l10n.themeExtension,
          note: l10n.themeExtensionText,
          child: const _TokensSample(),
        ),
      ],
    );
  }
}

class _ThemedSample extends StatelessWidget {
  const _ThemedSample();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(
          PlaygroundTokens.of(context).radius,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_outlined, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.themeOverrideText,
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
          ),
          const SizedBox(width: 12),
          ColorDot(scheme.primary, size: 24),
        ],
      ),
    );
  }
}

class _TokensSample extends StatelessWidget {
  const _TokensSample();

  @override
  Widget build(BuildContext context) {
    final tokens = PlaygroundTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoRow('radius', '${tokens.radius}'),
        InfoRow('heroStart', hexOf(tokens.heroStart)),
        InfoRow('heroEnd', hexOf(tokens.heroEnd)),
        const SizedBox(height: 8),
        Container(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(tokens.radius),
            gradient: LinearGradient(
              colors: [tokens.heroStart, tokens.heroEnd],
            ),
          ),
        ),
      ],
    );
  }
}

/// MediaQuery: the brightness of the platform, the theme used.
class MediaQueryDemo extends StatelessWidget {
  /// Creates the demo.
  const MediaQueryDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scope = PlaygroundScope.of(context);
    return DemoSection(
      'MediaQuery',
      note: l10n.mediaQueryNote,
      child: ListenableBuilder(
        listenable: scope.settings,
        builder: (context, child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoRow(
              'MediaQuery.platformBrightnessOf',
              MediaQuery.platformBrightnessOf(context).name,
            ),
            InfoRow('themeMode', scope.settings.value.themeMode.name),
            InfoRow(
              'Theme.of(context).brightness',
              Theme.of(context).brightness.name,
            ),
            if (scope.renderer case final renderer?)
              InfoRow('renderer', renderer),
          ],
        ),
      ),
    );
  }
}

/// Localizations: the locale of the app, a plural message.
class LocalizationsDemo extends StatefulWidget {
  /// Creates the demo.
  const LocalizationsDemo({super.key});

  @override
  State<LocalizationsDemo> createState() => _LocalizationsDemoState();
}

class _LocalizationsDemoState extends State<LocalizationsDemo> {
  var _count = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'Localizations',
          note: l10n.localeNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoRow(
                'Localizations.localeOf',
                Localizations.localeOf(context).toLanguageTag(),
              ),
              InfoRow('localeName', l10n.localeName),
              InfoRow(
                'supportedLocales',
                PlaygroundLocalizations.supportedLocales
                    .map((locale) => locale.toLanguageTag())
                    .join(', '),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.plurals,
          note: '{count, plural, =0{...} =1{...} other{...}}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.itemCount(_count),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  PillButton(
                    icon: Icons.remove,
                    label: l10n.decrement,
                    onTap: () =>
                        setState(() => _count = _count > 0 ? _count - 1 : 0),
                  ),
                  PillButton(
                    icon: Icons.add,
                    label: l10n.increment,
                    onTap: () => setState(() => _count++),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
