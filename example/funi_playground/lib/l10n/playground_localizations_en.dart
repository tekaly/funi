// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'playground_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class PlaygroundLocalizationsEn extends PlaygroundLocalizations {
  PlaygroundLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'funi playground';

  @override
  String get tabWidgets => 'Widgets';

  @override
  String get tabColors => 'Colors';

  @override
  String get tabTypography => 'Typography';

  @override
  String get tabSettings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String get homeTitle => 'One app, two renderers';

  @override
  String get homeText =>
      'Written once against funi_ui, a Flutter-like api in pure Dart: Flutter draws it on every platform, jaspr renders it as html.';

  @override
  String homeRenderer(String renderer) {
    return 'Rendered by $renderer';
  }

  @override
  String homeTheme(String preset, String mode) {
    return 'Theme: $preset, $mode';
  }

  @override
  String get groupBasics => 'Basics';

  @override
  String get groupLayout => 'Layout';

  @override
  String get groupScrolling => 'Scrolling';

  @override
  String get groupMaterial => 'Material';

  @override
  String get groupState => 'State and context';

  @override
  String get demoText => 'Styles, alignment, overflow, rich text with a link.';

  @override
  String get demoIcon => 'The Material icons of funi, their sizes and colors.';

  @override
  String get demoImage => 'An asset of the package, the fits, a network image.';

  @override
  String get demoFlex =>
      'Row and Column alignments, Flexible, Expanded, Spacer.';

  @override
  String get demoBox => 'Center, SizedBox, Padding, IntrinsicHeight.';

  @override
  String get demoContainer =>
      'Colors, borders, corners, shadows, gradients, constraints.';

  @override
  String get demoWrap => 'Children flowing on several runs.';

  @override
  String get demoScroll => 'A box whose content scrolls.';

  @override
  String get demoList => 'A list built on demand, and a fixed one.';

  @override
  String get demoScaffold =>
      'The frame of a screen: app bar, body, bottom bar, button.';

  @override
  String get demoMaterial => 'Material elevations, ink wells, cards.';

  @override
  String get demoListTile =>
      'The rows of a list: leading, title, subtitle, trailing.';

  @override
  String get demoDivider => 'Lines between contents.';

  @override
  String get demoListenable => 'A ValueNotifier and a ListenableBuilder.';

  @override
  String get demoTheme => 'Theme.of, a Theme around a part, a theme extension.';

  @override
  String get demoMediaQuery => 'The brightness of the platform.';

  @override
  String get demoLocalizations => 'The locale of the app, plurals.';

  @override
  String get textStyles => 'Styles';

  @override
  String get textAlignment => 'Alignment';

  @override
  String get textOverflow => 'Overflow';

  @override
  String get textRich => 'Rich text';

  @override
  String get sampleSentence => 'The quick brown fox jumps over the lazy dog.';

  @override
  String get styleBold => 'Bold';

  @override
  String get styleItalic => 'Italic';

  @override
  String get styleUnderline => 'Underlined';

  @override
  String get styleColor => 'In the primary color';

  @override
  String get styleBackground => 'On a background';

  @override
  String get styleSpacing => 'Letter spacing';

  @override
  String get styleHeight =>
      'A taller line height, on a text long enough to take two lines.';

  @override
  String get longSentence =>
      'A long sentence that does not fit on one line, cut with an ellipsis when its lines run out, here or there.';

  @override
  String get richBefore => 'A text with ';

  @override
  String get richBold => 'bold';

  @override
  String get richMiddle => ', ';

  @override
  String get richItalic => 'italic';

  @override
  String get richAnd => ' and a ';

  @override
  String get richLink => 'tappable link';

  @override
  String get richAfter => '.';

  @override
  String linkTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The link was tapped $count times',
      one: 'The link was tapped once',
      zero: 'The link was not tapped yet',
    );
    return '$_temp0';
  }

  @override
  String get iconAll => 'All the icons';

  @override
  String get iconSizes => 'Sizes';

  @override
  String get iconColors => 'Colors';

  @override
  String get imageAsset => 'An asset';

  @override
  String get imageFit => 'Fits';

  @override
  String get imageClip => 'Rounded corners';

  @override
  String get imageNetwork => 'A network image';

  @override
  String get imageNetworkNote =>
      'A Flutter web build reads it with fetch; from a host that does not allow the page (no CORS header), it shows in an html <img> instead.';

  @override
  String get imageAlt => 'Hills under a sun';

  @override
  String get containerColor => 'Color';

  @override
  String get containerBorder => 'Borders and corners';

  @override
  String get containerShadow => 'Shadows';

  @override
  String get containerGradient => 'Gradient';

  @override
  String get containerConstraints => 'Margin, padding, constraints';

  @override
  String get containerConstraintsText => 'At least 64 high, at most 220 wide.';

  @override
  String get intrinsicShort => 'Short.';

  @override
  String get intrinsicLong =>
      'A longer text: both boxes take the height of the tallest one.';

  @override
  String get wrapSpacing => 'Spacing';

  @override
  String get wrapAlignment => 'Alignment';

  @override
  String get wrapWords =>
      'Dart Flutter jaspr html css funi widgets themes routes locales';

  @override
  String get scrollText =>
      'This box is 160 high and its text is longer: it scrolls. funi has no element tree of its own: each renderer hosts the funi widgets in its native one, Flutter in its widget tree, jaspr in its component tree. The same build methods run on both. A Flutter build is the host target to develop with the Flutter tools (hot reload, DevTools, the debugger); a jaspr build is the light html one for the web.';

  @override
  String listBuilderText(int count) {
    return '$count items, each built when it comes into view.';
  }

  @override
  String listItem(int number) {
    return 'Item $number';
  }

  @override
  String get listFixed => 'A fixed list';

  @override
  String get listLazy => 'A list built on demand';

  @override
  String get scaffoldText =>
      'This page is a Scaffold: its app bar, its body, the bottom bar and the round button at the bottom right.';

  @override
  String get scaffoldFrame => 'The frame';

  @override
  String fabTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The button was tapped $count times',
      one: 'The button was tapped once',
      zero: 'Tap the round button',
    );
    return '$_temp0';
  }

  @override
  String get appBars => 'App bars';

  @override
  String get appBarTitle => 'A title';

  @override
  String get appBarCentered => 'Centered';

  @override
  String get add => 'Add';

  @override
  String get materialElevation => 'Elevation';

  @override
  String get inkWell => 'Ink well';

  @override
  String inkTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tapped $count times',
      one: 'Tapped once',
      zero: 'Tap the surface',
    );
    return '$_temp0';
  }

  @override
  String get cards => 'Cards';

  @override
  String get cardDefault => 'A card';

  @override
  String get cardElevated => 'Elevation 4';

  @override
  String get cardColored => 'A color and square corners';

  @override
  String get tileTitle => 'Inbox';

  @override
  String get tileSubtitle => '3 new messages';

  @override
  String get tileDense => 'Dense';

  @override
  String get tileThreeLine => 'Three lines';

  @override
  String get tileThreeLineSubtitle =>
      'A subtitle long enough to need its two lines, below the title of the tile.';

  @override
  String get tileSelect => 'Tap a row to select it';

  @override
  String get tileDisabled => 'Disabled';

  @override
  String get builtOnce => 'This text is the child: built once.';

  @override
  String get counter => 'A counter';

  @override
  String get decrement => 'Minus';

  @override
  String get increment => 'Plus';

  @override
  String get themeOverride => 'A Theme around a part';

  @override
  String get themeOverrideText =>
      'Below this Theme, the colors come from another seed.';

  @override
  String get themeExtension => 'A theme extension';

  @override
  String get themeExtensionText =>
      'PlaygroundTokens, read with Theme.of(context).extension: the corners and the colors of the home card of the preset.';

  @override
  String get mediaQueryNote =>
      'With the automatic brightness, the app follows the dark mode of the device or the browser.';

  @override
  String get localeNote => 'The language is chosen in the settings.';

  @override
  String get plurals => 'Plurals';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apples',
      one: 'One apple',
      zero: 'No apple',
    );
    return '$_temp0';
  }

  @override
  String colorsText(String preset, String mode) {
    return 'The color scheme of the theme: $preset, $mode.';
  }

  @override
  String get typographyText => 'The 15 styles of the text theme.';

  @override
  String get typographySample => 'Sphinx of black quartz';

  @override
  String get settingsPreset => 'Theme';

  @override
  String get settingsMode => 'Brightness';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsKept => 'Your choices are kept on this device.';

  @override
  String get modeSystem => 'Automatic';

  @override
  String get modeLight => 'Light';

  @override
  String get modeDark => 'Dark';

  @override
  String get languageSystem => 'Automatic';

  @override
  String get presetBaseline => 'Baseline';

  @override
  String get presetForest => 'Forest';

  @override
  String get presetOcean => 'Ocean';

  @override
  String get presetSunset => 'Sunset';

  @override
  String get presetGraphite => 'Graphite';

  @override
  String get groupInput => 'Input';

  @override
  String get demoButtons =>
      'The Material 3 buttons, their icons, disabled ones, the icon buttons.';

  @override
  String get demoTextField =>
      'Text fields: a floating label, a hint, a helper or an error, icons, a counter, a password.';

  @override
  String get demoDropdownMenu =>
      'A Material 3 dropdown menu: as wide as its widest entry, a label, icons, a helper or an error. Flutter shows its own menu, html the list of the browser.';

  @override
  String get ddPickTitle => 'A pick';

  @override
  String get ddCity => 'City';

  @override
  String get ddNone => 'No city picked yet';

  @override
  String ddPicked(String city) {
    return 'Picked: $city';
  }

  @override
  String get ddControllerTitle => 'A controller, a helper, an error';

  @override
  String get ddSize => 'Size';

  @override
  String get ddSizeHelp => 'As on the label of the garment';

  @override
  String get ddSizeError => 'Pick a size';

  @override
  String get ddSizeSmall => 'Small';

  @override
  String get ddSizeMedium => 'Medium';

  @override
  String get ddSizeLarge => 'Large';

  @override
  String get ddSizeExtraLarge => 'Extra large';

  @override
  String get ddClear => 'Clear';

  @override
  String get ddCheck => 'Check';

  @override
  String get ddFilterTitle => 'Type to filter';

  @override
  String get ddFilterHint => 'Type a city';

  @override
  String get ddWidthsTitle => 'Widths';

  @override
  String get ddWidthFixed => '240 wide';

  @override
  String get ddWidthParent => 'The width of its parent';

  @override
  String get ddDisabledHint => 'Disabled';

  @override
  String get demoToggles => 'Checkboxes, one of three values, and switches.';

  @override
  String get demoForm =>
      'A form checked as a whole: each field shows its error.';

  @override
  String get demoGesture => 'Taps, double taps and long presses on any widget.';

  @override
  String get demoStack =>
      'Widgets on top of each other: aligned, or placed by their edges.';

  @override
  String get buttonKinds => 'The kinds';

  @override
  String get buttonFilled => 'Filled';

  @override
  String get buttonTonal => 'Tonal';

  @override
  String get buttonElevated => 'Elevated';

  @override
  String get buttonOutlined => 'Outlined';

  @override
  String get buttonText => 'Text';

  @override
  String buttonPresses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The buttons were pressed $count times',
      one: 'A button was pressed once',
      zero: 'Press a button',
    );
    return '$_temp0';
  }

  @override
  String get buttonIcons => 'With an icon';

  @override
  String get buttonAdd => 'Add';

  @override
  String get buttonNext => 'Next';

  @override
  String get buttonIconButtons => 'Icon buttons';

  @override
  String get buttonDisabled => 'Disabled';

  @override
  String get fieldBorders => 'The borders';

  @override
  String get fieldUnderline => 'Underlined';

  @override
  String get fieldFilled => 'Filled';

  @override
  String get fieldOutlined => 'Outlined';

  @override
  String get fieldDecorations => 'The decoration';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldNameHint => 'Ada Lovelace';

  @override
  String get fieldNameHelper => 'As on your badge';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldEmailInvalid => 'Enter a valid email address';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldShow => 'Show the password';

  @override
  String get fieldHide => 'Hide the password';

  @override
  String get fieldSearch => 'Search';

  @override
  String get fieldMore => 'Several lines, disabled';

  @override
  String get fieldMessage => 'Message';

  @override
  String get fieldDisabled => 'Disabled';

  @override
  String get fieldDisabledText => 'Read only text';

  @override
  String get toggleCheckboxes => 'Checkboxes';

  @override
  String get toggleNews => 'Send me the news';

  @override
  String get toggleTerms => 'I accept the terms';

  @override
  String get toggleSome => 'Some of them (tristate)';

  @override
  String get toggleSwitches => 'Switches';

  @override
  String get toggleWifi => 'Wi-Fi';

  @override
  String get toggleBluetooth => 'Bluetooth';

  @override
  String get formContact => 'A contact form';

  @override
  String get formRequired => 'Required';

  @override
  String get formConsent => 'I agree to be contacted back';

  @override
  String get formConsentRequired => 'Please agree first';

  @override
  String get formSend => 'Send';

  @override
  String get formReset => 'Reset';

  @override
  String formSent(String name) {
    return 'Sent, thank you $name!';
  }

  @override
  String get gestureBox => 'A box';

  @override
  String get gestureTap => 'Tap';

  @override
  String get gestureDoubleTap => 'Double tap';

  @override
  String get gestureLongPress => 'Long press';

  @override
  String get gestureHint => 'Tap, double tap or hold';

  @override
  String get stackBadge => 'A badge';

  @override
  String get stackCaption => 'A caption over a picture';

  @override
  String get stackCaptionText => 'Placed by its edges';

  @override
  String get demoLayoutBuilder =>
      'A widget built from the room its parent gives, not from the window: the same card in the whole width and in a narrow box.';

  @override
  String get layoutBuilderWidths => 'The same card, two widths';

  @override
  String get layoutBuilderCardTitle => 'Seed swap';

  @override
  String get layoutBuilderCardText =>
      'Every first Saturday, bring your seeds and take others home.';

  @override
  String layoutBuilderSideBySide(int width) {
    return '$width px wide: side by side';
  }

  @override
  String layoutBuilderStacked(int width) {
    return '$width px wide: the picture above the text';
  }

  @override
  String get layoutBuilderConstraints => 'The constraints it gets';

  @override
  String get layoutBuilderResizeNote =>
      'Resize the window: the builder runs again with the new width.';

  @override
  String get layoutBuilderHtml => 'In html: an approximation';

  @override
  String get layoutBuilderHtmlText =>
      'Flutter gives the exact constraints. An html page measures the box once it is laid out, then builds it again: it gives the width only (maxHeight is always infinite there). A page rendered on the server cannot use it: the server has no box to measure, it builds for an assumed 800 px window, search engines read that layout, and the page jumps when its script starts on a phone. Lay an indexed page out with ResponsiveGrid, Wrap or Expanded.';

  @override
  String get demoRegistration =>
      'A registration form as an event needs it: a contact and an address the browser fills in, dropdowns, radios, chips, tiles with a checkbox or a switch.';

  @override
  String get regContact => 'Contact';

  @override
  String get regAutofillNote =>
      'AutofillGroup, autofillHints: the browser or the device proposes your saved name, email, phone and address.';

  @override
  String get regFirstName => 'First name';

  @override
  String get regLastName => 'Last name';

  @override
  String get regPhone => 'Phone';

  @override
  String get regPhoneInvalid => 'Enter a valid phone number';

  @override
  String get regOrganization => 'Organization (optional)';

  @override
  String get regBirthday => 'Date of birth';

  @override
  String get regBirthdayHint => 'YYYY-MM-DD';

  @override
  String get regBirthdayInvalid => 'Use the format YYYY-MM-DD';

  @override
  String get regBirthdayPick => 'Pick the date';

  @override
  String get regAddress => 'Address';

  @override
  String get regStreet => 'Street and number';

  @override
  String get regPostalCode => 'Postal code';

  @override
  String get regCity => 'City';

  @override
  String get regCountry => 'Country';

  @override
  String get regCountryBe => 'Belgium';

  @override
  String get regCountryCa => 'Canada';

  @override
  String get regCountryFr => 'France';

  @override
  String get regCountryDe => 'Germany';

  @override
  String get regCountryCh => 'Switzerland';

  @override
  String get regCountryUk => 'United Kingdom';

  @override
  String get regStay => 'Your stay';

  @override
  String get regRole => 'Role';

  @override
  String get regRoleHint => 'Choose a role';

  @override
  String get regRoleVolunteer => 'Volunteer';

  @override
  String get regRoleArtist => 'Artist';

  @override
  String get regRoleTechnician => 'Technician';

  @override
  String get regRoleGuest => 'Guest';

  @override
  String get regDays => 'Days on site';

  @override
  String get regDayFri => 'Friday';

  @override
  String get regDaySat => 'Saturday';

  @override
  String get regDaySun => 'Sunday';

  @override
  String get regMeals => 'Meals';

  @override
  String regMealLunch(String day) {
    return '$day lunch';
  }

  @override
  String regMealDinner(String day) {
    return '$day dinner';
  }

  @override
  String get regMealsNone => 'Choose your days first';

  @override
  String get regArrival => 'Arrival';

  @override
  String get regArrivalDay => 'Day';

  @override
  String get regArrivalDayHelp => 'Arrival day';

  @override
  String get regArrivalDayPick => 'Pick the day';

  @override
  String get regArrivalDayNote => 'One of your days';

  @override
  String get regArrivalTime => 'Time';

  @override
  String get regArrivalTimeHelp => 'Arrival time';

  @override
  String get regArrivalTimePick => 'Pick the time';

  @override
  String get regSize => 'T-shirt size';

  @override
  String get regTransport => 'How do you come?';

  @override
  String get regTransportCar => 'By car';

  @override
  String get regTransportCarNote =>
      'Free seats can be offered to the other volunteers';

  @override
  String get regTransportTrain => 'By train';

  @override
  String get regTransportBike => 'By bike';

  @override
  String get regTransportOther => 'Another way';

  @override
  String get regTransportOtherLabel => 'Which one?';

  @override
  String get regChoiceRequired => 'Choose an answer';

  @override
  String get regGuests => 'People coming with you';

  @override
  String regGuestsRange(int min, int max) {
    return 'A number from $min to $max';
  }

  @override
  String get regFood => 'Food and health';

  @override
  String get regDiets => 'Diet';

  @override
  String get regDietVegetarian => 'Vegetarian';

  @override
  String get regDietVegan => 'Vegan';

  @override
  String get regDietGlutenFree => 'Gluten free';

  @override
  String get regDietNoPork => 'No pork';

  @override
  String get regHealth => 'Allergies, health information (optional)';

  @override
  String get regHealthConsent =>
      'I agree that this health information is kept for the event';

  @override
  String get regHealthConsentNote =>
      'Asked because you gave a diet or health information';

  @override
  String get regPreferences => 'Preferences';

  @override
  String get regTasks => 'I can help with';

  @override
  String get regTaskBar => 'The bar';

  @override
  String get regTaskWelcome => 'The welcome desk';

  @override
  String get regTaskSetup => 'Setting up';

  @override
  String get regTaskCleanup => 'Cleaning up';

  @override
  String get regSchedule => 'Email me my schedule';

  @override
  String get regScheduleNote => 'A week before the event';

  @override
  String get regSharePhone => 'Share my phone number with my team';

  @override
  String get regNote => 'A note for the organizers';

  @override
  String get regCharter => 'I have read and accept the volunteer charter';

  @override
  String get regSubmit => 'Register';

  @override
  String get regFix => 'Some answers are missing or wrong';

  @override
  String regDone(String name) {
    return 'Registered, thank you $name!';
  }

  @override
  String get regRecap => 'What was sent';

  @override
  String get regYes => 'Yes';

  @override
  String get regNo => 'No';

  @override
  String get groupEffects => 'Effects and motion';

  @override
  String get groupPlatform => 'Platform and web';

  @override
  String get demoVectorShape =>
      'A drawing from the data of an svg path: filled, outlined, at any size.';

  @override
  String get demoResponsive =>
      'Columns that follow the width, laid out by css before any script in html.';

  @override
  String get demoProgress => 'A progress circle: a value, or spinning.';

  @override
  String get demoKeyboard =>
      'Keys bound around buttons, the focus given from code, a part the keyboard passes over.';

  @override
  String get demoFiles =>
      'Files from the user and to the user: a dialog, a download, a drop.';

  @override
  String get demoEffects =>
      'Opacity, moves and scales that leave the layout as it is, a box the pointer goes through, a text style given down.';

  @override
  String get demoAnimation =>
      'Implicit animations: change a value, the widget moves to it. Less motion asked by the system is followed.';

  @override
  String get demoLink =>
      'A link the browser follows (and search engines see), a page opened from code.';

  @override
  String get demoClipboard =>
      'A text copied from a tap, the clipboard read back.';

  @override
  String get demoSemantics =>
      'What screen readers say: headings, an image made of widgets, a text said when it changes, an id, the title of the page.';

  @override
  String get demoMarkdown =>
      'A markdown text drawn by funi widgets (package funi_markdown).';

  @override
  String get shapeFillOutline => 'Fill and outline';

  @override
  String get shapeStar => 'A star';

  @override
  String get shapeSizes => 'Sizes';

  @override
  String get shapeSizesNote =>
      'A width or a height alone: the other follows the proportions of the space. Both: scaled to fit, centered.';

  @override
  String get shapeCommands => 'Path commands';

  @override
  String get shapeCommandsNote =>
      'Every command of an svg path: lines, curves, arcs, relative or absolute.';

  @override
  String get progressValues => 'Values';

  @override
  String get progressLabel => 'Progress';

  @override
  String get progressSpinning => 'Spinning';

  @override
  String get progressStyle => 'Colors and sizes';

  @override
  String get progressSaving => 'Saving';

  @override
  String get responsiveGridNote =>
      'ResponsiveGrid(minItemWidth: 160): as many columns as fit, the items of a row as tall as the tallest.';

  @override
  String get responsiveRowNote =>
      'ResponsiveRow: side by side while they fit at their minimum width (180 and 280), the second twice as wide; one under the other on a phone.';

  @override
  String responsiveItem(int index) {
    return 'Item $index';
  }

  @override
  String get responsiveText => 'A short text.';

  @override
  String get responsiveLongText =>
      'A longer text, on a few lines, which makes its row taller than the others.';

  @override
  String get responsiveSide => 'Aside';

  @override
  String get responsiveSideText => 'Links, a summary.';

  @override
  String get responsiveMain => 'Article';

  @override
  String get transformNote =>
      'The outlined box keeps its place: a transform changes what is painted, not the layout.';

  @override
  String get ignorePointerNote =>
      'While it ignores the pointer, the button under it gets no tap.';

  @override
  String get tapMe => 'Tap me';

  @override
  String effectTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tapped $count times',
      one: 'Tapped once',
      zero: 'Not tapped yet',
    );
    return '$_temp0';
  }

  @override
  String get defaultTextStyleNote =>
      'DefaultTextStyle.merge(style: ...): the texts below take its fields, a text with its own style merges it over.';

  @override
  String get defaultTextStyleInherited =>
      'The color and the weight of the style above.';

  @override
  String get defaultTextStyleMerged => 'The same, in italics too.';

  @override
  String get animationControls => 'Curve';

  @override
  String get animationPlay => 'Play';

  @override
  String get animatedSlideNote =>
      'AnimatedSlide(offset: Offset(2, 0)): in sizes of its child, two widths to the right.';

  @override
  String get shortcutsNote =>
      'The left and right arrows, Home, End, while a button below has the focus (a click gives it).';

  @override
  String get keyboardLess => 'Less';

  @override
  String get keyboardMore => 'More';

  @override
  String get focusNodeNote =>
      'node.requestFocus(): the focus given from code, then the arrows work.';

  @override
  String get focusLess => 'Focus the minus button';

  @override
  String get focusMore => 'Focus the plus button';

  @override
  String get excludeFocusNote =>
      'Buttons drawn in a picture: Tab passes over them (with IgnorePointer and ExcludeSemantics, the same on both renderers).';

  @override
  String get excludeFocusLabel => 'Three buttons, drawn';

  @override
  String get filesOpenNote =>
      'openFile(acceptedTypeGroups: [...]) from a tap: the dialog of the system, the file picker of the browser.';

  @override
  String get filesOpen => 'Open an image';

  @override
  String get filesNoneChosen => 'No file chosen.';

  @override
  String get filesName => 'Name';

  @override
  String get filesSize => 'Size';

  @override
  String get filesType => 'Type';

  @override
  String filesBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String get filesSaveNote =>
      'saveFile(XFile.fromData(...)): a location asked on a desktop, a download in a browser.';

  @override
  String get filesSave => 'Save a text file';

  @override
  String get filesSavedText => 'Saved by the funi playground.';

  @override
  String get filesSaved => 'Saved.';

  @override
  String get filesNotSaved => 'Not saved.';

  @override
  String get filesDropNote =>
      'DropTarget(onDragDone: ...): files dropped from the file manager.';

  @override
  String get filesDropHere => 'Drop files here';

  @override
  String get filesDropNow => 'Release to drop';

  @override
  String get imageMemory => 'From bytes';

  @override
  String get imageMemoryNote =>
      'Image.memory(bytes, mimeType: \'image/bmp\'): a 16 x 16 bmp made in code.';

  @override
  String get imageMemoryAlt => 'A gradient made in code';

  @override
  String get linkNote =>
      'html: an <a href> the browser follows and search engines see. Flutter: the Link of url_launcher.';

  @override
  String get linkDefault => 'The funi repository';

  @override
  String get linkBlank => 'The same, in a new tab (LinkTarget.blank)';

  @override
  String get launchUrlNote =>
      'launchUrl(uri) from code: a new tab on the web, the browser of the device elsewhere.';

  @override
  String get launchSite => 'Open the funi site';

  @override
  String get clipboardCopyNote =>
      'Clipboard.setData(...) from a tap: a browser refuses a copy without a user gesture.';

  @override
  String get clipboardCopy => 'Copy';

  @override
  String get clipboardCopied => 'Copied.';

  @override
  String get clipboardRefused => 'Refused by the platform.';

  @override
  String get clipboardReadNote =>
      'Clipboard.getData(Clipboard.kTextPlain): a browser asks first.';

  @override
  String get clipboardRead => 'Read the clipboard';

  @override
  String get clipboardEmpty => 'The clipboard holds no text.';

  @override
  String get semanticsHeadings => 'Headings';

  @override
  String get semanticsHeading2 => 'A heading of level 2';

  @override
  String get semanticsHeading3 => 'A heading of level 3';

  @override
  String get semanticsImageNote =>
      'Semantics(image: true, label: ...) around ExcludeSemantics: one image for a screen reader, its parts hidden.';

  @override
  String get semanticsImageLabel => 'Three colored dots';

  @override
  String get semanticsLive => 'Live region';

  @override
  String semanticsIdentifierNote(String id) {
    return 'The id of its html element: a link to #$id scrolls to it, without a script.';
  }

  @override
  String get documentHeadNote =>
      'The title of the browser tab while this page shows (Flutter: a Title).';

  @override
  String get semanticsPageTitle => 'Semantics · funi playground';

  @override
  String get scrollHorizontalNote =>
      'SingleChildScrollView(scrollDirection: Axis.horizontal): a row wider than its box.';

  @override
  String get ensureVisibleNote =>
      'Scrollable.ensureVisible(key.currentContext!, duration: ...): every scroll view around the part, the page too.';

  @override
  String scrollPart(int index) {
    return 'Part $index';
  }

  @override
  String get panHint => 'Drag the dot.';

  @override
  String get appBarClose => 'Close';

  @override
  String get appBarLeading => 'A leading button';

  @override
  String get markdownNote =>
      'MarkdownBody(data: ..., onTapLink: ...) of package funi_markdown: the parser of flutter_markdown, drawn by funi widgets.';

  @override
  String get markdownSample =>
      '# Markdown\n\nA text with **bold**, *italic* and `code`, drawn by funi widgets: the same in Flutter and in html.\n\n## A list\n\n- headings and paragraphs\n- emphasis and links\n- lists, quotes, code\n\n1. first\n2. second\n\n> A quote, on a line of its own.\n\n```\nfuniUiJaspr.runApp(const MyApp());\n```\n\n[The funi repository](https://github.com/tekaly/funi)';
}
