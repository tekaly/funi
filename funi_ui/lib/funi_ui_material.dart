/// The Material layer of funi, as Flutter's `material.dart`: MaterialApp,
/// Scaffold, AppBar, FloatingActionButton, Material, InkWell, Card,
/// ListTile, Divider, the buttons (TextButton, ElevatedButton,
/// FilledButton, OutlinedButton, IconButton, ButtonStyle), the theme (Theme, ThemeData, ColorScheme, TextTheme,
/// ThemeExtension, ThemeMode), Colors, Icons and the Material
/// localizations; it exports the widgets layer (`funi_ui.dart`) too.
library;

export 'funi_ui.dart';
export 'src/button_style.dart' show ButtonStyle, IconAlignment;
export 'src/component_themes.dart';
export 'src/date.dart';
export 'src/dropdown_form_field.dart';
export 'src/dropdown_menu.dart';
export 'src/icons.dart' show Icons;
export 'src/input_decoration.dart'
    hide InputDecoratorLayout, ResolvedInputDecoration;
export 'src/localizations.dart' show GlobalMaterialLocalizations;
export 'src/material_localizations.dart';
export 'src/pickers.dart'
    show TimePickerEntryMode, showDatePicker, showTimePicker;
export 'src/primitives.dart'
    show
        AppBar,
        ButtonStyleButton,
        Card,
        Checkbox,
        CheckboxListTile,
        ChoiceChip,
        CircularProgressIndicator,
        Divider,
        DropdownMenuEntry,
        DropdownMenuItem,
        ElevatedButton,
        FilledButton,
        FilterChip,
        FloatingActionButton,
        IconButton,
        IconButtonVariant,
        InkWell,
        ListTile,
        ListTileControlAffinity,
        Material,
        MaterialApp,
        OutlinedButton,
        Radio,
        RadioListTile,
        Scaffold,
        SelectableChip,
        Switch,
        SwitchListTile,
        TextButton,
        TextField,
        ToggleListTile;
export 'src/text_form_field.dart';
export 'src/theme.dart';
export 'src/time.dart';
