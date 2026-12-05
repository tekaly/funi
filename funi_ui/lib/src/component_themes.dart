import 'package:meta/meta.dart';

import 'button_style.dart';
import 'decoration.dart';
import 'geometry.dart';
import 'painting.dart';
import 'widget_state.dart';

/// The defaults of the app bars of a theme, as a Flutter `AppBarThemeData`
/// (`ThemeData.appBarTheme`); an `AppBar`'s own values win.
@immutable
class AppBarThemeData {
  /// Creates an app bar theme.
  const AppBarThemeData({
    this.backgroundColor,
    this.foregroundColor,
    this.centerTitle,
    this.titleTextStyle,
    this.toolbarHeight,
    this.elevation,
    this.scrolledUnderElevation,
  });

  /// The background (Material 3: the surface).
  final Color? backgroundColor;

  /// The title and the icons (Material 3: on the surface).
  final Color? foregroundColor;

  /// Whether the title is centered (Material 3: no).
  final bool? centerTitle;

  /// The style of the title (Material 3: `titleLarge`).
  final TextStyle? titleTextStyle;

  /// The height (56).
  final double? toolbarHeight;

  /// The elevation (Material 3: 0).
  final double? elevation;

  /// The elevation when a list scrolls under the bar (Material 3: 3, and
  /// the bar takes `surfaceContainer`). Flutter only: the jaspr bar keeps
  /// its look.
  final double? scrolledUnderElevation;

  @override
  bool operator ==(Object other) =>
      other is AppBarThemeData &&
      other.backgroundColor == backgroundColor &&
      other.foregroundColor == foregroundColor &&
      other.centerTitle == centerTitle &&
      other.titleTextStyle == titleTextStyle &&
      other.toolbarHeight == toolbarHeight &&
      other.elevation == elevation &&
      other.scrolledUnderElevation == scrolledUnderElevation;

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    foregroundColor,
    centerTitle,
    titleTextStyle,
    toolbarHeight,
    elevation,
    scrolledUnderElevation,
  );
}

/// The defaults of the cards of a theme, as a Flutter `CardThemeData`
/// (`ThemeData.cardTheme`); a `Card`'s own values win.
@immutable
class CardThemeData {
  /// Creates a card theme.
  const CardThemeData({this.color, this.elevation, this.margin, this.shape});

  /// The background (Material 3: `surfaceContainerLow`).
  final Color? color;

  /// The elevation (1).
  final double? elevation;

  /// The space around (4).
  final EdgeInsets? margin;

  /// The corners and the border (radius 12, no border).
  final ShapeBorder? shape;

  @override
  bool operator ==(Object other) =>
      other is CardThemeData &&
      other.color == color &&
      other.elevation == elevation &&
      other.margin == margin &&
      other.shape == shape;

  @override
  int get hashCode => Object.hash(color, elevation, margin, shape);
}

/// The defaults of the list tiles of a theme, as a Flutter
/// `ListTileThemeData` (`ThemeData.listTileTheme`); a `ListTile`'s own
/// values win.
@immutable
class ListTileThemeData {
  /// Creates a list tile theme.
  const ListTileThemeData({
    this.iconColor,
    this.textColor,
    this.selectedColor,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.contentPadding,
    this.minVerticalPadding,
    this.tileColor,
    this.selectedTileColor,
  });

  /// The icons (Material 3: `onSurfaceVariant`).
  final Color? iconColor;

  /// The texts (Material 3: `onSurface`, `onSurfaceVariant` for the
  /// subtitle).
  final Color? textColor;

  /// The texts and icons of a selected tile (Material 3: `primary`).
  final Color? selectedColor;

  /// The style of the title (Material 3: `bodyLarge`).
  final TextStyle? titleTextStyle;

  /// The style of the subtitle (Material 3: `bodyMedium`).
  final TextStyle? subtitleTextStyle;

  /// The space around the content (16 on the left, 24 on the right).
  final EdgeInsets? contentPadding;

  /// The space above and below the texts (8).
  final double? minVerticalPadding;

  /// The background of a tile not selected.
  final Color? tileColor;

  /// The background of a selected tile.
  final Color? selectedTileColor;

  @override
  bool operator ==(Object other) =>
      other is ListTileThemeData &&
      other.iconColor == iconColor &&
      other.textColor == textColor &&
      other.selectedColor == selectedColor &&
      other.titleTextStyle == titleTextStyle &&
      other.subtitleTextStyle == subtitleTextStyle &&
      other.contentPadding == contentPadding &&
      other.minVerticalPadding == minVerticalPadding &&
      other.tileColor == tileColor &&
      other.selectedTileColor == selectedTileColor;

  @override
  int get hashCode => Object.hash(
    iconColor,
    textColor,
    selectedColor,
    titleTextStyle,
    subtitleTextStyle,
    contentPadding,
    minVerticalPadding,
    tileColor,
    selectedTileColor,
  );
}

/// The defaults of the dividers of a theme, as a Flutter `DividerThemeData`
/// (`ThemeData.dividerTheme`); a `Divider`'s own values win.
@immutable
class DividerThemeData {
  /// Creates a divider theme.
  const DividerThemeData({this.color, this.thickness, this.space});

  /// The line (Material 3: `outlineVariant`).
  final Color? color;

  /// The thickness of the line (1).
  final double? thickness;

  /// The height of a divider, its line in the middle (16).
  final double? space;

  @override
  bool operator ==(Object other) =>
      other is DividerThemeData &&
      other.color == color &&
      other.thickness == thickness &&
      other.space == space;

  @override
  int get hashCode => Object.hash(color, thickness, space);
}

/// The defaults of the floating action buttons of a theme, as a Flutter
/// `FloatingActionButtonThemeData` (`ThemeData.floatingActionButtonTheme`);
/// a button's own values win.
@immutable
class FloatingActionButtonThemeData {
  /// Creates a floating action button theme.
  const FloatingActionButtonThemeData({
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.shape,
  });

  /// The background (Material 3: `primaryContainer`).
  final Color? backgroundColor;

  /// The icon (Material 3: `onPrimaryContainer`).
  final Color? foregroundColor;

  /// The elevation (6).
  final double? elevation;

  /// The corners (radius 16).
  final ShapeBorder? shape;

  @override
  bool operator ==(Object other) =>
      other is FloatingActionButtonThemeData &&
      other.backgroundColor == backgroundColor &&
      other.foregroundColor == foregroundColor &&
      other.elevation == elevation &&
      other.shape == shape;

  @override
  int get hashCode =>
      Object.hash(backgroundColor, foregroundColor, elevation, shape);
}

/// The style of the filled buttons of a theme, as a Flutter
/// `FilledButtonThemeData` (`ThemeData.filledButtonTheme`): a button's own
/// style wins, field by field.
@immutable
class FilledButtonThemeData {
  /// Creates a filled button theme.
  const FilledButtonThemeData({this.style});

  /// The style, over the Material 3 defaults.
  final ButtonStyle? style;

  @override
  bool operator ==(Object other) =>
      other is FilledButtonThemeData && other.style == style;

  @override
  int get hashCode => style.hashCode;
}

/// The style of the elevated buttons of a theme, as a Flutter
/// `ElevatedButtonThemeData` (`ThemeData.elevatedButtonTheme`).
@immutable
class ElevatedButtonThemeData {
  /// Creates an elevated button theme.
  const ElevatedButtonThemeData({this.style});

  /// The style, over the Material 3 defaults.
  final ButtonStyle? style;

  @override
  bool operator ==(Object other) =>
      other is ElevatedButtonThemeData && other.style == style;

  @override
  int get hashCode => style.hashCode;
}

/// The style of the outlined buttons of a theme, as a Flutter
/// `OutlinedButtonThemeData` (`ThemeData.outlinedButtonTheme`).
@immutable
class OutlinedButtonThemeData {
  /// Creates an outlined button theme.
  const OutlinedButtonThemeData({this.style});

  /// The style, over the Material 3 defaults.
  final ButtonStyle? style;

  @override
  bool operator ==(Object other) =>
      other is OutlinedButtonThemeData && other.style == style;

  @override
  int get hashCode => style.hashCode;
}

/// The style of the text buttons of a theme, as a Flutter
/// `TextButtonThemeData` (`ThemeData.textButtonTheme`).
@immutable
class TextButtonThemeData {
  /// Creates a text button theme.
  const TextButtonThemeData({this.style});

  /// The style, over the Material 3 defaults.
  final ButtonStyle? style;

  @override
  bool operator ==(Object other) =>
      other is TextButtonThemeData && other.style == style;

  @override
  int get hashCode => style.hashCode;
}

/// The style of the icon buttons of a theme, as a Flutter
/// `IconButtonThemeData` (`ThemeData.iconButtonTheme`).
@immutable
class IconButtonThemeData {
  /// Creates an icon button theme.
  const IconButtonThemeData({this.style});

  /// The style, over the Material 3 defaults.
  final ButtonStyle? style;

  @override
  bool operator ==(Object other) =>
      other is IconButtonThemeData && other.style == style;

  @override
  int get hashCode => style.hashCode;
}

/// The colors and shape of the checkboxes of a theme, as a Flutter
/// `CheckboxThemeData` (`ThemeData.checkboxTheme`).
@immutable
class CheckboxThemeData {
  /// Creates a checkbox theme.
  const CheckboxThemeData({
    this.fillColor,
    this.checkColor,
    this.overlayColor,
    this.side,
    this.shape,
  });

  /// The fill of the box, by state (`selected` when checked).
  final WidgetStateProperty<Color?>? fillColor;

  /// The check mark, by state.
  final WidgetStateProperty<Color?>? checkColor;

  /// The circle around the box under the mouse, focused or pressed.
  final WidgetStateProperty<Color?>? overlayColor;

  /// The border of an unchecked box.
  final BorderSide? side;

  /// The shape of the box.
  final RoundedRectangleBorder? shape;

  @override
  bool operator ==(Object other) =>
      other is CheckboxThemeData &&
      other.fillColor == fillColor &&
      other.checkColor == checkColor &&
      other.overlayColor == overlayColor &&
      other.side == side &&
      other.shape == shape;

  @override
  int get hashCode =>
      Object.hash(fillColor, checkColor, overlayColor, side, shape);
}

/// The colors of the switches of a theme, as a Flutter `SwitchThemeData`
/// (`ThemeData.switchTheme`).
@immutable
class SwitchThemeData {
  /// Creates a switch theme.
  const SwitchThemeData({
    this.thumbColor,
    this.trackColor,
    this.trackOutlineColor,
    this.overlayColor,
  });

  /// The thumb, by state (`selected` when on).
  final WidgetStateProperty<Color?>? thumbColor;

  /// The track, by state.
  final WidgetStateProperty<Color?>? trackColor;

  /// The outline of the track, by state.
  final WidgetStateProperty<Color?>? trackOutlineColor;

  /// The circle around the thumb under the mouse, focused or pressed.
  final WidgetStateProperty<Color?>? overlayColor;

  @override
  bool operator ==(Object other) =>
      other is SwitchThemeData &&
      other.thumbColor == thumbColor &&
      other.trackColor == trackColor &&
      other.trackOutlineColor == trackOutlineColor &&
      other.overlayColor == overlayColor;

  @override
  int get hashCode =>
      Object.hash(thumbColor, trackColor, trackOutlineColor, overlayColor);
}
