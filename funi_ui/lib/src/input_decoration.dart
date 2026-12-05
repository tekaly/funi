import 'package:meta/meta.dart';

import 'decoration.dart';
import 'framework.dart';
import 'geometry.dart';
import 'painting.dart';
import 'theme.dart';
import 'widget_state.dart';

/// The border of a text field, as a Flutter `InputBorder`: [none], an
/// [UnderlineInputBorder] (the default) or an [OutlineInputBorder].
@immutable
sealed class InputBorder {
  const InputBorder({this.borderSide = const BorderSide()});

  /// No border (its fill still shows).
  static const InputBorder none = NoInputBorder();

  /// The line of the border; its color and width are those of the
  /// Material 3 state (enabled, hovered, focused, error) unless the border
  /// is one of the state borders of the decoration.
  final BorderSide borderSide;

  /// Whether the border goes around the field (the label floats on it).
  bool get isOutline;

  /// A copy of this border with another side.
  InputBorder copyWith({BorderSide? borderSide});
}

/// The border of [InputBorder.none].
final class NoInputBorder extends InputBorder {
  /// [InputBorder.none].
  const NoInputBorder() : super(borderSide: BorderSide.none);

  @override
  bool get isOutline => false;

  @override
  NoInputBorder copyWith({BorderSide? borderSide}) => this;

  @override
  bool operator ==(Object other) => other is NoInputBorder;

  @override
  int get hashCode => (NoInputBorder).hashCode;
}

/// A line under the field, as a Flutter `UnderlineInputBorder` (its top
/// corners rounded for a filled field).
class UnderlineInputBorder extends InputBorder {
  /// Creates an underline.
  const UnderlineInputBorder({
    super.borderSide,
    this.borderRadius = const BorderRadius.only(
      topLeft: Radius.circular(4),
      topRight: Radius.circular(4),
    ),
  });

  /// The corners of the fill.
  final BorderRadius borderRadius;

  @override
  bool get isOutline => false;

  @override
  UnderlineInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
  }) => UnderlineInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  bool operator ==(Object other) =>
      other is UnderlineInputBorder &&
      other.borderSide == borderSide &&
      other.borderRadius == borderRadius;

  @override
  int get hashCode => Object.hash(borderSide, borderRadius);
}

/// A rounded rectangle around the field, as a Flutter
/// `OutlineInputBorder`: the floating label cuts its top line, [gapPadding]
/// on each side.
class OutlineInputBorder extends InputBorder {
  /// Creates an outline.
  const OutlineInputBorder({
    super.borderSide,
    this.borderRadius = const BorderRadius.all(Radius.circular(4)),
    this.gapPadding = 4,
  });

  /// The corners.
  final BorderRadius borderRadius;

  /// The space on each side of the floating label, in the top line.
  final double gapPadding;

  @override
  bool get isOutline => true;

  @override
  OutlineInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => OutlineInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
  );

  @override
  bool operator ==(Object other) =>
      other is OutlineInputBorder &&
      other.borderSide == borderSide &&
      other.borderRadius == borderRadius &&
      other.gapPadding == gapPadding;

  @override
  int get hashCode => Object.hash(borderSide, borderRadius, gapPadding);
}

/// When the label of a field floats above its text, as a Flutter
/// `FloatingLabelBehavior`.
enum FloatingLabelBehavior {
  /// Never: the label shows in the empty field only.
  never,

  /// When the field has the focus or a text.
  auto,

  /// Always.
  always,
}

/// The defaults of the decorations of the text fields of a theme, as a
/// Flutter `InputDecorationThemeData` (`ThemeData.inputDecorationTheme`).
@immutable
class InputDecorationThemeData {
  /// Creates the defaults.
  const InputDecorationThemeData({
    this.labelStyle,
    this.floatingLabelStyle,
    this.helperStyle,
    this.hintStyle,
    this.errorStyle,
    this.floatingLabelBehavior = FloatingLabelBehavior.auto,
    this.isDense = false,
    this.contentPadding,
    this.prefixIconColor,
    this.suffixIconColor,
    this.filled = false,
    this.fillColor,
    this.hoverColor,
    this.errorBorder,
    this.focusedBorder,
    this.focusedErrorBorder,
    this.disabledBorder,
    this.enabledBorder,
    this.border,
  });

  /// The label in the empty field.
  final TextStyle? labelStyle;

  /// The label floating above the text.
  final TextStyle? floatingLabelStyle;

  /// The helper text under the field.
  final TextStyle? helperStyle;

  /// The hint in the empty field.
  final TextStyle? hintStyle;

  /// The error text under the field.
  final TextStyle? errorStyle;

  /// When the label floats.
  final FloatingLabelBehavior floatingLabelBehavior;

  /// A smaller field.
  final bool isDense;

  /// The space around the text, in the field.
  final EdgeInsets? contentPadding;

  /// The color of the prefix icon.
  final Color? prefixIconColor;

  /// The color of the suffix icon.
  final Color? suffixIconColor;

  /// Whether the field is filled with [fillColor].
  final bool filled;

  /// The fill of a filled field.
  final Color? fillColor;

  /// The fill of a filled field under the mouse, over [fillColor].
  final Color? hoverColor;

  /// The border with an error.
  final InputBorder? errorBorder;

  /// The border with the focus.
  final InputBorder? focusedBorder;

  /// The border with an error and the focus.
  final InputBorder? focusedErrorBorder;

  /// The border of a disabled field.
  final InputBorder? disabledBorder;

  /// The border of an enabled field.
  final InputBorder? enabledBorder;

  /// The border, its side that of the state, when no state border is given.
  final InputBorder? border;

  @override
  bool operator ==(Object other) =>
      other is InputDecorationThemeData &&
      other.labelStyle == labelStyle &&
      other.floatingLabelStyle == floatingLabelStyle &&
      other.helperStyle == helperStyle &&
      other.hintStyle == hintStyle &&
      other.errorStyle == errorStyle &&
      other.floatingLabelBehavior == floatingLabelBehavior &&
      other.isDense == isDense &&
      other.contentPadding == contentPadding &&
      other.prefixIconColor == prefixIconColor &&
      other.suffixIconColor == suffixIconColor &&
      other.filled == filled &&
      other.fillColor == fillColor &&
      other.hoverColor == hoverColor &&
      other.errorBorder == errorBorder &&
      other.focusedBorder == focusedBorder &&
      other.focusedErrorBorder == focusedErrorBorder &&
      other.disabledBorder == disabledBorder &&
      other.enabledBorder == enabledBorder &&
      other.border == border;

  @override
  int get hashCode => Object.hashAll([
    labelStyle,
    floatingLabelStyle,
    helperStyle,
    hintStyle,
    errorStyle,
    floatingLabelBehavior,
    isDense,
    contentPadding,
    prefixIconColor,
    suffixIconColor,
    filled,
    fillColor,
    hoverColor,
    errorBorder,
    focusedBorder,
    focusedErrorBorder,
    disabledBorder,
    enabledBorder,
    border,
  ]);
}

/// Flutter's older name of [InputDecorationThemeData], still accepted by
/// `ThemeData`: `InputDecorationTheme(filled: true)`.
typedef InputDecorationTheme = InputDecorationThemeData;

/// The label, hint, helper, error, icons and border of a text field, as a
/// Flutter `InputDecoration`.
@immutable
class InputDecoration {
  /// Creates a decoration; the values left null are those of the theme
  /// (`ThemeData.inputDecorationTheme`), then Material 3's.
  const InputDecoration({
    this.labelText,
    this.labelStyle,
    this.floatingLabelStyle,
    this.helperText,
    this.helperStyle,
    this.hintText,
    this.hintStyle,
    this.errorText,
    this.errorStyle,
    this.floatingLabelBehavior,
    this.isDense,
    this.contentPadding,
    this.prefixIcon,
    this.prefixIconColor,
    this.suffixIcon,
    this.suffixIconColor,
    this.counterText,
    this.filled,
    this.fillColor,
    this.hoverColor,
    this.errorBorder,
    this.focusedBorder,
    this.focusedErrorBorder,
    this.disabledBorder,
    this.enabledBorder,
    this.border,
    this.enabled = true,
  });

  /// The label: in the empty field, floating above the text otherwise.
  final String? labelText;

  /// The style of the label in the empty field.
  final TextStyle? labelStyle;

  /// The style of the floating label.
  final TextStyle? floatingLabelStyle;

  /// A text under the field.
  final String? helperText;

  /// The style of [helperText].
  final TextStyle? helperStyle;

  /// A text in the empty field (with the focus when there is a label).
  final String? hintText;

  /// The style of [hintText].
  final TextStyle? hintStyle;

  /// An error under the field, in place of [helperText]: the field shows
  /// its error colors.
  final String? errorText;

  /// The style of [errorText].
  final TextStyle? errorStyle;

  /// When the label floats.
  final FloatingLabelBehavior? floatingLabelBehavior;

  /// A smaller field.
  final bool? isDense;

  /// The space around the text, in the field.
  final EdgeInsets? contentPadding;

  /// An icon before the text, in a 48x48 box.
  final Widget? prefixIcon;

  /// The color of [prefixIcon].
  final Color? prefixIconColor;

  /// An icon after the text, in a 48x48 box.
  final Widget? suffixIcon;

  /// The color of [suffixIcon].
  final Color? suffixIconColor;

  /// The text at the end of the line under the field, in place of the
  /// `count/maxLength` counter of a field with a maximum length (empty:
  /// none).
  final String? counterText;

  /// Whether the field is filled with [fillColor].
  final bool? filled;

  /// The fill of a filled field.
  final Color? fillColor;

  /// The fill of a filled field under the mouse, over [fillColor].
  final Color? hoverColor;

  /// The border with an error.
  final InputBorder? errorBorder;

  /// The border with the focus.
  final InputBorder? focusedBorder;

  /// The border with an error and the focus.
  final InputBorder? focusedErrorBorder;

  /// The border of a disabled field.
  final InputBorder? disabledBorder;

  /// The border of an enabled field.
  final InputBorder? enabledBorder;

  /// The border, its side that of the state, when no state border is given.
  final InputBorder? border;

  /// Whether the field takes input (a disabled field is grayed).
  final bool enabled;

  /// This decoration, its null values those of [theme].
  InputDecoration applyDefaults(InputDecorationThemeData theme) =>
      InputDecoration(
        labelText: labelText,
        labelStyle: labelStyle ?? theme.labelStyle,
        floatingLabelStyle: floatingLabelStyle ?? theme.floatingLabelStyle,
        helperText: helperText,
        helperStyle: helperStyle ?? theme.helperStyle,
        hintText: hintText,
        hintStyle: hintStyle ?? theme.hintStyle,
        errorText: errorText,
        errorStyle: errorStyle ?? theme.errorStyle,
        floatingLabelBehavior:
            floatingLabelBehavior ?? theme.floatingLabelBehavior,
        isDense: isDense ?? theme.isDense,
        contentPadding: contentPadding ?? theme.contentPadding,
        prefixIcon: prefixIcon,
        prefixIconColor: prefixIconColor ?? theme.prefixIconColor,
        suffixIcon: suffixIcon,
        suffixIconColor: suffixIconColor ?? theme.suffixIconColor,
        counterText: counterText,
        filled: filled ?? theme.filled,
        fillColor: fillColor ?? theme.fillColor,
        hoverColor: hoverColor ?? theme.hoverColor,
        errorBorder: errorBorder ?? theme.errorBorder,
        focusedBorder: focusedBorder ?? theme.focusedBorder,
        focusedErrorBorder: focusedErrorBorder ?? theme.focusedErrorBorder,
        disabledBorder: disabledBorder ?? theme.disabledBorder,
        enabledBorder: enabledBorder ?? theme.enabledBorder,
        border: border ?? theme.border,
        enabled: enabled,
      );

  /// A copy of this decoration with the given fields replaced.
  InputDecoration copyWith({
    String? labelText,
    TextStyle? labelStyle,
    TextStyle? floatingLabelStyle,
    String? helperText,
    TextStyle? helperStyle,
    String? hintText,
    TextStyle? hintStyle,
    String? errorText,
    TextStyle? errorStyle,
    FloatingLabelBehavior? floatingLabelBehavior,
    bool? isDense,
    EdgeInsets? contentPadding,
    Widget? prefixIcon,
    Color? prefixIconColor,
    Widget? suffixIcon,
    Color? suffixIconColor,
    String? counterText,
    bool? filled,
    Color? fillColor,
    Color? hoverColor,
    InputBorder? errorBorder,
    InputBorder? focusedBorder,
    InputBorder? focusedErrorBorder,
    InputBorder? disabledBorder,
    InputBorder? enabledBorder,
    InputBorder? border,
    bool? enabled,
  }) => InputDecoration(
    labelText: labelText ?? this.labelText,
    labelStyle: labelStyle ?? this.labelStyle,
    floatingLabelStyle: floatingLabelStyle ?? this.floatingLabelStyle,
    helperText: helperText ?? this.helperText,
    helperStyle: helperStyle ?? this.helperStyle,
    hintText: hintText ?? this.hintText,
    hintStyle: hintStyle ?? this.hintStyle,
    errorText: errorText ?? this.errorText,
    errorStyle: errorStyle ?? this.errorStyle,
    floatingLabelBehavior: floatingLabelBehavior ?? this.floatingLabelBehavior,
    isDense: isDense ?? this.isDense,
    contentPadding: contentPadding ?? this.contentPadding,
    prefixIcon: prefixIcon ?? this.prefixIcon,
    prefixIconColor: prefixIconColor ?? this.prefixIconColor,
    suffixIcon: suffixIcon ?? this.suffixIcon,
    suffixIconColor: suffixIconColor ?? this.suffixIconColor,
    counterText: counterText ?? this.counterText,
    filled: filled ?? this.filled,
    fillColor: fillColor ?? this.fillColor,
    hoverColor: hoverColor ?? this.hoverColor,
    errorBorder: errorBorder ?? this.errorBorder,
    focusedBorder: focusedBorder ?? this.focusedBorder,
    focusedErrorBorder: focusedErrorBorder ?? this.focusedErrorBorder,
    disabledBorder: disabledBorder ?? this.disabledBorder,
    enabledBorder: enabledBorder ?? this.enabledBorder,
    border: border ?? this.border,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is InputDecoration &&
      other.labelText == labelText &&
      other.labelStyle == labelStyle &&
      other.floatingLabelStyle == floatingLabelStyle &&
      other.helperText == helperText &&
      other.helperStyle == helperStyle &&
      other.hintText == hintText &&
      other.hintStyle == hintStyle &&
      other.errorText == errorText &&
      other.errorStyle == errorStyle &&
      other.floatingLabelBehavior == floatingLabelBehavior &&
      other.isDense == isDense &&
      other.contentPadding == contentPadding &&
      other.prefixIcon == prefixIcon &&
      other.prefixIconColor == prefixIconColor &&
      other.suffixIcon == suffixIcon &&
      other.suffixIconColor == suffixIconColor &&
      other.counterText == counterText &&
      other.filled == filled &&
      other.fillColor == fillColor &&
      other.hoverColor == hoverColor &&
      other.errorBorder == errorBorder &&
      other.focusedBorder == focusedBorder &&
      other.focusedErrorBorder == focusedErrorBorder &&
      other.disabledBorder == disabledBorder &&
      other.enabledBorder == enabledBorder &&
      other.border == border &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hashAll([
    labelText,
    labelStyle,
    floatingLabelStyle,
    helperText,
    helperStyle,
    hintText,
    hintStyle,
    errorText,
    errorStyle,
    floatingLabelBehavior,
    isDense,
    contentPadding,
    prefixIcon,
    prefixIconColor,
    suffixIcon,
    suffixIconColor,
    counterText,
    filled,
    fillColor,
    hoverColor,
    errorBorder,
    focusedBorder,
    focusedErrorBorder,
    disabledBorder,
    enabledBorder,
    border,
    enabled,
  ]);
}

/// A decoration resolved for a state, as Flutter's `InputDecorator` paints
/// it (Material 3): for the renderers that draw the field themselves.
@immutable
class ResolvedInputDecoration {
  const ResolvedInputDecoration._({
    required this.border,
    required this.fillColor,
    required this.hoverColor,
    required this.labelStyle,
    required this.floatingLabelStyle,
    required this.hintStyle,
    required this.helperStyle,
    required this.errorStyle,
    required this.prefixIconColor,
    required this.suffixIconColor,
    required this.inputStyle,
    required this.cursorColor,
  });

  /// Resolves [decoration] (its theme defaults applied) of a field of
  /// [theme] in [states] (`hovered`, `focused`, `error`, `disabled`), its
  /// text in [style] (`TextField.style`).
  factory ResolvedInputDecoration.resolve(
    ThemeData theme,
    InputDecoration decoration,
    Set<WidgetState> states, {
    TextStyle? style,
  }) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final disabled = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused);
    final hovered = states.contains(WidgetState.hovered);
    final error = states.contains(WidgetState.error);
    final filled = decoration.filled ?? false;
    final bodyLarge = textTheme.bodyLarge;
    final bodySmall = textTheme.bodySmall;

    // The Material 3 defaults (`_InputDecoratorDefaultsM3`).
    Color stateColor(Color rest, {Color? focus, Color? hover}) {
      if (disabled) {
        return colors.onSurface.withValues(alpha: 0.38);
      }
      if (error) {
        if (focus != null && focused) {
          return colors.error;
        }
        if (hovered) {
          return colors.onErrorContainer;
        }
        return colors.error;
      }
      if (focus != null && focused) {
        return focus;
      }
      if (hover != null && hovered) {
        return hover;
      }
      return rest;
    }

    BorderSide defaultSide({required bool outline}) {
      if (disabled) {
        return BorderSide(
          color: colors.onSurface.withValues(alpha: outline ? 0.12 : 0.38),
        );
      }
      if (error) {
        if (focused) {
          return BorderSide(width: 2, color: colors.error);
        }
        return BorderSide(
          color: hovered ? colors.onErrorContainer : colors.error,
        );
      }
      if (focused) {
        return BorderSide(width: 2, color: colors.primary);
      }
      if (hovered) {
        return BorderSide(color: colors.onSurface);
      }
      return BorderSide(
        color: outline ? colors.outline : colors.onSurfaceVariant,
      );
    }

    final defaultLabelColor = stateColor(
      colors.onSurfaceVariant,
      focus: colors.primary,
      hover: colors.onSurfaceVariant,
    );
    final labelStyle = bodyLarge
        .merge(style)
        .merge(TextStyle(color: defaultLabelColor))
        .merge(decoration.labelStyle)
        .copyWith(height: 1);
    var floatingDefault = TextStyle(color: defaultLabelColor);
    final errorColor = decoration.errorStyle?.color;
    if (error && errorColor != null) {
      floatingDefault = floatingDefault.copyWith(color: errorColor);
    }
    final floatingLabelStyle = bodyLarge
        .merge(style)
        .merge(
          floatingDefault.merge(
            decoration.floatingLabelStyle ?? decoration.labelStyle,
          ),
        )
        .merge(decoration.floatingLabelStyle)
        .copyWith(height: 1);
    final hintStyle = bodyLarge
        .merge(style)
        .merge(
          TextStyle(
            color: disabled
                ? colors.onSurface.withValues(alpha: 0.38)
                : colors.onSurfaceVariant,
          ),
        )
        .merge(decoration.hintStyle);
    final helperStyle = bodySmall
        .copyWith(
          color: disabled
              ? colors.onSurface.withValues(alpha: 0.38)
              : colors.onSurfaceVariant,
        )
        .merge(decoration.helperStyle);
    final errorStyle = bodySmall
        .copyWith(color: colors.error)
        .merge(decoration.errorStyle);
    final iconButtonColor = theme.iconButtonTheme.style?.foregroundColor
        ?.resolve(states);
    final prefixIconColor =
        decoration.prefixIconColor ??
        iconButtonColor ??
        (disabled
            ? colors.onSurface.withValues(alpha: 0.38)
            : colors.onSurfaceVariant);
    final suffixIconColor =
        decoration.suffixIconColor ??
        iconButtonColor ??
        (disabled
            ? colors.onSurface.withValues(alpha: 0.38)
            : error
            ? (hovered ? colors.onErrorContainer : colors.error)
            : colors.onSurfaceVariant);

    // The border of the state, else the default border with the side of
    // the state.
    final stateBorder = disabled
        ? (error ? decoration.errorBorder : decoration.disabledBorder)
        : focused
        ? (error ? decoration.focusedErrorBorder : decoration.focusedBorder)
        : (error ? decoration.errorBorder : decoration.enabledBorder);
    final InputBorder border;
    if (stateBorder != null) {
      border = stateBorder;
    } else {
      final base = decoration.border ?? const UnderlineInputBorder();
      border = base.borderSide == BorderSide.none
          ? base
          : base.copyWith(borderSide: defaultSide(outline: !filled));
    }

    final fillColor = !filled
        ? const Color(0x00000000)
        : decoration.fillColor ??
              (disabled
                  ? colors.onSurface.withValues(alpha: 0.04)
                  : colors.surfaceContainerHighest);
    final hoverColor = !filled || disabled
        ? const Color(0x00000000)
        : decoration.hoverColor ??
              (theme.brightness == Brightness.dark
                  ? const Color(0x0AFFFFFF)
                  : const Color(0x0A000000));
    final inputStyle = bodyLarge
        .copyWith(
          color: disabled
              ? colors.onSurface.withValues(alpha: 0.38)
              : colors.onSurface,
        )
        .merge(style);
    return ResolvedInputDecoration._(
      border: border,
      fillColor: fillColor,
      hoverColor: hoverColor,
      labelStyle: labelStyle,
      floatingLabelStyle: floatingLabelStyle,
      hintStyle: hintStyle,
      helperStyle: helperStyle,
      errorStyle: errorStyle,
      prefixIconColor: prefixIconColor,
      suffixIconColor: suffixIconColor,
      inputStyle: inputStyle,
      cursorColor: error ? colors.error : colors.primary,
    );
  }

  /// The border, its side resolved.
  final InputBorder border;

  /// The fill (transparent when not filled).
  final Color fillColor;

  /// The fill under the mouse, over [fillColor] (transparent when not
  /// filled or disabled).
  final Color hoverColor;

  /// The label in the empty field (its line height 1).
  final TextStyle labelStyle;

  /// The floating label, before its 0.75 scale (its line height 1).
  final TextStyle floatingLabelStyle;

  /// The hint.
  final TextStyle hintStyle;

  /// The helper text.
  final TextStyle helperStyle;

  /// The error text.
  final TextStyle errorStyle;

  /// The color of the prefix icon.
  final Color prefixIconColor;

  /// The color of the suffix icon.
  final Color suffixIconColor;

  /// The text of the field.
  final TextStyle inputStyle;

  /// The cursor.
  final Color cursorColor;
}

/// The geometry of a text field, as Flutter's `InputDecorator` lays it out
/// (Material 3, left to right): for the renderers that draw the field
/// themselves.
@immutable
class InputDecoratorLayout {
  const InputDecoratorLayout._({
    required this.containerHeight,
    required this.inputTop,
    required this.inputStart,
    required this.inputEnd,
    required this.labelStart,
    required this.floatingLabelStart,
    required this.floatingLabelTop,
    required this.supportingStart,
    required this.supportingEnd,
    required this.trailingEnd,
  });

  /// The scale of a floating label.
  static const floatingLabelScale = 0.75;

  /// The width and height of an icon box (prefix, suffix).
  static const iconBoxSize = 48.0;

  /// The gap between an icon box and the text.
  static const iconGap = 4.0;

  /// The gap between the field and its helper line.
  static const supportingTop = 4.0;

  /// Lays out a field of [decoration] (its theme defaults applied) whose
  /// text is [inputHeight] high, its label [labelFontSize] (the inline
  /// label style) and [labelHeight] high (the floating label before its
  /// scale), its border side [borderWidth] wide. [trailingWidth] is that of
  /// a control at the end of the text, in the padding of the field (the
  /// arrow of a dropdown, 24), 0 for none. [prefixIconWidth] and
  /// [suffixIconWidth]: the boxes of the icons of the decoration, 48 (the
  /// arrow of a dropdown menu: 56, a 48 button in a 4 padding).
  factory InputDecoratorLayout.of(
    InputDecoration decoration, {
    required double inputHeight,
    required double labelFontSize,
    required double labelHeight,
    double borderWidth = 1,
    double trailingWidth = 0,
    double prefixIconWidth = iconBoxSize,
    double suffixIconWidth = iconBoxSize,
  }) {
    final border = decoration.border ?? const UnderlineInputBorder();
    final dense = decoration.isDense ?? false;
    final filled = decoration.filled ?? false;
    final hasLabel = decoration.labelText != null;
    final outline = border.isOutline;
    final EdgeInsets padding;
    final double floatingLabelHeight;
    if (!outline) {
      floatingLabelHeight = 4 + floatingLabelScale * labelFontSize;
      padding =
          decoration.contentPadding ??
          (filled
              ? (dense
                    ? const EdgeInsets.fromLTRB(12, 4, 12, 4)
                    : const EdgeInsets.fromLTRB(12, 8, 12, 8))
              : (dense
                    ? const EdgeInsets.fromLTRB(0, 4, 0, 4)
                    : const EdgeInsets.fromLTRB(0, 8, 0, 8)));
    } else {
      floatingLabelHeight = 0;
      padding =
          decoration.contentPadding ??
          (dense
              ? const EdgeInsets.fromLTRB(12, 16, 12, 8)
              : const EdgeInsets.fromLTRB(12, 20, 12, 12));
    }
    final inputGap = switch (border) {
      OutlineInputBorder(:final gapPadding) => gapPadding,
      _ => outline || filled ? 4.0 : 0.0,
    };
    final topHeight = hasLabel ? floatingLabelHeight : 0.0;
    final iconHeight = [
      if (decoration.prefixIcon != null) prefixIconWidth,
      if (decoration.suffixIcon != null) suffixIconWidth,
      0.0,
    ].reduce((a, b) => a > b ? a : b);
    final contentHeight = [
      iconHeight,
      topHeight + padding.top + inputHeight + padding.bottom,
    ].reduce((a, b) => a > b ? a : b);
    final minHeight = dense ? inputHeight : 48.0;
    final containerHeight = contentHeight > minHeight
        ? contentHeight
        : minHeight;
    final double inputTop;
    if (outline) {
      inputTop = (containerHeight - inputHeight) / 2;
    } else {
      final adjustment = minHeight > contentHeight
          ? (minHeight - contentHeight) / 2
          : 0.0;
      inputTop = padding.top + topHeight + adjustment;
    }
    final inputStart = decoration.prefixIcon != null
        ? prefixIconWidth + iconGap
        : padding.left + inputGap;
    // Flutter's dropdown: its arrow at the padding of the field, the text
    // a gap before it.
    final inputEnd = trailingWidth > 0
        ? padding.right + trailingWidth + iconGap
        : decoration.suffixIcon != null
        ? suffixIconWidth + iconGap
        : padding.right + inputGap;
    final floatingLabelStart = outline && decoration.prefixIcon != null
        ? inputStart - prefixIconWidth + padding.left
        : inputStart;
    final floatingLabelTop = outline
        ? -labelHeight * floatingLabelScale / 2 + borderWidth / 2
        : padding.top;
    return InputDecoratorLayout._(
      containerHeight: containerHeight,
      inputTop: inputTop,
      inputStart: inputStart,
      inputEnd: inputEnd,
      labelStart: inputStart,
      floatingLabelStart: floatingLabelStart,
      floatingLabelTop: floatingLabelTop,
      supportingStart: padding.left + inputGap,
      supportingEnd: padding.right + inputGap,
      trailingEnd: padding.right,
    );
  }

  /// The height of the field, its helper line apart.
  final double containerHeight;

  /// The top of the text.
  final double inputTop;

  /// The space before the text.
  final double inputStart;

  /// The space after the text.
  final double inputEnd;

  /// The left of the label in the empty field (it is vertically centered).
  final double labelStart;

  /// The left of the floating label.
  final double floatingLabelStart;

  /// The top of the floating label (scaled).
  final double floatingLabelTop;

  /// The space before the helper text.
  final double supportingStart;

  /// The space after the counter.
  final double supportingEnd;

  /// The space after the trailing control (the arrow of a dropdown), which
  /// is vertically centered in the field.
  final double trailingEnd;
}
