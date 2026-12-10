part of 'primitives.dart';

/// A Material text field, as a Flutter `TextField`: a line of text (or
/// several, [maxLines]) in an [InputDecoration] (label, hint, helper,
/// error, icons, border).
///
/// Its text is that of [controller] (a field without one keeps its own):
/// the renderers keep the native field and the controller in step.
class TextField extends PrimitiveWidget {
  /// Creates a text field.
  const TextField({
    super.key,
    this.controller,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.textAlign = TextAlign.start,
    this.autofocus = false,
    this.obscureText = false,
    this.autocorrect = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.enabled,
    this.readOnly = false,
    this.autofillHints = const <String>[],
  }) : assert(maxLines == null || maxLines > 0),
       assert(minLines == null || minLines > 0),
       assert(
         maxLines == null || minLines == null || maxLines >= minLines,
         "minLines can't be greater than maxLines",
       ),
       assert(!obscureText || maxLines == 1);

  /// The text of the field; null, the field keeps its own.
  final TextEditingController? controller;

  /// The label, hint, helper, error, icons and border; null for none (a
  /// bare text).
  final InputDecoration? decoration;

  /// The kind of text, for the keyboard: [TextInputType.text], or
  /// [TextInputType.multiline] for a field of several lines.
  final TextInputType? keyboardType;

  /// The action key of the keyboard.
  final TextInputAction? textInputAction;

  /// The capital letters the keyboard proposes.
  final TextCapitalization textCapitalization;

  /// The style of the text, over the theme's `bodyLarge`.
  final TextStyle? style;

  /// The alignment of the text.
  final TextAlign textAlign;

  /// Whether the field takes the focus when it is first built.
  final bool autofocus;

  /// Whether the text is hidden (a password).
  final bool obscureText;

  /// Whether the keyboard corrects the text.
  final bool autocorrect;

  /// The lines shown, the field scrolls past them; null: as many as the
  /// text has (from [minLines]).
  final int? maxLines;

  /// The lines shown at least, the field growing up to [maxLines].
  final int? minLines;

  /// The most characters; the field shows a `count/maxLength` counter.
  final int? maxLength;

  /// Called with the text after each change by the user.
  final ValueChanged<String>? onChanged;

  /// Called when the user is done (the action key, Enter).
  final VoidCallback? onEditingComplete;

  /// Called with the text when the user is done (the action key, Enter).
  final ValueChanged<String>? onSubmitted;

  /// Whether the field takes input; null: that of [decoration].
  final bool? enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// The kinds of values the platform may fill in ([AutofillHints]).
  final Iterable<String> autofillHints;

  /// Whether the field takes input.
  bool get isEnabled => enabled ?? decoration?.enabled ?? true;

  /// The kind of text of the field.
  TextInputType get effectiveKeyboardType =>
      keyboardType ??
      (maxLines == 1 ? TextInputType.text : TextInputType.multiline);
}

/// A Material checkbox, as a Flutter `Checkbox`: an 18x18 box in a 48x48
/// tap target.
class Checkbox extends PrimitiveWidget {
  /// Creates a checkbox.
  const Checkbox({
    super.key,
    required this.value,
    this.tristate = false,
    required this.onChanged,
    this.activeColor,
    this.fillColor,
    this.checkColor,
    this.side,
    this.shape,
    this.semanticLabel,
  }) : assert(tristate || value != null);

  /// Checked, unchecked, or null (a dash) when [tristate].
  final bool? value;

  /// Whether null is a value (after checked, a tap gives null).
  final bool tristate;

  /// Called with the new value on a tap; null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// The fill of a checked box.
  final Color? activeColor;

  /// The fill of the box, by state (`selected` when checked).
  final WidgetStateProperty<Color?>? fillColor;

  /// The check mark.
  final Color? checkColor;

  /// The border of an unchecked box.
  final BorderSide? side;

  /// The shape of the box (2 rounded corners by default).
  final RoundedRectangleBorder? shape;

  /// What a screen reader says of the checkbox (its `aria-label` on the
  /// web), as Flutter's `Checkbox.semanticLabel`: the box alone has no
  /// text.
  final String? semanticLabel;

  /// Whether a tap changes the value.
  bool get enabled => onChanged != null;

  /// The value after a tap.
  bool? get nextValue => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };
}

/// A Material switch, as a Flutter `Switch`: a 52x32 track and its thumb,
/// in a 60x48 tap target.
class Switch extends PrimitiveWidget {
  /// Creates a switch.
  const Switch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeThumbColor,
    this.activeTrackColor,
    this.inactiveThumbColor,
    this.inactiveTrackColor,
    this.thumbColor,
    this.trackColor,
    this.trackOutlineColor,
  });

  /// On or off.
  final bool value;

  /// Called with the new value on a tap; null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// The thumb when on.
  final Color? activeThumbColor;

  /// The track when on.
  final Color? activeTrackColor;

  /// The thumb when off.
  final Color? inactiveThumbColor;

  /// The track when off.
  final Color? inactiveTrackColor;

  /// The thumb, by state (`selected` when on).
  final WidgetStateProperty<Color?>? thumbColor;

  /// The track, by state.
  final WidgetStateProperty<Color?>? trackColor;

  /// The outline of the track, by state.
  final WidgetStateProperty<Color?>? trackOutlineColor;

  /// Whether a tap changes the value.
  bool get enabled => onChanged != null;
}

/// The colors of a [Checkbox] in [states] (`selected`, `hovered`,
/// `focused`, `pressed`, `disabled`), as Flutter resolves them: the
/// checkbox's own, then the theme's, then Material 3's.
({Color fill, Color check, BorderSide side, Color? overlay})
resolveCheckboxColors(
  Checkbox checkbox,
  ThemeData theme,
  Set<WidgetState> states,
) {
  final colors = theme.colorScheme;
  final checkboxTheme = theme.checkboxTheme;
  final disabled = states.contains(WidgetState.disabled);
  final selected = states.contains(WidgetState.selected);
  final pressed = states.contains(WidgetState.pressed);
  final hovered = states.contains(WidgetState.hovered);
  final focused = states.contains(WidgetState.focused);
  const transparent = Color(0x00000000);
  final Color defaultFill;
  final Color defaultCheck;
  final BorderSide defaultSide;
  if (disabled) {
    defaultFill = selected
        ? colors.onSurface.withValues(alpha: 0.38)
        : transparent;
    defaultCheck = selected ? colors.surface : transparent;
    defaultSide = selected
        ? const BorderSide(width: 2, color: transparent)
        : BorderSide(width: 2, color: colors.onSurface.withValues(alpha: 0.38));
  } else {
    defaultFill = selected ? colors.primary : transparent;
    defaultCheck = selected ? colors.onPrimary : transparent;
    defaultSide = selected
        ? const BorderSide(width: 0, color: transparent)
        : BorderSide(
            width: 2,
            color: pressed || hovered || focused
                ? colors.onSurface
                : colors.onSurfaceVariant,
          );
  }
  final fill =
      checkbox.fillColor?.resolve(states) ??
      (selected && !disabled ? checkbox.activeColor : null) ??
      checkboxTheme.fillColor?.resolve(states) ??
      defaultFill;
  final check =
      (selected ? checkbox.checkColor : null) ??
      checkboxTheme.checkColor?.resolve(states) ??
      defaultCheck;
  // Flutter: the side of the checkbox or of the theme, for an unchecked
  // box (a checked one is its fill).
  final side = selected
      ? defaultSide
      : checkbox.side ?? checkboxTheme.side ?? defaultSide;
  Color? overlay;
  if (!disabled) {
    if (selected) {
      overlay = pressed
          ? colors.onSurface.withValues(alpha: 0.1)
          : hovered
          ? colors.primary.withValues(alpha: 0.08)
          : focused
          ? colors.primary.withValues(alpha: 0.1)
          : null;
    } else {
      overlay = pressed
          ? colors.primary.withValues(alpha: 0.1)
          : hovered
          ? colors.onSurface.withValues(alpha: 0.08)
          : focused
          ? colors.onSurface.withValues(alpha: 0.1)
          : null;
    }
    overlay = checkboxTheme.overlayColor?.resolve(states) ?? overlay;
  }
  return (fill: fill, check: check, side: side, overlay: overlay);
}

/// The colors of a [Switch] in [states], as Flutter resolves them: the
/// switch's own, then the theme's, then Material 3's.
({Color thumb, Color track, Color trackOutline, Color? overlay})
resolveSwitchColors(Switch widget, ThemeData theme, Set<WidgetState> states) {
  final colors = theme.colorScheme;
  final switchTheme = theme.switchTheme;
  final disabled = states.contains(WidgetState.disabled);
  final selected = states.contains(WidgetState.selected);
  final active =
      states.contains(WidgetState.pressed) ||
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused);
  const transparent = Color(0x00000000);
  final Color defaultThumb;
  final Color defaultTrack;
  final Color defaultOutline;
  if (disabled) {
    defaultThumb = selected
        ? colors.surface
        : colors.onSurface.withValues(alpha: 0.38);
    defaultTrack = selected
        ? colors.onSurface.withValues(alpha: 0.12)
        : colors.surfaceContainerHighest.withValues(alpha: 0.12);
    defaultOutline = selected
        ? transparent
        : colors.onSurface.withValues(alpha: 0.12);
  } else {
    defaultThumb = selected
        ? (active ? colors.primaryContainer : colors.onPrimary)
        : (active ? colors.onSurfaceVariant : colors.outline);
    defaultTrack = selected ? colors.primary : colors.surfaceContainerHighest;
    defaultOutline = selected ? transparent : colors.outline;
  }
  final thumb =
      widget.thumbColor?.resolve(states) ??
      (disabled
          ? null
          : selected
          ? widget.activeThumbColor
          : widget.inactiveThumbColor) ??
      switchTheme.thumbColor?.resolve(states) ??
      defaultThumb;
  final track =
      widget.trackColor?.resolve(states) ??
      (disabled
          ? null
          : selected
          ? widget.activeTrackColor
          : widget.inactiveTrackColor) ??
      switchTheme.trackColor?.resolve(states) ??
      defaultTrack;
  final trackOutline =
      widget.trackOutlineColor?.resolve(states) ??
      switchTheme.trackOutlineColor?.resolve(states) ??
      defaultOutline;
  Color? overlay;
  if (!disabled) {
    final base = selected ? colors.primary : colors.onSurface;
    overlay = states.contains(WidgetState.pressed)
        ? base.withValues(alpha: 0.1)
        : states.contains(WidgetState.hovered)
        ? base.withValues(alpha: 0.08)
        : states.contains(WidgetState.focused)
        ? base.withValues(alpha: 0.1)
        : null;
    overlay = switchTheme.overlayColor?.resolve(states) ?? overlay;
  }
  return (
    thumb: thumb,
    track: track,
    trackOutline: trackOutline,
    overlay: overlay,
  );
}
