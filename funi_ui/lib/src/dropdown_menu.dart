import 'foundation.dart';
import 'framework.dart';
import 'geometry.dart';
import 'input_decoration.dart';
import 'painting.dart';
import 'primitives.dart';
import 'text_input.dart';

/// A Material 3 dropdown menu, as Flutter's `DropdownMenu`: a field (an
/// outline border by default) showing the label of the picked entry, its
/// arrow; a tap opens the menu of [dropdownMenuEntries] under it. Its
/// width is that of its widest entry (and of its label), unless [width]
/// or [expandedInsets] is given.
///
/// The picked entry is kept by the field: [initialSelection] is shown at
/// first (and when it changes), [onSelected] tells each pick, [controller]
/// holds the text (clear it to empty the field).
///
/// On a desktop the text of the field can be typed, as Flutter's: the
/// first entry containing it is highlighted ([enableSearch]), with
/// [enableFilter] the menu keeps only the entries containing it; the
/// arrows move in the menu (the label of the row in the field), Enter
/// picks the highlighted entry. [requestFocusOnTap] false or [selectOnly]
/// make the field a button.
///
/// In Flutter it is Flutter's. In html, on a desktop (a fine pointer, a
/// browser with popovers), the field is an `<input>` (a combobox) and a
/// press opens Material 3's menu (surfaceContainer, elevation 3, its
/// entries with their icons and [DropdownMenuEntry.labelWidget],
/// [menuHeight] high at most); as a button, a transparent `<select>` over
/// the field keeps the focus, the value and the keys (the arrows move in
/// the menu, a letter goes to the next entry starting with it). On a phone
/// or a tablet (a coarse pointer) or in a browser without popovers the
/// menu is the list of the browser (its picker: the labels only), the text
/// cannot be typed.
class DropdownMenu<T> extends StatelessWidget {
  /// Creates a dropdown menu.
  const DropdownMenu({
    super.key,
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
    this.initialSelection,
    this.onSelected,
    this.requestFocusOnTap,
    this.selectOnly = false,
    this.enableFilter = false,
    this.enableSearch = true,
    this.expandedInsets,
    required this.dropdownMenuEntries,
  });

  /// Whether the user can pick an entry.
  final bool enabled;

  /// The width of the field; that of its widest entry by default.
  final double? width;

  /// The maximum height of the menu (Flutter).
  final double? menuHeight;

  /// The icon at the start of the field.
  final Widget? leadingIcon;

  /// The icon at the end of the field, a down arrow by default.
  final Widget? trailingIcon;

  /// Whether the field shows [trailingIcon].
  final bool showTrailingIcon;

  /// The label of the field (a [Text] in html).
  final Widget? label;

  /// Shown in the empty field.
  final String? hintText;

  /// Shown under the field.
  final String? helperText;

  /// Shown under the field, in the error color, the border too.
  final String? errorText;

  /// The icon at the end of the field while the menu is open, an up arrow
  /// by default (Flutter).
  final Widget? selectedTrailingIcon;

  /// The style of the text of the field, the theme's `bodyLarge` by
  /// default.
  final TextStyle? textStyle;

  /// The defaults of the decoration of the field: an outline border by
  /// default, not the text fields' of the theme.
  final InputDecorationThemeData? inputDecorationTheme;

  /// The text of the field: the label of the picked entry.
  final TextEditingController? controller;

  /// The value of the entry shown at first (and when it changes).
  final T? initialSelection;

  /// Called with the value of the entry the user picks.
  final ValueChanged<T?>? onSelected;

  /// Whether a tap focuses the field, its text then typed to search or
  /// filter the entries; by default on a desktop, not on a phone (html: a
  /// coarse pointer).
  final bool? requestFocusOnTap;

  /// Whether the field only selects, its text not editable.
  final bool selectOnly;

  /// Whether the text typed filters the menu: only the entries whose label
  /// contains it (case ignored) stay. False by default, as Flutter's.
  final bool enableFilter;

  /// Whether the text typed highlights the first entry whose label
  /// contains it (case ignored). True by default, as Flutter's.
  final bool enableSearch;

  /// When given, the field takes the width of its parent, these insets
  /// apart (their left and right only).
  final EdgeInsets? expandedInsets;

  /// The entries of the menu.
  final List<DropdownMenuEntry<T>> dropdownMenuEntries;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    return RawDropdownMenu(
      entries: dropdownMenuEntries,
      initialSelection: initialSelection,
      onSelected: onSelected == null
          ? null
          : (value) => onSelected(value as T?),
      enabled: enabled,
      width: width,
      menuHeight: menuHeight,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      showTrailingIcon: showTrailingIcon,
      label: label,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      selectedTrailingIcon: selectedTrailingIcon,
      textStyle: textStyle,
      inputDecorationTheme: inputDecorationTheme,
      controller: controller,
      requestFocusOnTap: requestFocusOnTap,
      selectOnly: selectOnly,
      enableFilter: enableFilter,
      enableSearch: enableSearch,
      expandedInsets: expandedInsets,
    );
  }
}
