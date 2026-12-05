// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'sylvora_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class SylvoraLocalizationsFr extends SylvoraLocalizations {
  SylvoraLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appSubtitle => 'Jardin • Ateliers • Résidences';

  @override
  String get refreshNews => 'Actualiser les publications';

  @override
  String get notifications => 'Notifications';

  @override
  String get loading => 'Chargement…';

  @override
  String get loadError =>
      'Les publications sont indisponibles ; vérifiez la connexion.';

  @override
  String get retry => 'Réessayer';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabNews => 'Actus';

  @override
  String get tabAgenda => 'Agenda';

  @override
  String get tabPlace => 'Le lieu';

  @override
  String get tabVisit => 'Venir';

  @override
  String get tabMenu => 'Menu';

  @override
  String get homeQuickAccess => 'Accès rapides';

  @override
  String get homeHeadlines => 'À la une';

  @override
  String get homeNextDates => 'Les prochaines dates';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get screenNews => 'Actualités';

  @override
  String get screenNewsSubtitle => 'Les nouvelles du lieu';

  @override
  String get screenCalendar => 'Calendrier';

  @override
  String get screenAgenda => 'Agenda';

  @override
  String get screenCalendarSubtitle => 'Concerts, ateliers, sorties';

  @override
  String get screenPlace => 'Le lieu';

  @override
  String get screenPlaceSubtitle => 'Jardin, ateliers, cantine';

  @override
  String get screenVisit => 'Venir';

  @override
  String get screenVisitSubtitle => 'Horaires et accès';

  @override
  String get screenWorkshops => 'Les ateliers';

  @override
  String get screenWorkshopsSubtitle => 'Bois, céramique, réparation';

  @override
  String get screenResidencies => 'Résidences';

  @override
  String get screenResidenciesSubtitle => 'Des artistes accueillis au lieu';

  @override
  String get screenSupport => 'Soutenir le lieu';

  @override
  String get screenSupportSubtitle => 'Bénévolat et dons';

  @override
  String get screenRooms => 'Location de salles';

  @override
  String get screenRoomsSubtitle => 'Bientôt dans l’application';

  @override
  String get helpChip => 'Nature et culture';

  @override
  String get helpTitle => 'Envie de passer ?\nLe lieu est ouvert.';

  @override
  String get helpText =>
      'Un jardin partagé, des ateliers, des artistes en résidence et une cantine, dans une ancienne filature au bord de la rivière.';

  @override
  String get helpAgenda => 'Voir l’agenda';

  @override
  String get helpVisit => 'Comment venir';

  @override
  String get readArticle => 'Lire l’article';

  @override
  String get newsDefaultTag => 'Actualité';

  @override
  String coverLabel(String title) {
    return 'Illustration de $title';
  }

  @override
  String get eventPlaceUnknown => 'Lieu non communiqué';

  @override
  String eventUntil(String date) {
    return 'jusqu’au $date';
  }

  @override
  String get back => 'Retour';

  @override
  String get footer =>
      'Application Sylvora • Une démo de funi : le lieu et ses actualités sont imaginaires.';

  @override
  String get newsDescription =>
      'Les nouvelles de Sylvora, tiers-lieu nature et culture.';

  @override
  String get newsDemoNotice =>
      'Une démo de funi : Sylvora est un lieu imaginaire, ses actualités et ses dates sont fictives.';

  @override
  String get newsAllTags => 'Toutes';

  @override
  String get newsNoResult => 'Aucun résultat';

  @override
  String get newsNoResultText => 'Sélectionnez une autre catégorie.';

  @override
  String get articleNotFound => 'Actualité introuvable';

  @override
  String get articleNotFoundText =>
      'Cette publication a peut-être été modifiée.';

  @override
  String get articleAllNews => 'Toutes les actualités';

  @override
  String get placeholderNotPorted => 'Pas encore porté';

  @override
  String get placeholderText =>
      'Cet écran de l’application n’est pas encore écrit avec funi (phase 1 : l’accueil et les actualités).';

  @override
  String get menuDescription => 'Toutes les rubriques de l’application.';

  @override
  String get menuPlace => 'À Sylvora';

  @override
  String get menuActivities => 'Activités';

  @override
  String get menuAbout => 'À propos';

  @override
  String get menuLanguage => 'Langue';

  @override
  String get languageAuto => 'Automatique';

  @override
  String get menuTheme => 'Thème';

  @override
  String get themeAuto => 'Automatique';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get aboutPlace => ' est un lieu ';

  @override
  String get aboutFictional => 'imaginaire';

  @override
  String get aboutDemo =>
      ' : une démo de funi, une interface écrite une fois en Dart et rendue par Flutter et par jaspr. Ses actualités et ses dates sont fictives. Pour commencer, lisez ';

  @override
  String get aboutFirstArticle => 'l’article de la grainothèque';

  @override
  String get aboutEnd => '.';
}
