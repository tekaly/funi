// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'sylvora_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SylvoraLocalizationsEn extends SylvoraLocalizations {
  SylvoraLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appSubtitle => 'Garden • Workshops • Residencies';

  @override
  String get refreshNews => 'Refresh the news';

  @override
  String get notifications => 'Notifications';

  @override
  String get loading => 'Loading…';

  @override
  String get loadError => 'The news is unavailable; check the connection.';

  @override
  String get retry => 'Retry';

  @override
  String get tabHome => 'Home';

  @override
  String get tabNews => 'News';

  @override
  String get tabAgenda => 'Calendar';

  @override
  String get tabPlace => 'The place';

  @override
  String get tabVisit => 'Visit';

  @override
  String get tabMenu => 'Menu';

  @override
  String get homeQuickAccess => 'Quick access';

  @override
  String get homeHeadlines => 'Headlines';

  @override
  String get homeNextDates => 'Upcoming dates';

  @override
  String get seeAll => 'See all';

  @override
  String get screenNews => 'News';

  @override
  String get screenNewsSubtitle => 'News from the place';

  @override
  String get screenCalendar => 'Calendar';

  @override
  String get screenAgenda => 'Calendar';

  @override
  String get screenCalendarSubtitle => 'Concerts, workshops, outings';

  @override
  String get screenPlace => 'The place';

  @override
  String get screenPlaceSubtitle => 'Garden, workshops, canteen';

  @override
  String get screenVisit => 'Visit';

  @override
  String get screenVisitSubtitle => 'Opening hours, getting here';

  @override
  String get screenWorkshops => 'The workshops';

  @override
  String get screenWorkshopsSubtitle => 'Wood, ceramics, repair';

  @override
  String get screenResidencies => 'Residencies';

  @override
  String get screenResidenciesSubtitle => 'Artists staying at the place';

  @override
  String get screenSupport => 'Support the place';

  @override
  String get screenSupportSubtitle => 'Volunteering, donations';

  @override
  String get screenRooms => 'Room hire';

  @override
  String get screenRoomsSubtitle => 'Coming soon in the app';

  @override
  String get helpChip => 'Nature and culture';

  @override
  String get helpTitle => 'Fancy a visit?\nThe place is open.';

  @override
  String get helpText =>
      'A shared garden, workshops, artists in residence and a canteen, in an old spinning mill by the river.';

  @override
  String get helpAgenda => 'See the calendar';

  @override
  String get helpVisit => 'How to get here';

  @override
  String get readArticle => 'Read the article';

  @override
  String get newsDefaultTag => 'News';

  @override
  String coverLabel(String title) {
    return 'Illustration of $title';
  }

  @override
  String get eventPlaceUnknown => 'Place to be announced';

  @override
  String eventUntil(String date) {
    return 'until $date';
  }

  @override
  String get back => 'Back';

  @override
  String get footer =>
      'Sylvora app • A funi demo: the place and its news are fictional.';

  @override
  String get newsDescription =>
      'News from Sylvora, a nature and culture place.';

  @override
  String get newsDemoNotice =>
      'A funi demo: Sylvora is a fictional place, its news (in French) and its dates are made up.';

  @override
  String get newsAllTags => 'All';

  @override
  String get newsNoResult => 'No result';

  @override
  String get newsNoResultText => 'Select another category.';

  @override
  String get articleNotFound => 'News not found';

  @override
  String get articleNotFoundText => 'This article may have been changed.';

  @override
  String get articleAllNews => 'All the news';

  @override
  String get placeholderNotPorted => 'Not ported yet';

  @override
  String get placeholderText =>
      'This screen of the app is not written with funi yet (phase 1: the home and the news).';

  @override
  String get menuDescription => 'Every section of the app.';

  @override
  String get menuPlace => 'At Sylvora';

  @override
  String get menuActivities => 'Activities';

  @override
  String get menuAbout => 'About';

  @override
  String get menuLanguage => 'Language';

  @override
  String get languageAuto => 'Automatic';

  @override
  String get menuTheme => 'Theme';

  @override
  String get themeAuto => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get aboutPlace => ' is a ';

  @override
  String get aboutFictional => 'fictional';

  @override
  String get aboutDemo =>
      ' place: a funi demo, a UI written once in Dart and rendered by Flutter and by jaspr. Its news (in French) and its dates are made up. To start, read ';

  @override
  String get aboutFirstArticle => 'the seed library article';

  @override
  String get aboutEnd => ' (in French).';
}
