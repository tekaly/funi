import 'package:meta/meta.dart';

import 'decoration.dart';
import 'geometry.dart';
import 'painting.dart';
import 'widget_state.dart';

/// Where the icon of a button with an icon goes, as a Flutter
/// `IconAlignment`.
enum IconAlignment {
  /// Before the label.
  start,

  /// After the label.
  end,
}

/// The look of a Material button, as a Flutter `ButtonStyle` (the fields
/// funi renders): each one a [WidgetStateProperty], null to take the value
/// of the theme (`ThemeData.filledButtonTheme`...), then the Material 3
/// default of the button. Built by hand or by a button's `styleFrom`.
@immutable
class ButtonStyle {
  /// Creates a button style.
  const ButtonStyle({
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
    this.overlayColor,
    this.elevation,
    this.padding,
    this.minimumSize,
    this.iconColor,
    this.iconSize,
    this.side,
    this.shape,
    this.iconAlignment,
  });

  /// The style of the label (its color is [foregroundColor]).
  final WidgetStateProperty<TextStyle?>? textStyle;

  /// The fill.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// The color of the label (and of the icon without [iconColor]).
  final WidgetStateProperty<Color?>? foregroundColor;

  /// The layer shown over the button when hovered, focused or pressed.
  final WidgetStateProperty<Color?>? overlayColor;

  /// The elevation, the size of the shadow.
  final WidgetStateProperty<double?>? elevation;

  /// The space around the label.
  final WidgetStateProperty<EdgeInsets?>? padding;

  /// The smallest size of the button (its visible part).
  final WidgetStateProperty<Size?>? minimumSize;

  /// The color of the icon.
  final WidgetStateProperty<Color?>? iconColor;

  /// The size of the icon.
  final WidgetStateProperty<double?>? iconSize;

  /// The outline.
  final WidgetStateProperty<BorderSide?>? side;

  /// The shape (Flutter's is an `OutlinedBorder`).
  final WidgetStateProperty<ShapeBorder?>? shape;

  /// Where the icon goes in a button with an icon.
  final IconAlignment? iconAlignment;

  /// A copy of this style with the given fields replaced.
  ButtonStyle copyWith({
    WidgetStateProperty<TextStyle?>? textStyle,
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? overlayColor,
    WidgetStateProperty<double?>? elevation,
    WidgetStateProperty<EdgeInsets?>? padding,
    WidgetStateProperty<Size?>? minimumSize,
    WidgetStateProperty<Color?>? iconColor,
    WidgetStateProperty<double?>? iconSize,
    WidgetStateProperty<BorderSide?>? side,
    WidgetStateProperty<ShapeBorder?>? shape,
    IconAlignment? iconAlignment,
  }) => ButtonStyle(
    textStyle: textStyle ?? this.textStyle,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    foregroundColor: foregroundColor ?? this.foregroundColor,
    overlayColor: overlayColor ?? this.overlayColor,
    elevation: elevation ?? this.elevation,
    padding: padding ?? this.padding,
    minimumSize: minimumSize ?? this.minimumSize,
    iconColor: iconColor ?? this.iconColor,
    iconSize: iconSize ?? this.iconSize,
    side: side ?? this.side,
    shape: shape ?? this.shape,
    iconAlignment: iconAlignment ?? this.iconAlignment,
  );

  /// This style, its null fields taken from [style].
  ButtonStyle merge(ButtonStyle? style) {
    if (style == null) {
      return this;
    }
    return copyWith(
      textStyle: textStyle ?? style.textStyle,
      backgroundColor: backgroundColor ?? style.backgroundColor,
      foregroundColor: foregroundColor ?? style.foregroundColor,
      overlayColor: overlayColor ?? style.overlayColor,
      elevation: elevation ?? style.elevation,
      padding: padding ?? style.padding,
      minimumSize: minimumSize ?? style.minimumSize,
      iconColor: iconColor ?? style.iconColor,
      iconSize: iconSize ?? style.iconSize,
      side: side ?? style.side,
      shape: shape ?? style.shape,
      iconAlignment: iconAlignment ?? style.iconAlignment,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ButtonStyle &&
      other.textStyle == textStyle &&
      other.backgroundColor == backgroundColor &&
      other.foregroundColor == foregroundColor &&
      other.overlayColor == overlayColor &&
      other.elevation == elevation &&
      other.padding == padding &&
      other.minimumSize == minimumSize &&
      other.iconColor == iconColor &&
      other.iconSize == iconSize &&
      other.side == side &&
      other.shape == shape &&
      other.iconAlignment == iconAlignment;

  @override
  int get hashCode => Object.hash(
    textStyle,
    backgroundColor,
    foregroundColor,
    overlayColor,
    elevation,
    padding,
    minimumSize,
    iconColor,
    iconSize,
    side,
    shape,
    iconAlignment,
  );
}

/// [value] in every state, null when null (Flutter's
/// `ButtonStyleButton.allOrNull`).
WidgetStateProperty<T>? buttonAllOrNull<T>(T? value) =>
    value == null ? null : WidgetStatePropertyAll<T>(value);

/// [disabled] when disabled, [enabled] otherwise; null when both are null
/// (Flutter's `ButtonStyleButton.defaultColor`).
WidgetStateProperty<Color?>? buttonDefaultColor(
  Color? enabled,
  Color? disabled,
) {
  if ((enabled ?? disabled) == null) {
    return null;
  }
  return WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled) ? disabled : enabled,
  );
}

/// The overlay of a `styleFrom`: [overlayColor] or [foregroundColor] at
/// 10% pressed or focused, 8% hovered (a transparent [overlayColor]: none).
WidgetStateProperty<Color?>? buttonOverlayColor(
  Color? foregroundColor,
  Color? overlayColor,
) {
  if (overlayColor != null && overlayColor.alpha == 0) {
    return WidgetStatePropertyAll<Color?>(overlayColor);
  }
  final color = overlayColor ?? foregroundColor;
  if (color == null) {
    return null;
  }
  return buttonStateOverlay(color);
}

/// [color] at 10% pressed or focused, 8% hovered, none otherwise: the
/// Material 3 overlay.
WidgetStateProperty<Color?> buttonStateOverlay(Color color) =>
    WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return color.withValues(alpha: 0.1);
      }
      if (states.contains(WidgetState.hovered)) {
        return color.withValues(alpha: 0.08);
      }
      if (states.contains(WidgetState.focused)) {
        return color.withValues(alpha: 0.1);
      }
      return null;
    });
