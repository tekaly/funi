/// A Flutter-like ui api in pure Dart: write the app once against it, run
/// it with Flutter (funi_ui_flutter, all platforms, the Flutter tools) or
/// jaspr (funi_ui_jaspr, html in the browser).
///
/// The widgets layer, as Flutter's `widgets.dart`: the framework (Widget,
/// StatelessWidget, StatefulWidget, State, InheritedWidget), layout and
/// content (Text, Row, Column, Container, Image, Icon, ListView...),
/// painting values, MediaQuery, Localizations, the router. The Material
/// widgets and the theme are in `funi_ui_material.dart`, which exports this
/// library too, as Flutter's `material.dart`: a Flutter counter app compiles
/// against funi by changing its import to
/// `package:funi_ui/funi_ui_material.dart`.
library;

export 'src/animation.dart' show Cubic, Curve, Curves;
export 'src/decoration.dart';
export 'src/focus.dart' show FocusNode;
export 'src/form.dart';
export 'src/foundation.dart'
    show
        ChangeNotifier,
        FlutterError,
        Key,
        Listenable,
        SynchronousFuture,
        ValueKey,
        ValueListenable,
        ValueChanged,
        ValueNotifier,
        VoidCallback;
export 'src/framework.dart'
    show
        BuildContext,
        GlobalKey,
        IndexedWidgetBuilder,
        InheritedWidget,
        NullableIndexedWidgetBuilder,
        State,
        StatefulWidget,
        StatelessWidget,
        Widget;
export 'src/funi_ui.dart';
export 'src/geometry.dart';
export 'src/gestures.dart';
export 'src/icons.dart' show IconData, IconThemeData;
export 'src/keyboard.dart' show ShortcutActivator, SingleActivator;
export 'src/localizations.dart'
    hide
        GlobalMaterialLocalizations,
        isGlobalLocalizationsDelegate,
        localeOfLanguageTag;
export 'src/media_query.dart';
export 'src/painting.dart';
export 'src/primitives.dart'
    hide
        AppBar,
        ButtonStyleButton,
        Card,
        Checkbox,
        CheckboxListTile,
        ChoiceChip,
        CircularProgressIndicator,
        Divider,
        DocumentHead,
        DropDoneDetails,
        DropEventDetails,
        DropTarget,
        DropdownMenuItem,
        ElevatedButton,
        FilledButton,
        FilterChip,
        FloatingActionButton,
        FollowLink,
        IconButton,
        IconButtonVariant,
        InkWell,
        Link,
        LinkTarget,
        LinkWidgetBuilder,
        ListTile,
        ListTileControlAffinity,
        Material,
        MaterialApp,
        OutlinedButton,
        Radio,
        RadioGroupScope,
        RadioListTile,
        RawDropdownField,
        ResponsiveGrid,
        ResponsiveRow,
        ResponsiveRowChild,
        Scaffold,
        SelectableChip,
        Switch,
        SwitchListTile,
        TextButton,
        TextField,
        ToggleListTile,
        VectorShape,
        resolveCheckboxColors,
        resolveChipStyle,
        resolveRadioColors,
        resolveSwitchColors,
        responsiveGridColumns,
        responsiveRowRuns;
export 'src/rendering.dart'
    show
        FrameCallback,
        FuniRenderObjectContext,
        RenderBox,
        RenderObject,
        WidgetsBinding;
export 'src/router.dart';
export 'src/scrollable.dart';
export 'src/text_input.dart';
export 'src/text_span.dart';
export 'src/widget_state.dart';
export 'src/widgets.dart';
