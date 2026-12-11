part of 'primitives.dart';

// The Material buttons. Their Material 3 defaults are Flutter's (the
// generated `*_defaults_m3.g.dart` of material_ui): the web renderer
// draws them from `defaultStyleOf`, the Flutter one lets Flutter use its
// own (funi_ui_flutter's tests check both are the same).

/// A Material button styled by a [ButtonStyle], as a Flutter
/// `ButtonStyleButton`: a [TextButton], an [ElevatedButton], a
/// [FilledButton] or an [OutlinedButton].
///
/// Its style is its [style], then the theme's (`ThemeData.filledButtonTheme`
/// ...), then the Material 3 default, field by field. A button 40px high
/// takes 48 in the layout (Flutter's padded tap target, on every platform).
sealed class ButtonStyleButton extends PrimitiveWidget {
  const ButtonStyleButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.style,
    this.icon,
    this.iconAlignment,
    this.focusNode,
    required this.child,
  });

  /// Called on a tap (a click, or Enter and Space on the web); null, with
  /// [onLongPress] null too, disables the button.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The style of this button, over the theme's.
  final ButtonStyle? style;

  /// The icon of a button with an icon (a `.icon` constructor), before or
  /// after its label [child].
  final Widget? icon;

  /// Where [icon] goes (the start by default).
  final IconAlignment? iconAlignment;

  /// The node of its focus, to give it the focus from code
  /// ([FocusNode.requestFocus]) and to know when it has it.
  final FocusNode? focusNode;

  /// The label.
  final Widget? child;

  /// Whether the button responds.
  bool get enabled => onPressed != null || onLongPress != null;

  /// The Material 3 style of this button.
  ButtonStyle defaultStyleOf(BuildContext context);

  /// The style of the theme for this button, if any.
  ButtonStyle? themeStyleOf(BuildContext context);
}

/// The Material 3 defaults the buttons share: [background] null is
/// transparent.
ButtonStyle _buttonDefaults(
  ThemeData theme, {
  required Color? background,
  required Color foreground,
  required double elevation,
  required double hoveredElevation,
  WidgetStateProperty<BorderSide?>? side,
  required EdgeInsets padding,
}) {
  final scheme = theme.colorScheme;
  return ButtonStyle(
    textStyle: WidgetStatePropertyAll(theme.textTheme.labelLarge),
    backgroundColor: background == null
        ? const WidgetStatePropertyAll(Color(0x00000000))
        : WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? scheme.onSurface.withValues(alpha: 0.12)
                : background,
          ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? scheme.onSurface.withValues(alpha: 0.38)
          : foreground,
    ),
    overlayColor: buttonStateOverlay(foreground),
    elevation: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return 0;
      }
      if (states.contains(WidgetState.hovered) &&
          !states.contains(WidgetState.pressed)) {
        return hoveredElevation;
      }
      return elevation;
    }),
    padding: WidgetStatePropertyAll(padding),
    minimumSize: const WidgetStatePropertyAll(Size(64, 40)),
    iconSize: const WidgetStatePropertyAll(18),
    iconColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? scheme.onSurface.withValues(alpha: 0.38)
          : foreground,
    ),
    side: side,
    shape: const WidgetStatePropertyAll(StadiumBorder()),
  );
}

/// The padding of a filled, tonal, elevated or outlined button.
EdgeInsets _buttonPadding(Widget? icon) => icon == null
    ? const EdgeInsets.symmetric(horizontal: 24)
    : const EdgeInsets.fromLTRB(16, 0, 24, 0);

/// The `styleFrom` of the buttons (Flutter's, the fields funi renders).
ButtonStyle _styleFrom({
  Color? foregroundColor,
  Color? backgroundColor,
  Color? disabledForegroundColor,
  Color? disabledBackgroundColor,
  Color? iconColor,
  Color? disabledIconColor,
  double? iconSize,
  IconAlignment? iconAlignment,
  Color? overlayColor,
  double? elevation,
  TextStyle? textStyle,
  EdgeInsets? padding,
  Size? minimumSize,
  BorderSide? side,
  ShapeBorder? shape,
}) => ButtonStyle(
  textStyle: buttonAllOrNull(textStyle),
  backgroundColor: buttonDefaultColor(backgroundColor, disabledBackgroundColor),
  foregroundColor: buttonDefaultColor(foregroundColor, disabledForegroundColor),
  overlayColor: buttonOverlayColor(foregroundColor, overlayColor),
  iconColor: buttonDefaultColor(iconColor, disabledIconColor),
  iconSize: buttonAllOrNull(iconSize),
  iconAlignment: iconAlignment,
  elevation: buttonAllOrNull(elevation),
  padding: buttonAllOrNull(padding),
  minimumSize: buttonAllOrNull(minimumSize),
  side: buttonAllOrNull(side),
  shape: buttonAllOrNull(shape),
);

/// A Material 3 text button, as a Flutter `TextButton`: a label in the
/// primary color, no fill (a dialog's actions, a link-like action).
class TextButton extends ButtonStyleButton {
  /// Creates a text button.
  const TextButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required super.child,
  });

  /// Creates a text button with an [icon] before its [label] (after with
  /// [iconAlignment] end).
  const TextButton.icon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required Widget super.icon,
    required Widget label,
    super.iconAlignment,
  }) : super(child: label);

  /// A style from simple values, as Flutter's `TextButton.styleFrom`: the
  /// overlay is the [foregroundColor].
  static ButtonStyle styleFrom({
    Color? foregroundColor,
    Color? backgroundColor,
    Color? disabledForegroundColor,
    Color? disabledBackgroundColor,
    Color? iconColor,
    Color? disabledIconColor,
    double? iconSize,
    IconAlignment? iconAlignment,
    Color? overlayColor,
    double? elevation,
    TextStyle? textStyle,
    EdgeInsets? padding,
    Size? minimumSize,
    BorderSide? side,
    ShapeBorder? shape,
  }) => _styleFrom(
    foregroundColor: foregroundColor,
    backgroundColor: backgroundColor,
    disabledForegroundColor: disabledForegroundColor,
    disabledBackgroundColor: disabledBackgroundColor,
    iconColor: iconColor,
    disabledIconColor: disabledIconColor,
    iconSize: iconSize,
    iconAlignment: iconAlignment,
    overlayColor: overlayColor,
    elevation: elevation,
    textStyle: textStyle,
    padding: padding,
    minimumSize: minimumSize,
    side: side,
    shape: shape,
  );

  @override
  ButtonStyle defaultStyleOf(BuildContext context) {
    final theme = Theme.of(context);
    return _buttonDefaults(
      theme,
      background: null,
      foreground: theme.colorScheme.primary,
      elevation: 0,
      hoveredElevation: 0,
      padding: icon == null
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
          : const EdgeInsets.fromLTRB(12, 8, 16, 8),
    );
  }

  @override
  ButtonStyle? themeStyleOf(BuildContext context) =>
      Theme.of(context).textButtonTheme.style;
}

/// A Material 3 elevated button, as a Flutter `ElevatedButton`: a label in
/// the primary color on a raised surface.
class ElevatedButton extends ButtonStyleButton {
  /// Creates an elevated button.
  const ElevatedButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required super.child,
  });

  /// Creates an elevated button with an [icon] before its [label].
  const ElevatedButton.icon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required Widget super.icon,
    required Widget label,
    super.iconAlignment,
  }) : super(child: label);

  /// A style from simple values, as Flutter's `ElevatedButton.styleFrom`.
  static ButtonStyle styleFrom({
    Color? foregroundColor,
    Color? backgroundColor,
    Color? disabledForegroundColor,
    Color? disabledBackgroundColor,
    Color? iconColor,
    Color? disabledIconColor,
    double? iconSize,
    IconAlignment? iconAlignment,
    Color? overlayColor,
    double? elevation,
    TextStyle? textStyle,
    EdgeInsets? padding,
    Size? minimumSize,
    BorderSide? side,
    ShapeBorder? shape,
  }) => _styleFrom(
    foregroundColor: foregroundColor,
    backgroundColor: backgroundColor,
    disabledForegroundColor: disabledForegroundColor,
    disabledBackgroundColor: disabledBackgroundColor,
    iconColor: iconColor,
    disabledIconColor: disabledIconColor,
    iconSize: iconSize,
    iconAlignment: iconAlignment,
    overlayColor: overlayColor,
    elevation: elevation,
    textStyle: textStyle,
    padding: padding,
    minimumSize: minimumSize,
    side: side,
    shape: shape,
  );

  @override
  ButtonStyle defaultStyleOf(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _buttonDefaults(
      theme,
      background: scheme.surfaceContainerLow,
      foreground: scheme.primary,
      elevation: 1,
      hoveredElevation: 3,
      padding: _buttonPadding(icon),
    );
  }

  @override
  ButtonStyle? themeStyleOf(BuildContext context) =>
      Theme.of(context).elevatedButtonTheme.style;
}

enum _FilledButtonVariant { filled, tonal }

/// A Material 3 filled button, as a Flutter `FilledButton`: the main
/// action, a label on the primary color ([FilledButton.tonal]: on the
/// secondary container).
class FilledButton extends ButtonStyleButton {
  /// Creates a filled button.
  const FilledButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required super.child,
  }) : _variant = _FilledButtonVariant.filled;

  /// Creates a filled button with an [icon] before its [label].
  const FilledButton.icon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required Widget super.icon,
    required Widget label,
    super.iconAlignment,
  }) : _variant = _FilledButtonVariant.filled,
       super(child: label);

  /// Creates a tonal filled button: a secondary action.
  const FilledButton.tonal({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required super.child,
  }) : _variant = _FilledButtonVariant.tonal;

  /// Creates a tonal filled button with an [icon] before its [label].
  const FilledButton.tonalIcon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required Widget super.icon,
    required Widget label,
    super.iconAlignment,
  }) : _variant = _FilledButtonVariant.tonal,
       super(child: label);

  final _FilledButtonVariant _variant;

  /// Whether this is a tonal button.
  bool get isTonal => _variant == _FilledButtonVariant.tonal;

  /// A style from simple values, as Flutter's `FilledButton.styleFrom`.
  static ButtonStyle styleFrom({
    Color? foregroundColor,
    Color? backgroundColor,
    Color? disabledForegroundColor,
    Color? disabledBackgroundColor,
    Color? iconColor,
    Color? disabledIconColor,
    double? iconSize,
    IconAlignment? iconAlignment,
    Color? overlayColor,
    double? elevation,
    TextStyle? textStyle,
    EdgeInsets? padding,
    Size? minimumSize,
    BorderSide? side,
    ShapeBorder? shape,
  }) => _styleFrom(
    foregroundColor: foregroundColor,
    backgroundColor: backgroundColor,
    disabledForegroundColor: disabledForegroundColor,
    disabledBackgroundColor: disabledBackgroundColor,
    iconColor: iconColor,
    disabledIconColor: disabledIconColor,
    iconSize: iconSize,
    iconAlignment: iconAlignment,
    overlayColor: overlayColor,
    elevation: elevation,
    textStyle: textStyle,
    padding: padding,
    minimumSize: minimumSize,
    side: side,
    shape: shape,
  );

  @override
  ButtonStyle defaultStyleOf(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _buttonDefaults(
      theme,
      background: isTonal ? scheme.secondaryContainer : scheme.primary,
      foreground: isTonal ? scheme.onSecondaryContainer : scheme.onPrimary,
      elevation: 0,
      hoveredElevation: 1,
      padding: _buttonPadding(icon),
    );
  }

  @override
  ButtonStyle? themeStyleOf(BuildContext context) =>
      Theme.of(context).filledButtonTheme.style;
}

/// A Material 3 outlined button, as a Flutter `OutlinedButton`: a label in
/// the primary color in an outline.
class OutlinedButton extends ButtonStyleButton {
  /// Creates an outlined button.
  const OutlinedButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required super.child,
  });

  /// Creates an outlined button with an [icon] before its [label].
  const OutlinedButton.icon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.style,
    super.focusNode,
    required Widget super.icon,
    required Widget label,
    super.iconAlignment,
  }) : super(child: label);

  /// A style from simple values, as Flutter's `OutlinedButton.styleFrom`.
  static ButtonStyle styleFrom({
    Color? foregroundColor,
    Color? backgroundColor,
    Color? disabledForegroundColor,
    Color? disabledBackgroundColor,
    Color? iconColor,
    Color? disabledIconColor,
    double? iconSize,
    IconAlignment? iconAlignment,
    Color? overlayColor,
    double? elevation,
    TextStyle? textStyle,
    EdgeInsets? padding,
    Size? minimumSize,
    BorderSide? side,
    ShapeBorder? shape,
  }) => _styleFrom(
    foregroundColor: foregroundColor,
    backgroundColor: backgroundColor,
    disabledForegroundColor: disabledForegroundColor,
    disabledBackgroundColor: disabledBackgroundColor,
    iconColor: iconColor,
    disabledIconColor: disabledIconColor,
    iconSize: iconSize,
    iconAlignment: iconAlignment,
    overlayColor: overlayColor,
    elevation: elevation,
    textStyle: textStyle,
    padding: padding,
    minimumSize: minimumSize,
    side: side,
    shape: shape,
  );

  @override
  ButtonStyle defaultStyleOf(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _buttonDefaults(
      theme,
      background: null,
      foreground: scheme.primary,
      elevation: 0,
      hoveredElevation: 0,
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: scheme.onSurface.withValues(alpha: 0.12));
        }
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: scheme.primary);
        }
        return BorderSide(color: scheme.outline);
      }),
      padding: _buttonPadding(icon),
    );
  }

  @override
  ButtonStyle? themeStyleOf(BuildContext context) =>
      Theme.of(context).outlinedButtonTheme.style;
}

/// The variants of an [IconButton].
enum IconButtonVariant {
  /// No fill (Flutter's `IconButton`).
  standard,

  /// On the primary color.
  filled,

  /// On the secondary container.
  filledTonal,

  /// In an outline.
  outlined,
}

/// A Material 3 icon button, as a Flutter `IconButton`: an icon in a 40px
/// circle (48 in the layout), with a tooltip.
class IconButton extends PrimitiveWidget {
  /// Creates a standard icon button.
  const IconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.color,
    this.iconSize,
    this.padding,
    this.style,
    this.focusNode,
  }) : variant = IconButtonVariant.standard;

  /// Creates an icon button on the primary color.
  const IconButton.filled({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.color,
    this.iconSize,
    this.padding,
    this.style,
    this.focusNode,
  }) : variant = IconButtonVariant.filled;

  /// Creates an icon button on the secondary container.
  const IconButton.filledTonal({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.color,
    this.iconSize,
    this.padding,
    this.style,
    this.focusNode,
  }) : variant = IconButtonVariant.filledTonal;

  /// Creates an icon button in an outline.
  const IconButton.outlined({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.color,
    this.iconSize,
    this.padding,
    this.style,
    this.focusNode,
  }) : variant = IconButtonVariant.outlined;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// The icon, usually an [Icon].
  final Widget icon;

  /// The text shown on hover or long press, and read by screen readers.
  final String? tooltip;

  /// The color of the icon (over the style's).
  final Color? color;

  /// The size of the icon (24 by default).
  final double? iconSize;

  /// The space around the icon (8 by default).
  final EdgeInsets? padding;

  /// The style, over the theme's.
  final ButtonStyle? style;

  /// The node of its focus, to give it the focus from code
  /// ([FocusNode.requestFocus]) and to know when it has it.
  final FocusNode? focusNode;

  /// Which icon button.
  final IconButtonVariant variant;

  /// Whether the button responds.
  bool get enabled => onPressed != null;

  /// A style from simple values, as Flutter's `IconButton.styleFrom`.
  static ButtonStyle styleFrom({
    Color? foregroundColor,
    Color? backgroundColor,
    Color? disabledForegroundColor,
    Color? disabledBackgroundColor,
    Color? overlayColor,
    double? iconSize,
    EdgeInsets? padding,
    Size? minimumSize,
    BorderSide? side,
    ShapeBorder? shape,
  }) => ButtonStyle(
    backgroundColor: buttonDefaultColor(
      backgroundColor,
      disabledBackgroundColor,
    ),
    foregroundColor: buttonDefaultColor(
      foregroundColor,
      disabledForegroundColor,
    ),
    overlayColor: buttonOverlayColor(foregroundColor, overlayColor),
    iconSize: buttonAllOrNull(iconSize),
    padding: buttonAllOrNull(padding),
    minimumSize: buttonAllOrNull(minimumSize),
    side: buttonAllOrNull(side),
    shape: buttonAllOrNull(shape),
  );

  /// The Material 3 style of this button.
  ButtonStyle defaultStyleOf(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disabledForeground = scheme.onSurface.withValues(alpha: 0.38);
    final (Color? background, Color foreground) = switch (variant) {
      IconButtonVariant.standard => (null, scheme.onSurfaceVariant),
      IconButtonVariant.filled => (scheme.primary, scheme.onPrimary),
      IconButtonVariant.filledTonal => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      IconButtonVariant.outlined => (null, scheme.onSurfaceVariant),
    };
    return ButtonStyle(
      backgroundColor: background == null
          ? const WidgetStatePropertyAll(Color(0x00000000))
          : WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? scheme.onSurface.withValues(alpha: 0.12)
                  : background,
            ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? disabledForeground
            : foreground,
      ),
      overlayColor: variant == IconButtonVariant.outlined
          ? WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return scheme.onSurface.withValues(alpha: 0.1);
              }
              if (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)) {
                return scheme.onSurfaceVariant.withValues(alpha: 0.08);
              }
              return const Color(0x00000000);
            })
          : WidgetStateProperty.resolveWith(
              (states) =>
                  buttonStateOverlay(foreground).resolve(states) ??
                  const Color(0x00000000),
            ),
      elevation: const WidgetStatePropertyAll(0),
      padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
      minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
      iconSize: const WidgetStatePropertyAll(24),
      side: variant == IconButtonVariant.outlined
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? BorderSide(color: scheme.onSurface.withValues(alpha: 0.12))
                  : BorderSide(color: scheme.outline),
            )
          : null,
      shape: const WidgetStatePropertyAll(StadiumBorder()),
    );
  }

  /// The style of the theme for this button, if any.
  ButtonStyle? themeStyleOf(BuildContext context) =>
      Theme.of(context).iconButtonTheme.style;
}
