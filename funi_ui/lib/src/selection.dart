part of 'primitives.dart';

// ---------------------------------------------------------------------------
// The controls of a form, text fields apart: the autofill group, the radio
// buttons, the list tiles with a control, the chips, the dropdown field.

/// Groups the text fields the platform fills in together (a name, an
/// email, an address: their [TextField.autofillHints]), as a Flutter
/// `AutofillGroup`. In html it is the `<form>` of its fields: what a
/// browser needs to propose a saved address for all of them at once.
class AutofillGroup extends PrimitiveWidget {
  /// Creates an autofill group.
  const AutofillGroup({
    super.key,
    required this.child,
    this.onDisposeAction = AutofillContextAction.commit,
  });

  /// The fields.
  final Widget child;

  /// What becomes of the values when the group leaves the tree.
  final AutofillContextAction onDisposeAction;
}

/// A group of [Radio] buttons (or [RadioListTile]s), one of them selected,
/// as a Flutter `RadioGroup`: [groupValue] is the value of the selected
/// one, [onChanged] is called when the user picks another.
///
/// A radio belongs to the nearest group above it, whatever its type
/// (Flutter looks for the nearest group of its own type).
class RadioGroup<T> extends StatelessWidget {
  /// Creates a radio group.
  const RadioGroup({
    super.key,
    this.groupValue,
    required this.onChanged,
    required this.child,
  });

  /// The value of the selected radio; null, none is.
  final T? groupValue;

  /// Called with the value of the radio the user picks (null when a
  /// toggleable radio is unselected).
  final ValueChanged<T?> onChanged;

  /// The radios, anywhere below.
  final Widget child;

  /// Picks [value] (the value of one of its radios, or null): for the
  /// renderers.
  void select(Object? value) => onChanged(value as T?);

  @override
  Widget build(BuildContext context) =>
      RadioGroupScope(groupValue: groupValue, onChanged: select, child: child);
}

/// The [RadioGroup] of the radios below it: for the renderers.
class RadioGroupScope extends InheritedWidget {
  /// Creates the scope of a group.
  const RadioGroupScope({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required super.child,
  });

  /// The value of the selected radio.
  final Object? groupValue;

  /// Picks a value.
  final ValueChanged<Object?> onChanged;

  /// The group around [context], null without one.
  static RadioGroupScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RadioGroupScope>();

  @override
  bool updateShouldNotify(RadioGroupScope oldWidget) =>
      groupValue != oldWidget.groupValue;
}

/// A Material radio button, as a Flutter `Radio`: a circle and its dot, in
/// a 48x48 tap target. It is selected when its [value] is the `groupValue`
/// of the [RadioGroup] above it, which a tap tells.
class Radio<T> extends PrimitiveWidget {
  /// Creates a radio button.
  const Radio({
    super.key,
    required this.value,
    this.toggleable = false,
    this.activeColor,
    this.fillColor,
    this.autofocus = false,
    this.enabled,
  });

  /// The value of this radio.
  final T value;

  /// Whether a tap on the selected radio unselects it (the group gets
  /// null).
  final bool toggleable;

  /// The circle and the dot of the selected radio.
  final Color? activeColor;

  /// The circle and the dot, by state (`selected`, `disabled`...).
  final WidgetStateProperty<Color?>? fillColor;

  /// Whether the radio takes the focus when it is first built.
  final bool autofocus;

  /// Whether a tap picks it; null: it does in a group.
  final bool? enabled;
}

/// The colors of a [Radio] in [states] (`selected`, `hovered`, `focused`,
/// `pressed`, `disabled`), as Flutter resolves them: the radio's own, then
/// Material 3's.
({Color fill, Color? overlay}) resolveRadioColors(
  Color? activeColor,
  WidgetStateProperty<Color?>? fillColor,
  ThemeData theme,
  Set<WidgetState> states,
) {
  final colors = theme.colorScheme;
  final disabled = states.contains(WidgetState.disabled);
  final selected = states.contains(WidgetState.selected);
  final pressed = states.contains(WidgetState.pressed);
  final hovered = states.contains(WidgetState.hovered);
  final focused = states.contains(WidgetState.focused);
  final Color defaultFill;
  if (disabled) {
    defaultFill = colors.onSurface.withValues(alpha: 0.38);
  } else if (selected) {
    defaultFill = colors.primary;
  } else {
    defaultFill = pressed || hovered || focused
        ? colors.onSurface
        : colors.onSurfaceVariant;
  }
  final own =
      fillColor?.resolve(states) ??
      (selected && !disabled ? activeColor : null);
  Color? overlay;
  if (!disabled) {
    if (pressed) {
      // Flutter: the radio's own color, as a reaction.
      overlay =
          own?.withValues(alpha: 0x1f / 0xff) ??
          (selected ? colors.onSurface : colors.primary).withValues(alpha: 0.1);
    } else if (hovered) {
      overlay = (selected ? colors.primary : colors.onSurface).withValues(
        alpha: 0.08,
      );
    } else if (focused) {
      overlay = (selected ? colors.primary : colors.onSurface).withValues(
        alpha: 0.1,
      );
    }
  }
  return (fill: own ?? defaultFill, overlay: overlay);
}

/// Where the control of a list tile is (a [CheckboxListTile], a
/// [RadioListTile], a [SwitchListTile]), as Flutter's
/// `ListTileControlAffinity`.
enum ListTileControlAffinity {
  /// Before the title, the secondary widget after.
  leading,

  /// After the title, the secondary widget before.
  trailing,

  /// Where the platform puts it: after for a checkbox and a switch, before
  /// for a radio.
  platform,
}

/// A [ListTile] with a control, the whole tile toggling it: a
/// [CheckboxListTile], a [RadioListTile] or a [SwitchListTile].
sealed class ToggleListTile extends PrimitiveWidget {
  const ToggleListTile({
    super.key,
    this.title,
    this.subtitle,
    this.secondary,
    this.isThreeLine,
    this.dense,
    this.selected = false,
    this.controlAffinity,
    this.contentPadding,
    this.activeColor,
    this.tileColor,
    this.selectedTileColor,
    this.shape,
  });

  /// The main line.
  final Widget? title;

  /// The line under it.
  final Widget? subtitle;

  /// The widget on the other side of the control (an icon).
  final Widget? secondary;

  /// Whether the tile is as high as three lines of text.
  final bool? isThreeLine;

  /// Whether the tile is dense (smaller text, less height).
  final bool? dense;

  /// Whether the texts and the icons take the active color.
  final bool selected;

  /// The side of the control; null: the platform's.
  final ListTileControlAffinity? controlAffinity;

  /// The padding of the tile.
  final EdgeInsets? contentPadding;

  /// The color of the control when on.
  final Color? activeColor;

  /// The background of the tile.
  final Color? tileColor;

  /// The background of the tile when [selected].
  final Color? selectedTileColor;

  /// The shape of the tile.
  final ShapeBorder? shape;

  /// Whether the control is before the title (the platform default: a
  /// radio is, a checkbox and a switch are not).
  bool get controlLeading => switch (controlAffinity) {
    ListTileControlAffinity.leading => true,
    ListTileControlAffinity.trailing => false,
    ListTileControlAffinity.platform || null => this is RadioListTile,
  };
}

/// A [ListTile] with a [Checkbox], as a Flutter `CheckboxListTile`: a tap
/// anywhere on the tile toggles it.
class CheckboxListTile extends ToggleListTile {
  /// Creates a checkbox list tile.
  const CheckboxListTile({
    super.key,
    required this.value,
    required this.onChanged,
    super.activeColor,
    this.fillColor,
    this.checkColor,
    super.tileColor,
    super.title,
    super.subtitle,
    super.isThreeLine,
    super.dense,
    super.secondary,
    super.selected,
    super.controlAffinity,
    super.contentPadding,
    this.tristate = false,
    this.checkboxShape,
    super.selectedTileColor,
    this.side,
    this.enabled,
    super.shape,
  }) : assert(tristate || value != null);

  /// Checked, unchecked, or null (a dash) when [tristate].
  final bool? value;

  /// Called with the new value on a tap; null disables the tile.
  final ValueChanged<bool?>? onChanged;

  /// The fill of the box, by state.
  final WidgetStateProperty<Color?>? fillColor;

  /// The check mark.
  final Color? checkColor;

  /// Whether null is a value.
  final bool tristate;

  /// The shape of the box.
  final RoundedRectangleBorder? checkboxShape;

  /// The border of an unchecked box.
  final BorderSide? side;

  /// Whether the tile takes taps; null: when [onChanged] is not null.
  final bool? enabled;

  /// Whether a tap toggles the checkbox.
  bool get isEnabled => (enabled ?? true) && onChanged != null;

  /// The checkbox of the tile.
  Checkbox get checkbox => Checkbox(
    value: value,
    tristate: tristate,
    onChanged: isEnabled ? onChanged : null,
    activeColor: activeColor,
    fillColor: fillColor,
    checkColor: checkColor,
    side: side,
    shape: checkboxShape,
  );
}

/// A [ListTile] with a [Switch], as a Flutter `SwitchListTile`: a tap
/// anywhere on the tile toggles it.
class SwitchListTile extends ToggleListTile {
  /// Creates a switch list tile.
  const SwitchListTile({
    super.key,
    required this.value,
    required this.onChanged,
    super.activeColor,
    this.activeTrackColor,
    this.inactiveThumbColor,
    this.inactiveTrackColor,
    super.tileColor,
    super.title,
    super.subtitle,
    super.isThreeLine,
    super.dense,
    super.contentPadding,
    super.secondary,
    super.selected,
    super.controlAffinity,
    super.shape,
    super.selectedTileColor,
  });

  /// On or off.
  final bool value;

  /// Called with the new value on a tap; null disables the tile.
  final ValueChanged<bool>? onChanged;

  /// The track when on.
  final Color? activeTrackColor;

  /// The thumb when off.
  final Color? inactiveThumbColor;

  /// The track when off.
  final Color? inactiveTrackColor;

  /// Whether a tap toggles the switch.
  bool get isEnabled => onChanged != null;

  /// The switch of the tile.
  Switch get switchWidget => Switch(
    value: value,
    onChanged: onChanged,
    activeThumbColor: activeColor,
    activeTrackColor: activeTrackColor,
    inactiveThumbColor: inactiveThumbColor,
    inactiveTrackColor: inactiveTrackColor,
  );
}

/// A [ListTile] with a [Radio], as a Flutter `RadioListTile`: a tap
/// anywhere on the tile picks its [value] in the [RadioGroup] above it.
class RadioListTile<T> extends ToggleListTile {
  /// Creates a radio list tile.
  const RadioListTile({
    super.key,
    required this.value,
    this.toggleable = false,
    super.activeColor,
    this.fillColor,
    super.title,
    super.subtitle,
    super.isThreeLine,
    super.dense,
    super.secondary,
    super.selected,
    super.controlAffinity,
    super.contentPadding,
    super.shape,
    super.tileColor,
    super.selectedTileColor,
    this.enabled,
  });

  /// The value of this radio.
  final T value;

  /// Whether a tap on the selected tile unselects it.
  final bool toggleable;

  /// The circle and the dot, by state.
  final WidgetStateProperty<Color?>? fillColor;

  /// Whether the tile takes taps; null: it does in a group.
  final bool? enabled;
}

/// A chip the user selects, as Flutter's selectable chips: a [FilterChip]
/// (several of a set) or a [ChoiceChip] (one of a set). A rounded box 38
/// high in the middle of its tap target (48 high, 48 wide at least), a
/// check mark before its label when selected.
sealed class SelectableChip extends PrimitiveWidget {
  const SelectableChip({
    super.key,
    required this.label,
    this.labelStyle,
    required this.selected,
    required this.onSelected,
    this.selectedColor,
    this.backgroundColor,
    this.disabledColor,
    this.checkmarkColor,
    this.showCheckmark,
    this.side,
    this.shape,
  });

  /// The label (a [Text]).
  final Widget label;

  /// The style of the label, over the theme's `labelLarge`.
  final TextStyle? labelStyle;

  /// Whether the chip is selected.
  final bool selected;

  /// Called with the new selection on a tap; null disables the chip.
  final ValueChanged<bool>? onSelected;

  /// The background of the selected chip.
  final Color? selectedColor;

  /// The background of the unselected chip.
  final Color? backgroundColor;

  /// The background of the disabled chip.
  final Color? disabledColor;

  /// The check mark.
  final Color? checkmarkColor;

  /// Whether the selected chip shows a check mark; null: it does.
  final bool? showCheckmark;

  /// The border.
  final BorderSide? side;

  /// The shape (8 rounded corners by default).
  final ShapeBorder? shape;

  /// Whether a tap changes the selection.
  bool get isEnabled => onSelected != null;
}

/// A Material filter chip, as a Flutter `FilterChip`: one of the options
/// of a set, several of them selected (the meals of a day, the tags of a
/// search).
class FilterChip extends SelectableChip {
  /// Creates a filter chip.
  const FilterChip({
    super.key,
    required super.label,
    super.labelStyle,
    super.selected = false,
    required super.onSelected,
    super.selectedColor,
    super.backgroundColor,
    super.disabledColor,
    super.checkmarkColor,
    super.showCheckmark,
    super.side,
    super.shape,
  });
}

/// A Material choice chip, as a Flutter `ChoiceChip`: one of the options
/// of a set, a single one selected (a size, a day).
class ChoiceChip extends SelectableChip {
  /// Creates a choice chip.
  const ChoiceChip({
    super.key,
    required super.label,
    super.labelStyle,
    required super.selected,
    super.onSelected,
    super.selectedColor,
    super.backgroundColor,
    super.disabledColor,
    super.checkmarkColor,
    super.showCheckmark,
    super.side,
    super.shape,
  });
}

/// The look of a [SelectableChip], as Flutter resolves it: the chip's own,
/// then Material 3's (a flat chip).
({
  Color? background,
  BorderSide side,
  ShapeBorder shape,
  TextStyle labelStyle,
  Color checkmarkColor,
  bool showCheckmark,
})
resolveChipStyle(SelectableChip chip, ThemeData theme) {
  final colors = theme.colorScheme;
  final enabled = chip.isEnabled;
  final selected = chip.selected;
  final Color? background;
  if (!enabled) {
    background =
        chip.disabledColor ??
        (selected ? colors.onSurface.withValues(alpha: 0.12) : null);
  } else if (selected) {
    background = chip.selectedColor ?? colors.secondaryContainer;
  } else {
    background = chip.backgroundColor;
  }
  final side =
      chip.side ??
      (selected
          ? const BorderSide(color: Color(0x00000000))
          : BorderSide(
              color: enabled
                  ? colors.outlineVariant
                  : colors.onSurface.withValues(alpha: 0.12),
            ));
  final content = enabled
      ? (selected ? colors.onSecondaryContainer : colors.onSurfaceVariant)
      : colors.onSurface;
  return (
    background: background,
    side: side,
    shape:
        chip.shape ??
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
    labelStyle: theme.textTheme.labelLarge
        .copyWith(color: content)
        .merge(chip.labelStyle),
    checkmarkColor:
        chip.checkmarkColor ??
        (enabled
            ? (selected ? colors.onSecondaryContainer : colors.primary)
            : colors.onSurface),
    showCheckmark: chip.showCheckmark ?? true,
  );
}

/// An item of a dropdown ([DropdownButtonFormField.items]), as a Flutter
/// `DropdownMenuItem`: a [value] and the widget showing it (a [Text]).
///
/// In html the menu shows its [child] (the list of the browser, on a phone:
/// its text, that of its [child] or its [value]); the selected one is shown
/// in the field as its [child].
@immutable
class DropdownMenuItem<T> {
  /// Creates an item.
  const DropdownMenuItem({
    this.onTap,
    this.value,
    this.enabled = true,
    required this.child,
  });

  /// Called when the user picks the item.
  final VoidCallback? onTap;

  /// The value of the item.
  final T? value;

  /// Whether the user can pick the item.
  final bool enabled;

  /// The widget of the item.
  final Widget child;
}

/// The field of a [DropdownButtonFormField]: the selected item (or the
/// hint) in an [InputDecoration], a tap opens the list of [items]. For the
/// renderers (app code builds a [DropdownButtonFormField]).
class RawDropdownField extends PrimitiveWidget {
  /// Creates the field of a dropdown.
  const RawDropdownField({
    super.key,
    required this.items,
    this.value,
    this.hint,
    this.disabledHint,
    required this.onChanged,
    this.decoration = const InputDecoration(),
    this.style,
    this.icon,
    this.iconDisabledColor,
    this.iconEnabledColor,
    this.iconSize = 24,
    this.isExpanded = false,
    this.autofocus = false,
  });

  /// The items of the list; null or empty disables the field.
  final List<DropdownMenuItem<Object?>>? items;

  /// The value of the selected item; null (or the value of no item), none
  /// is.
  final Object? value;

  /// Shown when no item is selected.
  final Widget? hint;

  /// Shown when no item is selected and the field is disabled.
  final Widget? disabledHint;

  /// Called with the value of the item the user picks; null disables the
  /// field.
  final ValueChanged<Object?>? onChanged;

  /// The label, helper, error, icons and border.
  final InputDecoration decoration;

  /// The style of the selected item; the theme's `titleMedium` by default.
  final TextStyle? style;

  /// The icon of the field (a down arrow by default).
  final Widget? icon;

  /// The color of the icon of a disabled field.
  final Color? iconDisabledColor;

  /// The color of the icon.
  final Color? iconEnabledColor;

  /// The size of the icon.
  final double iconSize;

  /// Whether the selected item takes the width of the field (a long one
  /// is cut, not overflowing).
  final bool isExpanded;

  /// Whether the field takes the focus when it is first built.
  final bool autofocus;

  /// Whether the user can pick an item.
  bool get isEnabled => onChanged != null && (items?.isNotEmpty ?? false);

  /// The selected item, null when none is.
  DropdownMenuItem<Object?>? get selectedItem {
    for (final item in items ?? const <DropdownMenuItem<Object?>>[]) {
      if (item.value == value) {
        return item;
      }
    }
    return null;
  }

  /// What the field shows without a selected item: the hint, that of the
  /// disabled field, or the hint text of the decoration.
  Widget? get effectiveHint {
    final decorationHint = decoration.hintText;
    final enabledHint =
        hint ?? (decorationHint == null ? null : Text(decorationHint));
    return isEnabled ? enabledHint : disabledHint ?? enabledHint;
  }
}

/// An entry of a `DropdownMenu`, as Flutter's `DropdownMenuEntry`: a
/// [value], the [label] the field shows once it is picked, and how the
/// menu shows it.
///
/// In html the menu shows its icons and its [labelWidget]; the list of the
/// browser (on a phone) only its [label].
@immutable
class DropdownMenuEntry<T> {
  /// Creates an entry.
  const DropdownMenuEntry({
    required this.value,
    required this.label,
    this.labelWidget,
    this.leadingIcon,
    this.trailingIcon,
    this.enabled = true,
  });

  /// The value of the entry.
  final T value;

  /// The text of the entry, in the field once it is picked.
  final String label;

  /// The widget of the entry in the menu, its [label] by default.
  final Widget? labelWidget;

  /// The icon before the label in the menu.
  final Widget? leadingIcon;

  /// The icon after the label in the menu.
  final Widget? trailingIcon;

  /// Whether the user can pick the entry.
  final bool enabled;
}

/// The field of a `DropdownMenu`: a text field showing the label of the
/// picked entry, its arrow, the menu of [entries] under it. For the
/// renderers (app code builds a `DropdownMenu`).
class RawDropdownMenu extends PrimitiveWidget {
  /// Creates the field of a dropdown menu.
  const RawDropdownMenu({
    super.key,
    required this.entries,
    this.initialSelection,
    this.onSelected,
    this.enabled = true,
    this.width,
    this.menuHeight,
    this.leadingIcon,
    this.trailingIcon,
    this.showTrailingIcon = true,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.selectedTrailingIcon,
    this.textStyle,
    this.inputDecorationTheme,
    this.controller,
    this.requestFocusOnTap,
    this.selectOnly = false,
    this.enableFilter = false,
    this.enableSearch = true,
    this.expandedInsets,
  });

  /// The entries of the menu.
  final List<DropdownMenuEntry<Object?>> entries;

  /// The value of the entry shown at first (and when it changes).
  final Object? initialSelection;

  /// Called with the value of the entry the user picks.
  final ValueChanged<Object?>? onSelected;

  /// Whether the user can pick an entry.
  final bool enabled;

  /// The width of the field; that of its widest entry by default.
  final double? width;

  /// The maximum height of the menu.
  final double? menuHeight;

  /// The icon at the start of the field.
  final Widget? leadingIcon;

  /// The icon at the end of the field, a down arrow by default.
  final Widget? trailingIcon;

  /// Whether the field shows [trailingIcon].
  final bool showTrailingIcon;

  /// The label of the field.
  final Widget? label;

  /// Shown in the empty field.
  final String? hintText;

  /// Shown under the field.
  final String? helperText;

  /// Shown under the field, in the error color, the border too.
  final String? errorText;

  /// The icon at the end of the field while the menu is open, an up arrow
  /// by default.
  final Widget? selectedTrailingIcon;

  /// The style of the text of the field, the theme's `bodyLarge` by
  /// default.
  final TextStyle? textStyle;

  /// The defaults of the decoration of the field: an outline border by
  /// default (not the theme's).
  final InputDecorationThemeData? inputDecorationTheme;

  /// The text of the field: the label of the picked entry.
  final TextEditingController? controller;

  /// Whether a tap focuses the field (its text can be edited to search
  /// the entries); Flutter's default: on a desktop, not on a phone.
  final bool? requestFocusOnTap;

  /// Whether the field only selects (its text cannot be edited).
  final bool selectOnly;

  /// Whether the text typed filters the menu: only the entries whose label
  /// contains it (case ignored) stay.
  final bool enableFilter;

  /// Whether the text typed highlights the first entry whose label
  /// contains it (case ignored).
  final bool enableSearch;

  /// When given, the field takes the width of its parent, these insets
  /// apart (their left and right only).
  final EdgeInsets? expandedInsets;

  /// The index of the entry whose value is [initialSelection], -1 when
  /// none.
  int get initialIndex {
    for (var i = 0; i < entries.length; i++) {
      if (entries[i].value == initialSelection) {
        return i;
      }
    }
    return -1;
  }

  /// The index of the first entry labeled [text], -1 when none.
  int indexOfLabel(String text) {
    for (var i = 0; i < entries.length; i++) {
      if (entries[i].label == text) {
        return i;
      }
    }
    return -1;
  }
}
