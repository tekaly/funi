import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';
import '../scope.dart';
import '../themes.dart';

/// The settings tab: the theme preset, the brightness, the language.
class SettingsPage extends StatelessWidget {
  /// Creates the page.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PlaygroundScope.of(context).settings;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final l10n = context.l10n;
        final settings = controller.value;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DemoSection(
              l10n.settingsPreset,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in playgroundPresets)
                    ChoicePill(
                      label: l10n.presetLabel(preset),
                      selected: settings.preset == preset.id,
                      onTap: () => controller.setPreset(preset.id),
                      leading: _PresetDots(preset),
                    ),
                ],
              ),
            ),
            DemoSection(
              l10n.settingsMode,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mode in ThemeMode.values)
                    ChoicePill(
                      label: l10n.modeLabel(mode),
                      selected: settings.themeMode == mode,
                      onTap: () => controller.setThemeMode(mode),
                    ),
                ],
              ),
            ),
            DemoSection(
              l10n.settingsLanguage,
              note: controller.store == null ? null : l10n.settingsKept,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoicePill(
                    label: l10n.languageSystem,
                    selected: settings.language == null,
                    onTap: () => controller.setLanguage(null),
                  ),
                  for (final MapEntry(key: code, value: name)
                      in playgroundLanguages.entries)
                    ChoicePill(
                      label: name,
                      selected: settings.language == code,
                      onTap: () => controller.setLanguage(code),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The primary, secondary and tertiary colors of a preset, in the
/// brightness of the page.
class _PresetDots extends StatelessWidget {
  const _PresetDots(this.preset);

  final PlaygroundPreset preset;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = (dark ? preset.dark : preset.light).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorDot(scheme.primary, size: 14),
        const SizedBox(width: 2),
        ColorDot(scheme.secondary, size: 14),
        const SizedBox(width: 2),
        ColorDot(scheme.tertiary, size: 14),
      ],
    );
  }
}
