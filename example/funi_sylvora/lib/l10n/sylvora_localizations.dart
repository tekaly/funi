import 'dart:async';

import 'package:funi_ui/funi_ui_material.dart';
import 'package:intl/intl.dart' as intl;

import 'sylvora_localizations_en.dart';
import 'sylvora_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SylvoraLocalizations
/// returned by `SylvoraLocalizations.of(context)`.
///
/// Applications need to include `SylvoraLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/sylvora_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SylvoraLocalizations.localizationsDelegates,
///   supportedLocales: SylvoraLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the SylvoraLocalizations.supportedLocales
/// property.
abstract class SylvoraLocalizations {
  SylvoraLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SylvoraLocalizations of(BuildContext context) {
    return Localizations.of<SylvoraLocalizations>(
      context,
      SylvoraLocalizations,
    )!;
  }

  static const LocalizationsDelegate<SylvoraLocalizations> delegate =
      _SylvoraLocalizationsDelegate();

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
    Locale('fr'),
    Locale('en'),
  ];

  /// Below the name, in the top bar.
  ///
  /// In fr, this message translates to:
  /// **'Jardin • Ateliers • Résidences'**
  String get appSubtitle;

  /// The refresh button of the top bar (screen readers).
  ///
  /// In fr, this message translates to:
  /// **'Actualiser les publications'**
  String get refreshNews;

  /// The notifications button of the top bar (screen readers).
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// While the content loads.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// The content could not be loaded.
  ///
  /// In fr, this message translates to:
  /// **'Les publications sont indisponibles ; vérifiez la connexion.'**
  String get loadError;

  /// Loads the content again.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// A tab of the bottom bar.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get tabHome;

  /// A tab of the bottom bar.
  ///
  /// In fr, this message translates to:
  /// **'Actus'**
  String get tabNews;

  /// A tab of the bottom bar.
  ///
  /// In fr, this message translates to:
  /// **'Agenda'**
  String get tabAgenda;

  /// The place tab of the bottom bar.
  ///
  /// In fr, this message translates to:
  /// **'Le lieu'**
  String get tabPlace;

  /// The visit tab of the bottom bar.
  ///
  /// In fr, this message translates to:
  /// **'Venir'**
  String get tabVisit;

  /// A tab of the bottom bar.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get tabMenu;

  /// A section of the home screen.
  ///
  /// In fr, this message translates to:
  /// **'Accès rapides'**
  String get homeQuickAccess;

  /// A section of the home screen: the last news.
  ///
  /// In fr, this message translates to:
  /// **'À la une'**
  String get homeHeadlines;

  /// A section of the home screen: the next events.
  ///
  /// In fr, this message translates to:
  /// **'Les prochaines dates'**
  String get homeNextDates;

  /// The link of a section to its screen.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get seeAll;

  /// The news screen (title, tiles).
  ///
  /// In fr, this message translates to:
  /// **'Actualités'**
  String get screenNews;

  /// The subtitle of the news tile.
  ///
  /// In fr, this message translates to:
  /// **'Les nouvelles du lieu'**
  String get screenNewsSubtitle;

  /// The calendar tile of the home screen.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier'**
  String get screenCalendar;

  /// The calendar screen (menu, title).
  ///
  /// In fr, this message translates to:
  /// **'Agenda'**
  String get screenAgenda;

  /// The subtitle of the calendar tile.
  ///
  /// In fr, this message translates to:
  /// **'Concerts, ateliers, sorties'**
  String get screenCalendarSubtitle;

  /// The place tile and screen.
  ///
  /// In fr, this message translates to:
  /// **'Le lieu'**
  String get screenPlace;

  /// Below the place tile.
  ///
  /// In fr, this message translates to:
  /// **'Jardin, ateliers, cantine'**
  String get screenPlaceSubtitle;

  /// The visit tile and screen.
  ///
  /// In fr, this message translates to:
  /// **'Venir'**
  String get screenVisit;

  /// Below the visit tile.
  ///
  /// In fr, this message translates to:
  /// **'Horaires et accès'**
  String get screenVisitSubtitle;

  /// The workshops tile and screen.
  ///
  /// In fr, this message translates to:
  /// **'Les ateliers'**
  String get screenWorkshops;

  /// Below the workshops tile.
  ///
  /// In fr, this message translates to:
  /// **'Bois, céramique, réparation'**
  String get screenWorkshopsSubtitle;

  /// The residencies tile and screen.
  ///
  /// In fr, this message translates to:
  /// **'Résidences'**
  String get screenResidencies;

  /// Below the residencies tile.
  ///
  /// In fr, this message translates to:
  /// **'Des artistes accueillis au lieu'**
  String get screenResidenciesSubtitle;

  /// The support tile and screen.
  ///
  /// In fr, this message translates to:
  /// **'Soutenir le lieu'**
  String get screenSupport;

  /// Below the support tile.
  ///
  /// In fr, this message translates to:
  /// **'Bénévolat et dons'**
  String get screenSupportSubtitle;

  /// A tile of the menu, not available yet.
  ///
  /// In fr, this message translates to:
  /// **'Location de salles'**
  String get screenRooms;

  /// The subtitle of a tile to come.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt dans l’application'**
  String get screenRoomsSubtitle;

  /// The chip of the help card.
  ///
  /// In fr, this message translates to:
  /// **'Nature et culture'**
  String get helpChip;

  /// The title of the help card (two lines).
  ///
  /// In fr, this message translates to:
  /// **'Envie de passer ?\nLe lieu est ouvert.'**
  String get helpTitle;

  /// The text of the help card.
  ///
  /// In fr, this message translates to:
  /// **'Un jardin partagé, des ateliers, des artistes en résidence et une cantine, dans une ancienne filature au bord de la rivière.'**
  String get helpText;

  /// The first button of the help card.
  ///
  /// In fr, this message translates to:
  /// **'Voir l’agenda'**
  String get helpAgenda;

  /// The second button of the help card.
  ///
  /// In fr, this message translates to:
  /// **'Comment venir'**
  String get helpVisit;

  /// The button of a news card.
  ///
  /// In fr, this message translates to:
  /// **'Lire l’article'**
  String get readArticle;

  /// The category of a news without one.
  ///
  /// In fr, this message translates to:
  /// **'Actualité'**
  String get newsDefaultTag;

  /// The image of an article (screen readers).
  ///
  /// In fr, this message translates to:
  /// **'Illustration de {title}'**
  String coverLabel(String title);

  /// An event without a place.
  ///
  /// In fr, this message translates to:
  /// **'Lieu non communiqué'**
  String get eventPlaceUnknown;

  /// The end of an event of several days.
  ///
  /// In fr, this message translates to:
  /// **'jusqu’au {date}'**
  String eventUntil(String date);

  /// The back button (screen readers).
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// The note at the bottom of every screen.
  ///
  /// In fr, this message translates to:
  /// **'Application Sylvora • Une démo de funi : le lieu et ses actualités sont imaginaires.'**
  String get footer;

  /// Below the title of the news screen.
  ///
  /// In fr, this message translates to:
  /// **'Les nouvelles de Sylvora, tiers-lieu nature et culture.'**
  String get newsDescription;

  /// The notice of the news screen.
  ///
  /// In fr, this message translates to:
  /// **'Une démo de funi : Sylvora est un lieu imaginaire, ses actualités et ses dates sont fictives.'**
  String get newsDemoNotice;

  /// The filter of all the categories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get newsAllTags;

  /// No news in the category.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get newsNoResult;

  /// No news in the category.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez une autre catégorie.'**
  String get newsNoResultText;

  /// An article that does not exist.
  ///
  /// In fr, this message translates to:
  /// **'Actualité introuvable'**
  String get articleNotFound;

  /// An article that does not exist.
  ///
  /// In fr, this message translates to:
  /// **'Cette publication a peut-être été modifiée.'**
  String get articleNotFoundText;

  /// The button at the end of an article.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les actualités'**
  String get articleAllNews;

  /// A screen not written yet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore porté'**
  String get placeholderNotPorted;

  /// A screen not written yet.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran de l’application n’est pas encore écrit avec funi (phase 1 : l’accueil et les actualités).'**
  String get placeholderText;

  /// Below the title of the menu.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les rubriques de l’application.'**
  String get menuDescription;

  /// The first section of the menu.
  ///
  /// In fr, this message translates to:
  /// **'À Sylvora'**
  String get menuPlace;

  /// The second section of the menu.
  ///
  /// In fr, this message translates to:
  /// **'Activités'**
  String get menuActivities;

  /// A section of the menu.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get menuAbout;

  /// A section of the menu: the language of the app.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get menuLanguage;

  /// The language of the browser or the device.
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get languageAuto;

  /// A section of the menu: light or dark.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get menuTheme;

  /// The theme of the device or the browser (light or dark).
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get themeAuto;

  /// The light theme.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// The dark theme.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// After the name in the about card (spaces kept).
  ///
  /// In fr, this message translates to:
  /// **' est un lieu '**
  String get aboutPlace;

  /// In italics in the about card.
  ///
  /// In fr, this message translates to:
  /// **'imaginaire'**
  String get aboutFictional;

  /// The about card, before its link (spaces kept).
  ///
  /// In fr, this message translates to:
  /// **' : une démo de funi, une interface écrite une fois en Dart et rendue par Flutter et par jaspr. Ses actualités et ses dates sont fictives. Pour commencer, lisez '**
  String get aboutDemo;

  /// The link to the first article in the about card.
  ///
  /// In fr, this message translates to:
  /// **'l’article de la grainothèque'**
  String get aboutFirstArticle;

  /// The end of the about card.
  ///
  /// In fr, this message translates to:
  /// **'.'**
  String get aboutEnd;
}

class _SylvoraLocalizationsDelegate
    extends LocalizationsDelegate<SylvoraLocalizations> {
  const _SylvoraLocalizationsDelegate();

  @override
  Future<SylvoraLocalizations> load(Locale locale) {
    return SynchronousFuture<SylvoraLocalizations>(
      lookupSylvoraLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_SylvoraLocalizationsDelegate old) => false;
}

SylvoraLocalizations lookupSylvoraLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SylvoraLocalizationsEn();
    case 'fr':
      return SylvoraLocalizationsFr();
  }

  throw FlutterError(
    'SylvoraLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
