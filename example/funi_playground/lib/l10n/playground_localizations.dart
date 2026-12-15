import 'dart:async';

import 'package:funi_ui/funi_ui_material.dart';
import 'package:intl/intl.dart' as intl;

import 'playground_localizations_en.dart';
import 'playground_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of PlaygroundLocalizations
/// returned by `PlaygroundLocalizations.of(context)`.
///
/// Applications need to include `PlaygroundLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/playground_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: PlaygroundLocalizations.localizationsDelegates,
///   supportedLocales: PlaygroundLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the PlaygroundLocalizations.supportedLocales
/// property.
abstract class PlaygroundLocalizations {
  PlaygroundLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static PlaygroundLocalizations of(BuildContext context) {
    return Localizations.of<PlaygroundLocalizations>(
      context,
      PlaygroundLocalizations,
    )!;
  }

  static const LocalizationsDelegate<PlaygroundLocalizations> delegate =
      _PlaygroundLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// The title of the app.
  ///
  /// In en, this message translates to:
  /// **'funi playground'**
  String get appTitle;

  /// A tab: the widget gallery.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get tabWidgets;

  /// A tab: the color scheme.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get tabColors;

  /// A tab: the text styles.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get tabTypography;

  /// A tab: the theme and the language.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// The back button of a widget page.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// The title of the home card.
  ///
  /// In en, this message translates to:
  /// **'One app, two renderers'**
  String get homeTitle;

  /// The text of the home card.
  ///
  /// In en, this message translates to:
  /// **'Written once against funi_ui, a Flutter-like api in pure Dart: Flutter draws it on every platform, jaspr renders it as html.'**
  String get homeText;

  /// The renderer of the app (Flutter, jaspr).
  ///
  /// In en, this message translates to:
  /// **'Rendered by {renderer}'**
  String homeRenderer(String renderer);

  /// The theme preset and its brightness.
  ///
  /// In en, this message translates to:
  /// **'Theme: {preset}, {mode}'**
  String homeTheme(String preset, String mode);

  /// A group of widgets.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get groupBasics;

  /// A group of widgets.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get groupLayout;

  /// A group of widgets.
  ///
  /// In en, this message translates to:
  /// **'Scrolling'**
  String get groupScrolling;

  /// A group of widgets.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get groupMaterial;

  /// A group of widgets.
  ///
  /// In en, this message translates to:
  /// **'State and context'**
  String get groupState;

  /// What the Text page shows.
  ///
  /// In en, this message translates to:
  /// **'Styles, alignment, overflow, rich text with a link.'**
  String get demoText;

  /// What the Icon page shows.
  ///
  /// In en, this message translates to:
  /// **'The Material icons of funi, their sizes and colors.'**
  String get demoIcon;

  /// What the Image page shows.
  ///
  /// In en, this message translates to:
  /// **'An asset of the package, the fits, a network image.'**
  String get demoImage;

  /// What the flex page shows.
  ///
  /// In en, this message translates to:
  /// **'Row and Column alignments, Flexible, Expanded, Spacer.'**
  String get demoFlex;

  /// What the box page shows.
  ///
  /// In en, this message translates to:
  /// **'Center, SizedBox, Padding, IntrinsicHeight.'**
  String get demoBox;

  /// What the Container page shows.
  ///
  /// In en, this message translates to:
  /// **'Colors, borders, corners, shadows, gradients, constraints.'**
  String get demoContainer;

  /// What the Wrap page shows.
  ///
  /// In en, this message translates to:
  /// **'Children flowing on several runs.'**
  String get demoWrap;

  /// What the scroll view page shows.
  ///
  /// In en, this message translates to:
  /// **'A box whose content scrolls.'**
  String get demoScroll;

  /// What the ListView page shows.
  ///
  /// In en, this message translates to:
  /// **'A list built on demand, and a fixed one.'**
  String get demoList;

  /// What the Scaffold page shows.
  ///
  /// In en, this message translates to:
  /// **'The frame of a screen: app bar, body, bottom bar, button.'**
  String get demoScaffold;

  /// What the Material page shows.
  ///
  /// In en, this message translates to:
  /// **'Material elevations, ink wells, cards.'**
  String get demoMaterial;

  /// What the ListTile page shows.
  ///
  /// In en, this message translates to:
  /// **'The rows of a list: leading, title, subtitle, trailing.'**
  String get demoListTile;

  /// What the Divider page shows.
  ///
  /// In en, this message translates to:
  /// **'Lines between contents.'**
  String get demoDivider;

  /// What the ListenableBuilder page shows.
  ///
  /// In en, this message translates to:
  /// **'A ValueNotifier and a ListenableBuilder.'**
  String get demoListenable;

  /// What the Theme page shows.
  ///
  /// In en, this message translates to:
  /// **'Theme.of, a Theme around a part, a theme extension.'**
  String get demoTheme;

  /// What the MediaQuery page shows.
  ///
  /// In en, this message translates to:
  /// **'The brightness of the platform.'**
  String get demoMediaQuery;

  /// What the Localizations page shows.
  ///
  /// In en, this message translates to:
  /// **'The locale of the app, plurals.'**
  String get demoLocalizations;

  /// A section: text styles.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get textStyles;

  /// A section: text alignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get textAlignment;

  /// A section: text overflow.
  ///
  /// In en, this message translates to:
  /// **'Overflow'**
  String get textOverflow;

  /// A section: rich text.
  ///
  /// In en, this message translates to:
  /// **'Rich text'**
  String get textRich;

  /// A sample sentence (a pangram).
  ///
  /// In en, this message translates to:
  /// **'The quick brown fox jumps over the lazy dog.'**
  String get sampleSentence;

  /// A text style.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get styleBold;

  /// A text style.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get styleItalic;

  /// A text style.
  ///
  /// In en, this message translates to:
  /// **'Underlined'**
  String get styleUnderline;

  /// A text style.
  ///
  /// In en, this message translates to:
  /// **'In the primary color'**
  String get styleColor;

  /// A text style.
  ///
  /// In en, this message translates to:
  /// **'On a background'**
  String get styleBackground;

  /// A text style.
  ///
  /// In en, this message translates to:
  /// **'Letter spacing'**
  String get styleSpacing;

  /// A text style.
  ///
  /// In en, this message translates to:
  /// **'A taller line height, on a text long enough to take two lines.'**
  String get styleHeight;

  /// A text cut by its maximum lines.
  ///
  /// In en, this message translates to:
  /// **'A long sentence that does not fit on one line, cut with an ellipsis when its lines run out, here or there.'**
  String get longSentence;

  /// Rich text, before the bold part.
  ///
  /// In en, this message translates to:
  /// **'A text with '**
  String get richBefore;

  /// Rich text, the bold part.
  ///
  /// In en, this message translates to:
  /// **'bold'**
  String get richBold;

  /// Rich text, between bold and italic.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get richMiddle;

  /// Rich text, the italic part.
  ///
  /// In en, this message translates to:
  /// **'italic'**
  String get richItalic;

  /// Rich text, before the link.
  ///
  /// In en, this message translates to:
  /// **' and a '**
  String get richAnd;

  /// Rich text, the link.
  ///
  /// In en, this message translates to:
  /// **'tappable link'**
  String get richLink;

  /// Rich text, after the link.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get richAfter;

  /// How many times the link was tapped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The link was not tapped yet} =1{The link was tapped once} other{The link was tapped {count} times}}'**
  String linkTaps(int count);

  /// A section: the icons.
  ///
  /// In en, this message translates to:
  /// **'All the icons'**
  String get iconAll;

  /// A section: icon sizes.
  ///
  /// In en, this message translates to:
  /// **'Sizes'**
  String get iconSizes;

  /// A section: icon colors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get iconColors;

  /// A section: an asset image.
  ///
  /// In en, this message translates to:
  /// **'An asset'**
  String get imageAsset;

  /// A section: how an image fits its box.
  ///
  /// In en, this message translates to:
  /// **'Fits'**
  String get imageFit;

  /// A section: an image in a ClipRRect.
  ///
  /// In en, this message translates to:
  /// **'Rounded corners'**
  String get imageClip;

  /// A section: an image from the network.
  ///
  /// In en, this message translates to:
  /// **'A network image'**
  String get imageNetwork;

  /// A note under the network image.
  ///
  /// In en, this message translates to:
  /// **'A Flutter web build reads it with fetch; from a host that does not allow the page (no CORS header), it shows in an html <img> instead.'**
  String get imageNetworkNote;

  /// The description of the sample image.
  ///
  /// In en, this message translates to:
  /// **'Hills under a sun'**
  String get imageAlt;

  /// A section of the Container page.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get containerColor;

  /// A section of the Container page.
  ///
  /// In en, this message translates to:
  /// **'Borders and corners'**
  String get containerBorder;

  /// A section of the Container page.
  ///
  /// In en, this message translates to:
  /// **'Shadows'**
  String get containerShadow;

  /// A section of the Container page.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get containerGradient;

  /// A section of the Container page.
  ///
  /// In en, this message translates to:
  /// **'Margin, padding, constraints'**
  String get containerConstraints;

  /// The text of a constrained box.
  ///
  /// In en, this message translates to:
  /// **'At least 64 high, at most 220 wide.'**
  String get containerConstraintsText;

  /// A short text.
  ///
  /// In en, this message translates to:
  /// **'Short.'**
  String get intrinsicShort;

  /// A long text.
  ///
  /// In en, this message translates to:
  /// **'A longer text: both boxes take the height of the tallest one.'**
  String get intrinsicLong;

  /// A section of the Wrap page.
  ///
  /// In en, this message translates to:
  /// **'Spacing'**
  String get wrapSpacing;

  /// A section of the Wrap page.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get wrapAlignment;

  /// Words shown as chips, separated by spaces.
  ///
  /// In en, this message translates to:
  /// **'Dart Flutter jaspr html css funi widgets themes routes locales'**
  String get wrapWords;

  /// A long text in a scroll view.
  ///
  /// In en, this message translates to:
  /// **'This box is 160 high and its text is longer: it scrolls. funi has no element tree of its own: each renderer hosts the funi widgets in its native one, Flutter in its widget tree, jaspr in its component tree. The same build methods run on both. A Flutter build is the host target to develop with the Flutter tools (hot reload, DevTools, the debugger); a jaspr build is the light html one for the web.'**
  String get scrollText;

  /// The note of the lazy list.
  ///
  /// In en, this message translates to:
  /// **'{count} items, each built when it comes into view.'**
  String listBuilderText(int count);

  /// An item of the list.
  ///
  /// In en, this message translates to:
  /// **'Item {number}'**
  String listItem(int number);

  /// A section: a ListView of children.
  ///
  /// In en, this message translates to:
  /// **'A fixed list'**
  String get listFixed;

  /// A section: a ListView.builder.
  ///
  /// In en, this message translates to:
  /// **'A list built on demand'**
  String get listLazy;

  /// The text of the Scaffold page.
  ///
  /// In en, this message translates to:
  /// **'This page is a Scaffold: its app bar, its body, the bottom bar and the round button at the bottom right.'**
  String get scaffoldText;

  /// A section of the Scaffold page.
  ///
  /// In en, this message translates to:
  /// **'The frame'**
  String get scaffoldFrame;

  /// How many times the floating button was tapped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Tap the round button} =1{The button was tapped once} other{The button was tapped {count} times}}'**
  String fabTaps(int count);

  /// A section: app bars.
  ///
  /// In en, this message translates to:
  /// **'App bars'**
  String get appBars;

  /// The title of a sample app bar.
  ///
  /// In en, this message translates to:
  /// **'A title'**
  String get appBarTitle;

  /// The title of a centered app bar.
  ///
  /// In en, this message translates to:
  /// **'Centered'**
  String get appBarCentered;

  /// The floating button.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// A section of the Material page.
  ///
  /// In en, this message translates to:
  /// **'Elevation'**
  String get materialElevation;

  /// A section of the Material page.
  ///
  /// In en, this message translates to:
  /// **'Ink well'**
  String get inkWell;

  /// How many times the ink well was tapped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Tap the surface} =1{Tapped once} other{Tapped {count} times}}'**
  String inkTaps(int count);

  /// A section of the Material page.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cards;

  /// A sample card.
  ///
  /// In en, this message translates to:
  /// **'A card'**
  String get cardDefault;

  /// A sample card.
  ///
  /// In en, this message translates to:
  /// **'Elevation 4'**
  String get cardElevated;

  /// A sample card.
  ///
  /// In en, this message translates to:
  /// **'A color and square corners'**
  String get cardColored;

  /// A sample list tile.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get tileTitle;

  /// A sample list tile.
  ///
  /// In en, this message translates to:
  /// **'3 new messages'**
  String get tileSubtitle;

  /// A sample list tile.
  ///
  /// In en, this message translates to:
  /// **'Dense'**
  String get tileDense;

  /// A sample list tile.
  ///
  /// In en, this message translates to:
  /// **'Three lines'**
  String get tileThreeLine;

  /// A sample list tile.
  ///
  /// In en, this message translates to:
  /// **'A subtitle long enough to need its two lines, below the title of the tile.'**
  String get tileThreeLineSubtitle;

  /// A section of the ListTile page.
  ///
  /// In en, this message translates to:
  /// **'Tap a row to select it'**
  String get tileSelect;

  /// A sample list tile.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get tileDisabled;

  /// The child of a ListenableBuilder.
  ///
  /// In en, this message translates to:
  /// **'This text is the child: built once.'**
  String get builtOnce;

  /// A section of the ListenableBuilder page.
  ///
  /// In en, this message translates to:
  /// **'A counter'**
  String get counter;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Minus'**
  String get decrement;

  /// A button.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get increment;

  /// A section of the Theme page.
  ///
  /// In en, this message translates to:
  /// **'A Theme around a part'**
  String get themeOverride;

  /// The text below a theme override.
  ///
  /// In en, this message translates to:
  /// **'Below this Theme, the colors come from another seed.'**
  String get themeOverrideText;

  /// A section of the Theme page.
  ///
  /// In en, this message translates to:
  /// **'A theme extension'**
  String get themeExtension;

  /// The text of the theme extension section.
  ///
  /// In en, this message translates to:
  /// **'PlaygroundTokens, read with Theme.of(context).extension: the corners and the colors of the home card of the preset.'**
  String get themeExtensionText;

  /// A note of the MediaQuery page.
  ///
  /// In en, this message translates to:
  /// **'With the automatic brightness, the app follows the dark mode of the device or the browser.'**
  String get mediaQueryNote;

  /// A note of the Localizations page.
  ///
  /// In en, this message translates to:
  /// **'The language is chosen in the settings.'**
  String get localeNote;

  /// A section of the Localizations page.
  ///
  /// In en, this message translates to:
  /// **'Plurals'**
  String get plurals;

  /// A plural message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No apple} =1{One apple} other{{count} apples}}'**
  String itemCount(int count);

  /// The text of the colors tab.
  ///
  /// In en, this message translates to:
  /// **'The color scheme of the theme: {preset}, {mode}.'**
  String colorsText(String preset, String mode);

  /// The text of the typography tab.
  ///
  /// In en, this message translates to:
  /// **'The 15 styles of the text theme.'**
  String get typographyText;

  /// A sample text for the text styles.
  ///
  /// In en, this message translates to:
  /// **'Sphinx of black quartz'**
  String get typographySample;

  /// A section of the settings: the theme preset.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsPreset;

  /// A section of the settings: light or dark.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get settingsMode;

  /// A section of the settings.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// A note of the settings.
  ///
  /// In en, this message translates to:
  /// **'Your choices are kept on this device.'**
  String get settingsKept;

  /// The brightness of the platform.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get modeSystem;

  /// The light brightness.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get modeLight;

  /// The dark brightness.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get modeDark;

  /// The language of the platform.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get languageSystem;

  /// A theme preset: the Material baseline.
  ///
  /// In en, this message translates to:
  /// **'Baseline'**
  String get presetBaseline;

  /// A theme preset.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get presetForest;

  /// A theme preset.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get presetOcean;

  /// A theme preset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get presetSunset;

  /// A theme preset.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get presetGraphite;

  /// A group of widgets.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get groupInput;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'The Material 3 buttons, their icons, disabled ones, the icon buttons.'**
  String get demoButtons;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Text fields: a floating label, a hint, a helper or an error, icons, a counter, a password.'**
  String get demoTextField;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A Material 3 dropdown menu: as wide as its widest entry, a label, icons, a helper or an error. Flutter shows its own menu, html the list of the browser.'**
  String get demoDropdownMenu;

  /// A section of the dropdown menu demo.
  ///
  /// In en, this message translates to:
  /// **'A pick'**
  String get ddPickTitle;

  /// The label of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get ddCity;

  /// Nothing picked in the dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'No city picked yet'**
  String get ddNone;

  /// The city picked in the dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Picked: {city}'**
  String ddPicked(String city);

  /// A section of the dropdown menu demo.
  ///
  /// In en, this message translates to:
  /// **'A controller, a helper, an error'**
  String get ddControllerTitle;

  /// The label of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get ddSize;

  /// The helper of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'As on the label of the garment'**
  String get ddSizeHelp;

  /// The error of an empty dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Pick a size'**
  String get ddSizeError;

  /// An entry of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get ddSizeSmall;

  /// An entry of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get ddSizeMedium;

  /// An entry of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get ddSizeLarge;

  /// An entry of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get ddSizeExtraLarge;

  /// A button clearing a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get ddClear;

  /// A button checking a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get ddCheck;

  /// A section of the dropdown menu demo.
  ///
  /// In en, this message translates to:
  /// **'Type to filter'**
  String get ddFilterTitle;

  /// The hint of a dropdown menu filtered by its text.
  ///
  /// In en, this message translates to:
  /// **'Type a city'**
  String get ddFilterHint;

  /// A section of the dropdown menu demo.
  ///
  /// In en, this message translates to:
  /// **'Widths'**
  String get ddWidthsTitle;

  /// The label of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'240 wide'**
  String get ddWidthFixed;

  /// The label of a dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'The width of its parent'**
  String get ddWidthParent;

  /// The hint of a disabled dropdown menu.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get ddDisabledHint;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Checkboxes, one of three values, and switches.'**
  String get demoToggles;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A form checked as a whole: each field shows its error.'**
  String get demoForm;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Taps, double taps and long presses on any widget.'**
  String get demoGesture;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Widgets on top of each other: aligned, or placed by their edges.'**
  String get demoStack;

  /// A section of the buttons demo.
  ///
  /// In en, this message translates to:
  /// **'The kinds'**
  String get buttonKinds;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Filled'**
  String get buttonFilled;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Tonal'**
  String get buttonTonal;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Elevated'**
  String get buttonElevated;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Outlined'**
  String get buttonOutlined;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get buttonText;

  /// How many times the buttons were pressed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Press a button} =1{A button was pressed once} other{The buttons were pressed {count} times}}'**
  String buttonPresses(int count);

  /// A section of the buttons demo.
  ///
  /// In en, this message translates to:
  /// **'With an icon'**
  String get buttonIcons;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get buttonAdd;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get buttonNext;

  /// A section of the buttons demo.
  ///
  /// In en, this message translates to:
  /// **'Icon buttons'**
  String get buttonIconButtons;

  /// A section of the buttons demo.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get buttonDisabled;

  /// A section of the text field demo.
  ///
  /// In en, this message translates to:
  /// **'The borders'**
  String get fieldBorders;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Underlined'**
  String get fieldUnderline;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Filled'**
  String get fieldFilled;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Outlined'**
  String get fieldOutlined;

  /// A section of the text field demo.
  ///
  /// In en, this message translates to:
  /// **'The decoration'**
  String get fieldDecorations;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// The hint of the name field.
  ///
  /// In en, this message translates to:
  /// **'Ada Lovelace'**
  String get fieldNameHint;

  /// The helper of the name field.
  ///
  /// In en, this message translates to:
  /// **'As on your badge'**
  String get fieldNameHelper;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// The error of an invalid email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get fieldEmailInvalid;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// The tooltip of the eye button.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get fieldShow;

  /// The tooltip of the eye button.
  ///
  /// In en, this message translates to:
  /// **'Hide the password'**
  String get fieldHide;

  /// The hint of a search field.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get fieldSearch;

  /// A section of the text field demo.
  ///
  /// In en, this message translates to:
  /// **'Several lines, disabled'**
  String get fieldMore;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get fieldMessage;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get fieldDisabled;

  /// The text of a disabled field.
  ///
  /// In en, this message translates to:
  /// **'Read only text'**
  String get fieldDisabledText;

  /// A section of the toggles demo.
  ///
  /// In en, this message translates to:
  /// **'Checkboxes'**
  String get toggleCheckboxes;

  /// A checkbox label.
  ///
  /// In en, this message translates to:
  /// **'Send me the news'**
  String get toggleNews;

  /// A checkbox label.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms'**
  String get toggleTerms;

  /// A checkbox label.
  ///
  /// In en, this message translates to:
  /// **'Some of them (tristate)'**
  String get toggleSome;

  /// A section of the toggles demo.
  ///
  /// In en, this message translates to:
  /// **'Switches'**
  String get toggleSwitches;

  /// A switch label.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get toggleWifi;

  /// A switch label.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get toggleBluetooth;

  /// A section of the form demo.
  ///
  /// In en, this message translates to:
  /// **'A contact form'**
  String get formContact;

  /// The error of an empty field.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get formRequired;

  /// A checkbox label.
  ///
  /// In en, this message translates to:
  /// **'I agree to be contacted back'**
  String get formConsent;

  /// The error of the consent checkbox.
  ///
  /// In en, this message translates to:
  /// **'Please agree first'**
  String get formConsentRequired;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get formSend;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get formReset;

  /// After the form was sent.
  ///
  /// In en, this message translates to:
  /// **'Sent, thank you {name}!'**
  String formSent(String name);

  /// A section of the gesture demo.
  ///
  /// In en, this message translates to:
  /// **'A box'**
  String get gestureBox;

  /// The last gesture.
  ///
  /// In en, this message translates to:
  /// **'Tap'**
  String get gestureTap;

  /// The last gesture.
  ///
  /// In en, this message translates to:
  /// **'Double tap'**
  String get gestureDoubleTap;

  /// The last gesture.
  ///
  /// In en, this message translates to:
  /// **'Long press'**
  String get gestureLongPress;

  /// The text of the gesture box.
  ///
  /// In en, this message translates to:
  /// **'Tap, double tap or hold'**
  String get gestureHint;

  /// A section of the stack demo.
  ///
  /// In en, this message translates to:
  /// **'A badge'**
  String get stackBadge;

  /// A section of the stack demo.
  ///
  /// In en, this message translates to:
  /// **'A caption over a picture'**
  String get stackCaption;

  /// The caption of the stack demo.
  ///
  /// In en, this message translates to:
  /// **'Placed by its edges'**
  String get stackCaptionText;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A widget built from the room its parent gives, not from the window: the same card in the whole width and in a narrow box.'**
  String get demoLayoutBuilder;

  /// A section of the LayoutBuilder demo.
  ///
  /// In en, this message translates to:
  /// **'The same card, two widths'**
  String get layoutBuilderWidths;

  /// The title of the card of the LayoutBuilder demo.
  ///
  /// In en, this message translates to:
  /// **'Seed swap'**
  String get layoutBuilderCardTitle;

  /// The text of the card of the LayoutBuilder demo.
  ///
  /// In en, this message translates to:
  /// **'Every first Saturday, bring your seeds and take others home.'**
  String get layoutBuilderCardText;

  /// The width a card got, and its layout: the picture beside the text.
  ///
  /// In en, this message translates to:
  /// **'{width} px wide: side by side'**
  String layoutBuilderSideBySide(int width);

  /// The width a card got, and its layout: the picture above the text.
  ///
  /// In en, this message translates to:
  /// **'{width} px wide: the picture above the text'**
  String layoutBuilderStacked(int width);

  /// A section of the LayoutBuilder demo.
  ///
  /// In en, this message translates to:
  /// **'The constraints it gets'**
  String get layoutBuilderConstraints;

  /// The note of the constraints of the LayoutBuilder demo.
  ///
  /// In en, this message translates to:
  /// **'Resize the window: the builder runs again with the new width.'**
  String get layoutBuilderResizeNote;

  /// A section of the LayoutBuilder demo: its limits in html.
  ///
  /// In en, this message translates to:
  /// **'In html: an approximation'**
  String get layoutBuilderHtml;

  /// The limits of LayoutBuilder in html.
  ///
  /// In en, this message translates to:
  /// **'Flutter gives the exact constraints. An html page measures the box once it is laid out, then builds it again: it gives the width only (maxHeight is always infinite there). A page rendered on the server cannot use it: the server has no box to measure, it builds for an assumed 800 px window, search engines read that layout, and the page jumps when its script starts on a phone. Lay an indexed page out with ResponsiveGrid, Wrap or Expanded.'**
  String get layoutBuilderHtmlText;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A registration form as an event needs it: a contact and an address the browser fills in, dropdowns, radios, chips, tiles with a checkbox or a switch.'**
  String get demoRegistration;

  /// A section of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get regContact;

  /// Under the contact section of the registration form.
  ///
  /// In en, this message translates to:
  /// **'AutofillGroup, autofillHints: the browser or the device proposes your saved name, email, phone and address.'**
  String get regAutofillNote;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get regFirstName;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get regLastName;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get regPhone;

  /// The error of the phone field.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get regPhoneInvalid;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Organization (optional)'**
  String get regOrganization;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get regBirthday;

  /// The hint of the date of birth.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get regBirthdayHint;

  /// The error of the date of birth.
  ///
  /// In en, this message translates to:
  /// **'Use the format YYYY-MM-DD'**
  String get regBirthdayInvalid;

  /// The tooltip of the calendar button of the date of birth.
  ///
  /// In en, this message translates to:
  /// **'Pick the date'**
  String get regBirthdayPick;

  /// A section of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get regAddress;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Street and number'**
  String get regStreet;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get regPostalCode;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get regCity;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get regCountry;

  /// A country.
  ///
  /// In en, this message translates to:
  /// **'Belgium'**
  String get regCountryBe;

  /// A country.
  ///
  /// In en, this message translates to:
  /// **'Canada'**
  String get regCountryCa;

  /// A country.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get regCountryFr;

  /// A country.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get regCountryDe;

  /// A country.
  ///
  /// In en, this message translates to:
  /// **'Switzerland'**
  String get regCountryCh;

  /// A country.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get regCountryUk;

  /// A section of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Your stay'**
  String get regStay;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get regRole;

  /// The hint of the role dropdown.
  ///
  /// In en, this message translates to:
  /// **'Choose a role'**
  String get regRoleHint;

  /// A role.
  ///
  /// In en, this message translates to:
  /// **'Volunteer'**
  String get regRoleVolunteer;

  /// A role.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get regRoleArtist;

  /// A role.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get regRoleTechnician;

  /// A role.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get regRoleGuest;

  /// A question of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Days on site'**
  String get regDays;

  /// A day.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get regDayFri;

  /// A day.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get regDaySat;

  /// A day.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get regDaySun;

  /// A question of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get regMeals;

  /// A meal of a day.
  ///
  /// In en, this message translates to:
  /// **'{day} lunch'**
  String regMealLunch(String day);

  /// A meal of a day.
  ///
  /// In en, this message translates to:
  /// **'{day} dinner'**
  String regMealDinner(String day);

  /// When no day is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose your days first'**
  String get regMealsNone;

  /// A question of the registration form: the day and the time of arrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get regArrival;

  /// The label of the field of the arrival day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get regArrivalDay;

  /// The title of the date picker of the arrival day.
  ///
  /// In en, this message translates to:
  /// **'Arrival day'**
  String get regArrivalDayHelp;

  /// The tooltip of the calendar button of the arrival day.
  ///
  /// In en, this message translates to:
  /// **'Pick the day'**
  String get regArrivalDayPick;

  /// The help under the arrival day.
  ///
  /// In en, this message translates to:
  /// **'One of your days'**
  String get regArrivalDayNote;

  /// The label of the field of the arrival time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get regArrivalTime;

  /// The title of the time picker of the arrival time.
  ///
  /// In en, this message translates to:
  /// **'Arrival time'**
  String get regArrivalTimeHelp;

  /// The tooltip of the clock button of the arrival time.
  ///
  /// In en, this message translates to:
  /// **'Pick the time'**
  String get regArrivalTimePick;

  /// A question of the registration form.
  ///
  /// In en, this message translates to:
  /// **'T-shirt size'**
  String get regSize;

  /// A question of the registration form.
  ///
  /// In en, this message translates to:
  /// **'How do you come?'**
  String get regTransport;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'By car'**
  String get regTransportCar;

  /// Under the car choice.
  ///
  /// In en, this message translates to:
  /// **'Free seats can be offered to the other volunteers'**
  String get regTransportCarNote;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'By train'**
  String get regTransportTrain;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'By bike'**
  String get regTransportBike;

  /// A choice.
  ///
  /// In en, this message translates to:
  /// **'Another way'**
  String get regTransportOther;

  /// The field of the other choice.
  ///
  /// In en, this message translates to:
  /// **'Which one?'**
  String get regTransportOtherLabel;

  /// The error of a question without an answer.
  ///
  /// In en, this message translates to:
  /// **'Choose an answer'**
  String get regChoiceRequired;

  /// A question of the registration form.
  ///
  /// In en, this message translates to:
  /// **'People coming with you'**
  String get regGuests;

  /// The error of a number out of its range.
  ///
  /// In en, this message translates to:
  /// **'A number from {min} to {max}'**
  String regGuestsRange(int min, int max);

  /// A section of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Food and health'**
  String get regFood;

  /// A question of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get regDiets;

  /// A diet.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get regDietVegetarian;

  /// A diet.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get regDietVegan;

  /// A diet.
  ///
  /// In en, this message translates to:
  /// **'Gluten free'**
  String get regDietGlutenFree;

  /// A diet.
  ///
  /// In en, this message translates to:
  /// **'No pork'**
  String get regDietNoPork;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'Allergies, health information (optional)'**
  String get regHealth;

  /// A checkbox label.
  ///
  /// In en, this message translates to:
  /// **'I agree that this health information is kept for the event'**
  String get regHealthConsent;

  /// Under the health consent.
  ///
  /// In en, this message translates to:
  /// **'Asked because you gave a diet or health information'**
  String get regHealthConsentNote;

  /// A section of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get regPreferences;

  /// A question of the registration form.
  ///
  /// In en, this message translates to:
  /// **'I can help with'**
  String get regTasks;

  /// A task.
  ///
  /// In en, this message translates to:
  /// **'The bar'**
  String get regTaskBar;

  /// A task.
  ///
  /// In en, this message translates to:
  /// **'The welcome desk'**
  String get regTaskWelcome;

  /// A task.
  ///
  /// In en, this message translates to:
  /// **'Setting up'**
  String get regTaskSetup;

  /// A task.
  ///
  /// In en, this message translates to:
  /// **'Cleaning up'**
  String get regTaskCleanup;

  /// A switch label.
  ///
  /// In en, this message translates to:
  /// **'Email me my schedule'**
  String get regSchedule;

  /// Under the schedule switch.
  ///
  /// In en, this message translates to:
  /// **'A week before the event'**
  String get regScheduleNote;

  /// A switch label.
  ///
  /// In en, this message translates to:
  /// **'Share my phone number with my team'**
  String get regSharePhone;

  /// A field label.
  ///
  /// In en, this message translates to:
  /// **'A note for the organizers'**
  String get regNote;

  /// A checkbox label.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the volunteer charter'**
  String get regCharter;

  /// A button label.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get regSubmit;

  /// After a submit with errors.
  ///
  /// In en, this message translates to:
  /// **'Some answers are missing or wrong'**
  String get regFix;

  /// After the registration.
  ///
  /// In en, this message translates to:
  /// **'Registered, thank you {name}!'**
  String regDone(String name);

  /// A section of the registration form.
  ///
  /// In en, this message translates to:
  /// **'What was sent'**
  String get regRecap;

  /// A value of the recap.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get regYes;

  /// A value of the recap.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get regNo;

  /// A group of the home.
  ///
  /// In en, this message translates to:
  /// **'Effects and motion'**
  String get groupEffects;

  /// A group of the home.
  ///
  /// In en, this message translates to:
  /// **'Platform and web'**
  String get groupPlatform;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A drawing from the data of an svg path: filled, outlined, at any size.'**
  String get demoVectorShape;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Columns that follow the width, laid out by css before any script in html.'**
  String get demoResponsive;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A progress circle: a value, or spinning.'**
  String get demoProgress;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Keys bound around buttons, the focus given from code, a part the keyboard passes over.'**
  String get demoKeyboard;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Files from the user and to the user: a dialog, a download, a drop.'**
  String get demoFiles;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Opacity, moves and scales that leave the layout as it is, a box the pointer goes through, a text style given down.'**
  String get demoEffects;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'Implicit animations: change a value, the widget moves to it. Less motion asked by the system is followed.'**
  String get demoAnimation;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A link the browser follows (and search engines see), a page opened from code.'**
  String get demoLink;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A text copied from a tap, the clipboard read back.'**
  String get demoClipboard;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'What screen readers say: headings, an image made of widgets, a text said when it changes, an id, the title of the page.'**
  String get demoSemantics;

  /// What a demo shows.
  ///
  /// In en, this message translates to:
  /// **'A markdown text drawn by funi widgets (package funi_markdown).'**
  String get demoMarkdown;

  /// A section of the VectorShape demo.
  ///
  /// In en, this message translates to:
  /// **'Fill and outline'**
  String get shapeFillOutline;

  /// What a screen reader says of the star.
  ///
  /// In en, this message translates to:
  /// **'A star'**
  String get shapeStar;

  /// A section of the VectorShape demo.
  ///
  /// In en, this message translates to:
  /// **'Sizes'**
  String get shapeSizes;

  /// A note of the VectorShape demo.
  ///
  /// In en, this message translates to:
  /// **'A width or a height alone: the other follows the proportions of the space. Both: scaled to fit, centered.'**
  String get shapeSizesNote;

  /// A section of the VectorShape demo.
  ///
  /// In en, this message translates to:
  /// **'Path commands'**
  String get shapeCommands;

  /// A note of the VectorShape demo.
  ///
  /// In en, this message translates to:
  /// **'Every command of an svg path: lines, curves, arcs, relative or absolute.'**
  String get shapeCommandsNote;

  /// A section of the progress demo.
  ///
  /// In en, this message translates to:
  /// **'Values'**
  String get progressValues;

  /// What a screen reader says of a progress circle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressLabel;

  /// A section of the progress demo.
  ///
  /// In en, this message translates to:
  /// **'Spinning'**
  String get progressSpinning;

  /// A section of the progress demo.
  ///
  /// In en, this message translates to:
  /// **'Colors and sizes'**
  String get progressStyle;

  /// A button showing a small progress circle.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get progressSaving;

  /// A note of the responsive demo.
  ///
  /// In en, this message translates to:
  /// **'ResponsiveGrid(minItemWidth: 160): as many columns as fit, the items of a row as tall as the tallest.'**
  String get responsiveGridNote;

  /// A note of the responsive demo.
  ///
  /// In en, this message translates to:
  /// **'ResponsiveRow: side by side while they fit at their minimum width (180 and 280), the second twice as wide; one under the other on a phone.'**
  String get responsiveRowNote;

  /// An item of the grid.
  ///
  /// In en, this message translates to:
  /// **'Item {index}'**
  String responsiveItem(int index);

  /// The text of an item.
  ///
  /// In en, this message translates to:
  /// **'A short text.'**
  String get responsiveText;

  /// The text of an item.
  ///
  /// In en, this message translates to:
  /// **'A longer text, on a few lines, which makes its row taller than the others.'**
  String get responsiveLongText;

  /// The narrow child of the responsive row.
  ///
  /// In en, this message translates to:
  /// **'Aside'**
  String get responsiveSide;

  /// The text of the narrow child.
  ///
  /// In en, this message translates to:
  /// **'Links, a summary.'**
  String get responsiveSideText;

  /// The wide child of the responsive row.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get responsiveMain;

  /// A note of the effects demo.
  ///
  /// In en, this message translates to:
  /// **'The outlined box keeps its place: a transform changes what is painted, not the layout.'**
  String get transformNote;

  /// A note of the effects demo.
  ///
  /// In en, this message translates to:
  /// **'While it ignores the pointer, the button under it gets no tap.'**
  String get ignorePointerNote;

  /// A button counting its taps.
  ///
  /// In en, this message translates to:
  /// **'Tap me'**
  String get tapMe;

  /// How many times a button was tapped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not tapped yet} =1{Tapped once} other{Tapped {count} times}}'**
  String effectTaps(int count);

  /// A note of the effects demo.
  ///
  /// In en, this message translates to:
  /// **'DefaultTextStyle.merge(style: ...): the texts below take its fields, a text with its own style merges it over.'**
  String get defaultTextStyleNote;

  /// A text under a default text style.
  ///
  /// In en, this message translates to:
  /// **'The color and the weight of the style above.'**
  String get defaultTextStyleInherited;

  /// A text with its own style.
  ///
  /// In en, this message translates to:
  /// **'The same, in italics too.'**
  String get defaultTextStyleMerged;

  /// A section of the animation demo.
  ///
  /// In en, this message translates to:
  /// **'Curve'**
  String get animationControls;

  /// The button starting the animations.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get animationPlay;

  /// A note of the animation demo.
  ///
  /// In en, this message translates to:
  /// **'AnimatedSlide(offset: Offset(2, 0)): in sizes of its child, two widths to the right.'**
  String get animatedSlideNote;

  /// A note of the keyboard demo.
  ///
  /// In en, this message translates to:
  /// **'The left and right arrows, Home, End, while a button below has the focus (a click gives it).'**
  String get shortcutsNote;

  /// A button of the keyboard demo.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get keyboardLess;

  /// A button of the keyboard demo.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get keyboardMore;

  /// A note of the keyboard demo.
  ///
  /// In en, this message translates to:
  /// **'node.requestFocus(): the focus given from code, then the arrows work.'**
  String get focusNodeNote;

  /// A button of the keyboard demo.
  ///
  /// In en, this message translates to:
  /// **'Focus the minus button'**
  String get focusLess;

  /// A button of the keyboard demo.
  ///
  /// In en, this message translates to:
  /// **'Focus the plus button'**
  String get focusMore;

  /// A note of the keyboard demo.
  ///
  /// In en, this message translates to:
  /// **'Buttons drawn in a picture: Tab passes over them (with IgnorePointer and ExcludeSemantics, the same on both renderers).'**
  String get excludeFocusNote;

  /// What a screen reader says of the picture.
  ///
  /// In en, this message translates to:
  /// **'Three buttons, drawn'**
  String get excludeFocusLabel;

  /// A note of the files demo.
  ///
  /// In en, this message translates to:
  /// **'openFile(acceptedTypeGroups: [...]) from a tap: the dialog of the system, the file picker of the browser.'**
  String get filesOpenNote;

  /// A button of the files demo.
  ///
  /// In en, this message translates to:
  /// **'Open an image'**
  String get filesOpen;

  /// The dialog was cancelled.
  ///
  /// In en, this message translates to:
  /// **'No file chosen.'**
  String get filesNoneChosen;

  /// The name of a file.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get filesName;

  /// The size of a file.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get filesSize;

  /// The type of a file.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filesType;

  /// A size in bytes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 byte} other{{count} bytes}}'**
  String filesBytes(int count);

  /// A note of the files demo.
  ///
  /// In en, this message translates to:
  /// **'saveFile(XFile.fromData(...)): a location asked on a desktop, a download in a browser.'**
  String get filesSaveNote;

  /// A button of the files demo.
  ///
  /// In en, this message translates to:
  /// **'Save a text file'**
  String get filesSave;

  /// The content of the file saved.
  ///
  /// In en, this message translates to:
  /// **'Saved by the funi playground.'**
  String get filesSavedText;

  /// The file was saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get filesSaved;

  /// The file was not saved.
  ///
  /// In en, this message translates to:
  /// **'Not saved.'**
  String get filesNotSaved;

  /// A note of the files demo.
  ///
  /// In en, this message translates to:
  /// **'DropTarget(onDragDone: ...): files dropped from the file manager.'**
  String get filesDropNote;

  /// The text of the drop zone.
  ///
  /// In en, this message translates to:
  /// **'Drop files here'**
  String get filesDropHere;

  /// The text of the drop zone during a drag.
  ///
  /// In en, this message translates to:
  /// **'Release to drop'**
  String get filesDropNow;

  /// A section of the image demo.
  ///
  /// In en, this message translates to:
  /// **'From bytes'**
  String get imageMemory;

  /// A note of the image demo.
  ///
  /// In en, this message translates to:
  /// **'Image.memory(bytes, mimeType: \'image/bmp\'): a 16 x 16 bmp made in code.'**
  String get imageMemoryNote;

  /// What a screen reader says of the image.
  ///
  /// In en, this message translates to:
  /// **'A gradient made in code'**
  String get imageMemoryAlt;

  /// A note of the link demo.
  ///
  /// In en, this message translates to:
  /// **'html: an <a href> the browser follows and search engines see. Flutter: the Link of url_launcher.'**
  String get linkNote;

  /// A link.
  ///
  /// In en, this message translates to:
  /// **'The funi repository'**
  String get linkDefault;

  /// A link.
  ///
  /// In en, this message translates to:
  /// **'The same, in a new tab (LinkTarget.blank)'**
  String get linkBlank;

  /// A note of the link demo.
  ///
  /// In en, this message translates to:
  /// **'launchUrl(uri) from code: a new tab on the web, the browser of the device elsewhere.'**
  String get launchUrlNote;

  /// A button of the link demo.
  ///
  /// In en, this message translates to:
  /// **'Open the funi site'**
  String get launchSite;

  /// A note of the clipboard demo.
  ///
  /// In en, this message translates to:
  /// **'Clipboard.setData(...) from a tap: a browser refuses a copy without a user gesture.'**
  String get clipboardCopyNote;

  /// The copy button.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get clipboardCopy;

  /// The text was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get clipboardCopied;

  /// The clipboard refused.
  ///
  /// In en, this message translates to:
  /// **'Refused by the platform.'**
  String get clipboardRefused;

  /// A note of the clipboard demo.
  ///
  /// In en, this message translates to:
  /// **'Clipboard.getData(Clipboard.kTextPlain): a browser asks first.'**
  String get clipboardReadNote;

  /// A button of the clipboard demo.
  ///
  /// In en, this message translates to:
  /// **'Read the clipboard'**
  String get clipboardRead;

  /// The clipboard is empty.
  ///
  /// In en, this message translates to:
  /// **'The clipboard holds no text.'**
  String get clipboardEmpty;

  /// A section of the semantics demo.
  ///
  /// In en, this message translates to:
  /// **'Headings'**
  String get semanticsHeadings;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'A heading of level 2'**
  String get semanticsHeading2;

  /// A heading.
  ///
  /// In en, this message translates to:
  /// **'A heading of level 3'**
  String get semanticsHeading3;

  /// A note of the semantics demo.
  ///
  /// In en, this message translates to:
  /// **'Semantics(image: true, label: ...) around ExcludeSemantics: one image for a screen reader, its parts hidden.'**
  String get semanticsImageNote;

  /// What a screen reader says of the dots.
  ///
  /// In en, this message translates to:
  /// **'Three colored dots'**
  String get semanticsImageLabel;

  /// A section of the semantics demo.
  ///
  /// In en, this message translates to:
  /// **'Live region'**
  String get semanticsLive;

  /// A note of the semantics demo.
  ///
  /// In en, this message translates to:
  /// **'The id of its html element: a link to #{id} scrolls to it, without a script.'**
  String semanticsIdentifierNote(String id);

  /// A note of the semantics demo.
  ///
  /// In en, this message translates to:
  /// **'The title of the browser tab while this page shows (Flutter: a Title).'**
  String get documentHeadNote;

  /// The title of the page of the semantics demo.
  ///
  /// In en, this message translates to:
  /// **'Semantics · funi playground'**
  String get semanticsPageTitle;

  /// A note of the scroll demo.
  ///
  /// In en, this message translates to:
  /// **'SingleChildScrollView(scrollDirection: Axis.horizontal): a row wider than its box.'**
  String get scrollHorizontalNote;

  /// A note of the scroll demo.
  ///
  /// In en, this message translates to:
  /// **'Scrollable.ensureVisible(key.currentContext!, duration: ...): every scroll view around the part, the page too.'**
  String get ensureVisibleNote;

  /// A part of the scroll demo.
  ///
  /// In en, this message translates to:
  /// **'Part {index}'**
  String scrollPart(int index);

  /// The hint of the pan demo.
  ///
  /// In en, this message translates to:
  /// **'Drag the dot.'**
  String get panHint;

  /// The leading button of an app bar.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get appBarClose;

  /// The title of an app bar.
  ///
  /// In en, this message translates to:
  /// **'A leading button'**
  String get appBarLeading;

  /// A note of the markdown demo.
  ///
  /// In en, this message translates to:
  /// **'MarkdownBody(data: ..., onTapLink: ...) of package funi_markdown: the parser of flutter_markdown, drawn by funi widgets.'**
  String get markdownNote;

  /// The markdown text shown.
  ///
  /// In en, this message translates to:
  /// **'# Markdown\n\nA text with **bold**, *italic* and `code`, drawn by funi widgets: the same in Flutter and in html.\n\n## A list\n\n- headings and paragraphs\n- emphasis and links\n- lists, quotes, code\n\n1. first\n2. second\n\n> A quote, on a line of its own.\n\n```\nfuniUiJaspr.runApp(const MyApp());\n```\n\n[The funi repository](https://github.com/tekaly/funi)'**
  String get markdownSample;
}

class _PlaygroundLocalizationsDelegate
    extends LocalizationsDelegate<PlaygroundLocalizations> {
  const _PlaygroundLocalizationsDelegate();

  @override
  Future<PlaygroundLocalizations> load(Locale locale) {
    return SynchronousFuture<PlaygroundLocalizations>(
      lookupPlaygroundLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_PlaygroundLocalizationsDelegate old) => false;
}

PlaygroundLocalizations lookupPlaygroundLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return PlaygroundLocalizationsEn();
    case 'fr':
      return PlaygroundLocalizationsFr();
  }

  throw FlutterError(
    'PlaygroundLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
