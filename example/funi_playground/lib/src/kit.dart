import 'package:funi_ui/funi_ui_material.dart';

import 'parity.dart';
import 'themes.dart';

/// A titled part of a page: its title, then [child] in a bordered box with
/// the corners of the preset, then an optional [note].
class DemoSection extends StatelessWidget {
  /// Creates a section.
  const DemoSection(
    this.title, {
    super.key,
    required this.child,
    this.note,
    this.padding = const EdgeInsets.all(16),
  });

  /// The title.
  final String title;

  /// The content.
  final Widget child;

  /// A line below the box.
  final String? note;

  /// The space around [child] in the box.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = this.note;
    final radius = BorderRadius.circular(PlaygroundTokens.of(context).radius);
    // Measured in the parity mode: the section, its title, its box, its
    // note.
    return ParityProbe(
      title,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ParityProbe(
              'title',
              child: Text(
                title,
                style: theme.textTheme.titleSmall.copyWith(
                  color: scheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // A Material: the ink of the tiles and the wells inside shows.
            ParityProbe(
              'box',
              child: Material(
                color: scheme.surface,
                borderRadius: radius,
                child: Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outlineVariant),
                    borderRadius: radius,
                  ),
                  child: child,
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              ParityProbe(
                'note',
                child: Text(
                  note,
                  style: theme.textTheme.bodySmall.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A rounded choice: the settings, the filters.
class ChoicePill extends StatelessWidget {
  /// Creates a pill.
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  /// The text.
  final String label;

  /// Whether it is the current choice.
  final bool selected;

  /// Chooses it.
  final VoidCallback onTap;

  /// Before the text (color dots).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(100);
    final leading = this.leading;
    return Material(
      color: selected ? scheme.secondaryContainer : scheme.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? scheme.secondaryContainer : scheme.outline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading, const SizedBox(width: 8)],
              // A long label wraps in a narrow page.
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge.copyWith(
                    color: selected
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A filled button with an icon.
class PillButton extends StatelessWidget {
  /// Creates a button.
  const PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  /// The icon.
  final IconData icon;

  /// The text.
  final String label;

  /// Called on a tap.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(100);
    return Material(
      color: scheme.primary,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: scheme.onPrimary),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge.copyWith(
                  color: scheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A label and its value, on a row.
class InfoRow extends StatelessWidget {
  /// Creates a row.
  const InfoRow(this.label, this.value, {super.key});

  /// What the value is (often code: `Theme.of(context).brightness`).
  final String label;

  /// The value.
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: theme.textTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A round dot of [color].
class ColorDot extends StatelessWidget {
  /// Creates a dot.
  const ColorDot(this.color, {super.key, this.size = 18});

  /// Its color.
  final Color color;

  /// Its diameter.
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(size / 2),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
  );
}

/// A small colored box, the children of the layout demos.
class DemoBox extends StatelessWidget {
  /// Creates a box.
  const DemoBox(
    this.color, {
    super.key,
    this.width = 40,
    this.height = 32,
    this.label,
  });

  /// Its color.
  final Color color;

  /// Its width, null to take the one its parent gives.
  final double? width;

  /// Its height, null to take the one its parent gives.
  final double? height;

  /// A text in its center.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: label == null
          ? null
          : Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: onColorFor(color),
                ),
              ),
            ),
    );
  }
}

/// The background of the examples of a section: the lowest container of
/// the scheme.
Color demoBackground(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerLow;
