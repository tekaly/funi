// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'playground_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class PlaygroundLocalizationsFr extends PlaygroundLocalizations {
  PlaygroundLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Terrain de jeu funi';

  @override
  String get tabWidgets => 'Widgets';

  @override
  String get tabColors => 'Couleurs';

  @override
  String get tabTypography => 'Typographie';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get back => 'Retour';

  @override
  String get homeTitle => 'Une app, deux rendus';

  @override
  String get homeText =>
      'Écrite une fois avec funi_ui, une api à la Flutter en Dart pur : Flutter la dessine sur chaque plateforme, jaspr la rend en html.';

  @override
  String homeRenderer(String renderer) {
    return 'Rendu par $renderer';
  }

  @override
  String homeTheme(String preset, String mode) {
    return 'Thème : $preset, $mode';
  }

  @override
  String get groupBasics => 'Les bases';

  @override
  String get groupLayout => 'Mise en page';

  @override
  String get groupScrolling => 'Défilement';

  @override
  String get groupMaterial => 'Material';

  @override
  String get groupState => 'État et contexte';

  @override
  String get demoText =>
      'Styles, alignement, débordement, texte riche avec un lien.';

  @override
  String get demoIcon =>
      'Les icônes Material de funi, leurs tailles et couleurs.';

  @override
  String get demoImage =>
      'Une ressource du paquet, les ajustements, une image réseau.';

  @override
  String get demoFlex =>
      'Alignements de Row et Column, Flexible, Expanded, Spacer.';

  @override
  String get demoBox => 'Center, SizedBox, Padding, IntrinsicHeight.';

  @override
  String get demoContainer =>
      'Couleurs, bordures, coins, ombres, dégradés, contraintes.';

  @override
  String get demoWrap => 'Des enfants répartis sur plusieurs lignes.';

  @override
  String get demoScroll => 'Une boîte dont le contenu défile.';

  @override
  String get demoList => 'Une liste construite à la demande, et une fixe.';

  @override
  String get demoScaffold =>
      'Le cadre d’un écran : barre d’app, corps, barre du bas, bouton.';

  @override
  String get demoMaterial => 'Élévations Material, zones tactiles, cartes.';

  @override
  String get demoListTile =>
      'Les lignes d’une liste : début, titre, sous-titre, fin.';

  @override
  String get demoDivider => 'Des lignes entre les contenus.';

  @override
  String get demoListenable => 'Un ValueNotifier et un ListenableBuilder.';

  @override
  String get demoTheme =>
      'Theme.of, un Theme autour d’une partie, une extension de thème.';

  @override
  String get demoMediaQuery => 'La luminosité de la plateforme.';

  @override
  String get demoLocalizations => 'La langue de l’app, les pluriels.';

  @override
  String get textStyles => 'Styles';

  @override
  String get textAlignment => 'Alignement';

  @override
  String get textOverflow => 'Débordement';

  @override
  String get textRich => 'Texte riche';

  @override
  String get sampleSentence => 'Portez ce vieux whisky au juge blond qui fume.';

  @override
  String get styleBold => 'Gras';

  @override
  String get styleItalic => 'Italique';

  @override
  String get styleUnderline => 'Souligné';

  @override
  String get styleColor => 'Dans la couleur primaire';

  @override
  String get styleBackground => 'Sur un fond';

  @override
  String get styleSpacing => 'Espacement des lettres';

  @override
  String get styleHeight =>
      'Une hauteur de ligne plus grande, sur un texte assez long pour prendre deux lignes.';

  @override
  String get longSentence =>
      'Une longue phrase qui ne tient pas sur une ligne, coupée par des points de suspension quand ses lignes s’épuisent, ici ou là.';

  @override
  String get richBefore => 'Un texte avec du ';

  @override
  String get richBold => 'gras';

  @override
  String get richMiddle => ', de l’';

  @override
  String get richItalic => 'italique';

  @override
  String get richAnd => ' et un ';

  @override
  String get richLink => 'lien à toucher';

  @override
  String get richAfter => '.';

  @override
  String linkTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le lien a été touché $count fois',
      one: 'Le lien a été touché une fois',
      zero: 'Le lien n’a pas encore été touché',
    );
    return '$_temp0';
  }

  @override
  String get iconAll => 'Toutes les icônes';

  @override
  String get iconSizes => 'Tailles';

  @override
  String get iconColors => 'Couleurs';

  @override
  String get imageAsset => 'Une ressource';

  @override
  String get imageFit => 'Ajustements';

  @override
  String get imageClip => 'Coins arrondis';

  @override
  String get imageNetwork => 'Une image réseau';

  @override
  String get imageNetworkNote =>
      'Un build Flutter web la lit avec fetch ; d’un hôte qui n’autorise pas la page (sans en-tête CORS), elle s’affiche dans un <img> html.';

  @override
  String get imageAlt => 'Des collines sous un soleil';

  @override
  String get containerColor => 'Couleur';

  @override
  String get containerBorder => 'Bordures et coins';

  @override
  String get containerShadow => 'Ombres';

  @override
  String get containerGradient => 'Dégradé';

  @override
  String get containerConstraints => 'Marge, retrait, contraintes';

  @override
  String get containerConstraintsText =>
      'Au moins 64 de haut, au plus 220 de large.';

  @override
  String get intrinsicShort => 'Court.';

  @override
  String get intrinsicLong =>
      'Un texte plus long : les deux boîtes prennent la hauteur de la plus haute.';

  @override
  String get wrapSpacing => 'Espacement';

  @override
  String get wrapAlignment => 'Alignement';

  @override
  String get wrapWords =>
      'Dart Flutter jaspr html css funi widgets thèmes routes langues';

  @override
  String get scrollText =>
      'Cette boîte fait 160 de haut et son texte est plus long : il défile. funi n’a pas d’arbre d’éléments à lui : chaque rendu héberge les widgets funi dans le sien, Flutter dans son arbre de widgets, jaspr dans son arbre de composants. Les mêmes méthodes build tournent des deux côtés. Un build Flutter est la cible hôte pour développer avec les outils de Flutter (hot reload, DevTools, le débogueur) ; un build jaspr est le html léger pour le web.';

  @override
  String listBuilderText(int count) {
    return '$count éléments, chacun construit quand il apparaît.';
  }

  @override
  String listItem(int number) {
    return 'Élément $number';
  }

  @override
  String get listFixed => 'Une liste fixe';

  @override
  String get listLazy => 'Une liste construite à la demande';

  @override
  String get scaffoldText =>
      'Cette page est un Scaffold : sa barre d’app, son corps, la barre du bas et le bouton rond en bas à droite.';

  @override
  String get scaffoldFrame => 'Le cadre';

  @override
  String fabTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le bouton a été touché $count fois',
      one: 'Le bouton a été touché une fois',
      zero: 'Touchez le bouton rond',
    );
    return '$_temp0';
  }

  @override
  String get appBars => 'Barres d’app';

  @override
  String get appBarTitle => 'Un titre';

  @override
  String get appBarCentered => 'Centré';

  @override
  String get add => 'Ajouter';

  @override
  String get materialElevation => 'Élévation';

  @override
  String get inkWell => 'Zone tactile';

  @override
  String inkTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Touchée $count fois',
      one: 'Touchée une fois',
      zero: 'Touchez la surface',
    );
    return '$_temp0';
  }

  @override
  String get cards => 'Cartes';

  @override
  String get cardDefault => 'Une carte';

  @override
  String get cardElevated => 'Élévation 4';

  @override
  String get cardColored => 'Une couleur et des coins carrés';

  @override
  String get tileTitle => 'Boîte de réception';

  @override
  String get tileSubtitle => '3 nouveaux messages';

  @override
  String get tileDense => 'Dense';

  @override
  String get tileThreeLine => 'Trois lignes';

  @override
  String get tileThreeLineSubtitle =>
      'Un sous-titre assez long pour avoir besoin de ses deux lignes, sous le titre de la ligne.';

  @override
  String get tileSelect => 'Touchez une ligne pour la choisir';

  @override
  String get tileDisabled => 'Désactivée';

  @override
  String get builtOnce => 'Ce texte est l’enfant : construit une fois.';

  @override
  String get counter => 'Un compteur';

  @override
  String get decrement => 'Moins';

  @override
  String get increment => 'Plus';

  @override
  String get themeOverride => 'Un Theme autour d’une partie';

  @override
  String get themeOverrideText =>
      'Sous ce Theme, les couleurs viennent d’une autre graine.';

  @override
  String get themeExtension => 'Une extension de thème';

  @override
  String get themeExtensionText =>
      'PlaygroundTokens, lus avec Theme.of(context).extension : les coins et les couleurs de la carte d’accueil du préréglage.';

  @override
  String get mediaQueryNote =>
      'Avec la luminosité automatique, l’app suit le mode sombre de l’appareil ou du navigateur.';

  @override
  String get localeNote => 'La langue se choisit dans les réglages.';

  @override
  String get plurals => 'Pluriels';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pommes',
      one: 'Une pomme',
      zero: 'Aucune pomme',
    );
    return '$_temp0';
  }

  @override
  String colorsText(String preset, String mode) {
    return 'Les couleurs du thème : $preset, $mode.';
  }

  @override
  String get typographyText => 'Les 15 styles du thème de texte.';

  @override
  String get typographySample => 'Voix ambiguë d’un cœur';

  @override
  String get settingsPreset => 'Thème';

  @override
  String get settingsMode => 'Luminosité';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsKept => 'Vos choix sont gardés sur cet appareil.';

  @override
  String get modeSystem => 'Automatique';

  @override
  String get modeLight => 'Clair';

  @override
  String get modeDark => 'Sombre';

  @override
  String get languageSystem => 'Automatique';

  @override
  String get presetBaseline => 'Référence';

  @override
  String get presetForest => 'Forêt';

  @override
  String get presetOcean => 'Océan';

  @override
  String get presetSunset => 'Couchant';

  @override
  String get presetGraphite => 'Graphite';

  @override
  String get groupInput => 'Saisie';

  @override
  String get demoButtons =>
      'Les boutons Material 3, leurs icônes, désactivés, les boutons icônes.';

  @override
  String get demoTextField =>
      'Les champs de texte : un libellé flottant, une indication, une aide ou une erreur, des icônes, un compteur, un mot de passe.';

  @override
  String get demoDropdownMenu =>
      'Un menu déroulant Material 3 : aussi large que son entrée la plus longue, un libellé, des icônes, une aide ou une erreur. Flutter montre son propre menu, html la liste du navigateur.';

  @override
  String get ddPickTitle => 'Un choix';

  @override
  String get ddCity => 'Ville';

  @override
  String get ddNone => 'Pas encore de ville choisie';

  @override
  String ddPicked(String city) {
    return 'Choisie : $city';
  }

  @override
  String get ddControllerTitle => 'Un contrôleur, une aide, une erreur';

  @override
  String get ddSize => 'Taille';

  @override
  String get ddSizeHelp => 'Comme sur l\'étiquette du vêtement';

  @override
  String get ddSizeError => 'Choisissez une taille';

  @override
  String get ddSizeSmall => 'Petite';

  @override
  String get ddSizeMedium => 'Moyenne';

  @override
  String get ddSizeLarge => 'Grande';

  @override
  String get ddSizeExtraLarge => 'Très grande';

  @override
  String get ddClear => 'Effacer';

  @override
  String get ddCheck => 'Vérifier';

  @override
  String get ddFilterTitle => 'Taper pour filtrer';

  @override
  String get ddFilterHint => 'Une ville';

  @override
  String get ddWidthsTitle => 'Largeurs';

  @override
  String get ddWidthFixed => 'Large de 240';

  @override
  String get ddWidthParent => 'La largeur de son parent';

  @override
  String get ddDisabledHint => 'Désactivé';

  @override
  String get demoToggles =>
      'Des cases à cocher, dont une à trois valeurs, et des interrupteurs.';

  @override
  String get demoForm =>
      'Un formulaire vérifié d\'un coup : chaque champ montre son erreur.';

  @override
  String get demoGesture =>
      'Appuis, doubles appuis et appuis longs sur n\'importe quel widget.';

  @override
  String get demoStack =>
      'Des widgets superposés : alignés, ou placés par leurs bords.';

  @override
  String get buttonKinds => 'Les sortes';

  @override
  String get buttonFilled => 'Plein';

  @override
  String get buttonTonal => 'Tonal';

  @override
  String get buttonElevated => 'Surélevé';

  @override
  String get buttonOutlined => 'Contour';

  @override
  String get buttonText => 'Texte';

  @override
  String buttonPresses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les boutons ont été appuyés $count fois',
      one: 'Un bouton a été appuyé une fois',
      zero: 'Appuyez sur un bouton',
    );
    return '$_temp0';
  }

  @override
  String get buttonIcons => 'Avec une icône';

  @override
  String get buttonAdd => 'Ajouter';

  @override
  String get buttonNext => 'Suivant';

  @override
  String get buttonIconButtons => 'Boutons icônes';

  @override
  String get buttonDisabled => 'Désactivés';

  @override
  String get fieldBorders => 'Les bordures';

  @override
  String get fieldUnderline => 'Souligné';

  @override
  String get fieldFilled => 'Rempli';

  @override
  String get fieldOutlined => 'Contour';

  @override
  String get fieldDecorations => 'La décoration';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldNameHint => 'Ada Lovelace';

  @override
  String get fieldNameHelper => 'Comme sur votre badge';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldEmailInvalid => 'Saisissez une adresse e-mail valide';

  @override
  String get fieldPassword => 'Mot de passe';

  @override
  String get fieldShow => 'Afficher le mot de passe';

  @override
  String get fieldHide => 'Masquer le mot de passe';

  @override
  String get fieldSearch => 'Rechercher';

  @override
  String get fieldMore => 'Plusieurs lignes, désactivé';

  @override
  String get fieldMessage => 'Message';

  @override
  String get fieldDisabled => 'Désactivé';

  @override
  String get fieldDisabledText => 'Texte en lecture seule';

  @override
  String get toggleCheckboxes => 'Cases à cocher';

  @override
  String get toggleNews => 'M\'envoyer les nouvelles';

  @override
  String get toggleTerms => 'J\'accepte les conditions';

  @override
  String get toggleSome => 'Certains (trois états)';

  @override
  String get toggleSwitches => 'Interrupteurs';

  @override
  String get toggleWifi => 'Wi-Fi';

  @override
  String get toggleBluetooth => 'Bluetooth';

  @override
  String get formContact => 'Un formulaire de contact';

  @override
  String get formRequired => 'Obligatoire';

  @override
  String get formConsent => 'J\'accepte d\'être recontacté';

  @override
  String get formConsentRequired => 'Veuillez d\'abord accepter';

  @override
  String get formSend => 'Envoyer';

  @override
  String get formReset => 'Effacer';

  @override
  String formSent(String name) {
    return 'Envoyé, merci $name !';
  }

  @override
  String get gestureBox => 'Une boîte';

  @override
  String get gestureTap => 'Appui';

  @override
  String get gestureDoubleTap => 'Double appui';

  @override
  String get gestureLongPress => 'Appui long';

  @override
  String get gestureHint => 'Appuyez, deux fois, ou longtemps';

  @override
  String get stackBadge => 'Une pastille';

  @override
  String get stackCaption => 'Une légende sur une image';

  @override
  String get stackCaptionText => 'Placée par ses bords';

  @override
  String get demoLayoutBuilder =>
      'Un widget construit selon la place que lui donne son parent, pas selon la fenêtre : la même carte sur toute la largeur et dans une boîte étroite.';

  @override
  String get layoutBuilderWidths => 'La même carte, deux largeurs';

  @override
  String get layoutBuilderCardTitle => 'Troc de graines';

  @override
  String get layoutBuilderCardText =>
      'Chaque premier samedi, apportez vos graines et repartez avec d\'autres.';

  @override
  String layoutBuilderSideBySide(int width) {
    return '$width px de large : côte à côte';
  }

  @override
  String layoutBuilderStacked(int width) {
    return '$width px de large : l\'image au-dessus du texte';
  }

  @override
  String get layoutBuilderConstraints => 'Les contraintes reçues';

  @override
  String get layoutBuilderResizeNote =>
      'Redimensionnez la fenêtre : le builder est rappelé avec la nouvelle largeur.';

  @override
  String get layoutBuilderHtml => 'En html : une approximation';

  @override
  String get layoutBuilderHtmlText =>
      'Flutter donne les contraintes exactes. Une page html mesure la boîte une fois mise en page, puis la reconstruit : elle ne donne que la largeur (maxHeight y est toujours infini). Une page rendue sur le serveur ne peut pas s\'en servir : le serveur n\'a pas de boîte à mesurer, il construit pour une fenêtre supposée de 800 px, les moteurs de recherche lisent cette mise en page, et la page saute quand son script démarre sur un téléphone. Mettez en page une page indexée avec ResponsiveGrid, Wrap ou Expanded.';

  @override
  String get demoRegistration =>
      'Un formulaire d\'inscription comme en demande un événement : un contact et une adresse que le navigateur remplit, des listes déroulantes, des boutons radio, des pastilles, des lignes avec une case ou un interrupteur.';

  @override
  String get regContact => 'Contact';

  @override
  String get regAutofillNote =>
      'AutofillGroup, autofillHints : le navigateur ou l\'appareil propose le nom, l\'e-mail, le téléphone et l\'adresse enregistrés.';

  @override
  String get regFirstName => 'Prénom';

  @override
  String get regLastName => 'Nom';

  @override
  String get regPhone => 'Téléphone';

  @override
  String get regPhoneInvalid => 'Saisissez un numéro de téléphone valide';

  @override
  String get regOrganization => 'Organisation (facultatif)';

  @override
  String get regBirthday => 'Date de naissance';

  @override
  String get regBirthdayHint => 'AAAA-MM-JJ';

  @override
  String get regBirthdayInvalid => 'Utilisez le format AAAA-MM-JJ';

  @override
  String get regBirthdayPick => 'Choisir la date';

  @override
  String get regAddress => 'Adresse';

  @override
  String get regStreet => 'Rue et numéro';

  @override
  String get regPostalCode => 'Code postal';

  @override
  String get regCity => 'Ville';

  @override
  String get regCountry => 'Pays';

  @override
  String get regCountryBe => 'Belgique';

  @override
  String get regCountryCa => 'Canada';

  @override
  String get regCountryFr => 'France';

  @override
  String get regCountryDe => 'Allemagne';

  @override
  String get regCountryCh => 'Suisse';

  @override
  String get regCountryUk => 'Royaume-Uni';

  @override
  String get regStay => 'Votre séjour';

  @override
  String get regRole => 'Rôle';

  @override
  String get regRoleHint => 'Choisissez un rôle';

  @override
  String get regRoleVolunteer => 'Bénévole';

  @override
  String get regRoleArtist => 'Artiste';

  @override
  String get regRoleTechnician => 'Technique';

  @override
  String get regRoleGuest => 'Invité';

  @override
  String get regDays => 'Jours de présence';

  @override
  String get regDayFri => 'Vendredi';

  @override
  String get regDaySat => 'Samedi';

  @override
  String get regDaySun => 'Dimanche';

  @override
  String get regMeals => 'Repas';

  @override
  String regMealLunch(String day) {
    return '$day midi';
  }

  @override
  String regMealDinner(String day) {
    return '$day soir';
  }

  @override
  String get regMealsNone => 'Choisissez d\'abord vos jours';

  @override
  String get regArrival => 'Arrivée';

  @override
  String get regArrivalDay => 'Jour';

  @override
  String get regArrivalDayHelp => 'Jour d\'arrivée';

  @override
  String get regArrivalDayPick => 'Choisir le jour';

  @override
  String get regArrivalDayNote => 'Un de vos jours';

  @override
  String get regArrivalTime => 'Heure';

  @override
  String get regArrivalTimeHelp => 'Heure d\'arrivée';

  @override
  String get regArrivalTimePick => 'Choisir l\'heure';

  @override
  String get regSize => 'Taille de t-shirt';

  @override
  String get regTransport => 'Comment venez-vous ?';

  @override
  String get regTransportCar => 'En voiture';

  @override
  String get regTransportCarNote =>
      'Les places libres peuvent être proposées aux autres bénévoles';

  @override
  String get regTransportTrain => 'En train';

  @override
  String get regTransportBike => 'À vélo';

  @override
  String get regTransportOther => 'Autrement';

  @override
  String get regTransportOtherLabel => 'Lequel ?';

  @override
  String get regChoiceRequired => 'Choisissez une réponse';

  @override
  String get regGuests => 'Personnes qui vous accompagnent';

  @override
  String regGuestsRange(int min, int max) {
    return 'Un nombre de $min à $max';
  }

  @override
  String get regFood => 'Alimentation et santé';

  @override
  String get regDiets => 'Régime alimentaire';

  @override
  String get regDietVegetarian => 'Végétarien';

  @override
  String get regDietVegan => 'Végan';

  @override
  String get regDietGlutenFree => 'Sans gluten';

  @override
  String get regDietNoPork => 'Sans porc';

  @override
  String get regHealth => 'Allergies, informations de santé (facultatif)';

  @override
  String get regHealthConsent =>
      'J\'accepte que ces informations de santé soient conservées pour l\'événement';

  @override
  String get regHealthConsentNote =>
      'Demandé car vous avez indiqué un régime ou une information de santé';

  @override
  String get regPreferences => 'Préférences';

  @override
  String get regTasks => 'Je peux aider pour';

  @override
  String get regTaskBar => 'Le bar';

  @override
  String get regTaskWelcome => 'L\'accueil';

  @override
  String get regTaskSetup => 'Le montage';

  @override
  String get regTaskCleanup => 'Le rangement';

  @override
  String get regSchedule => 'M\'envoyer mon planning par e-mail';

  @override
  String get regScheduleNote => 'Une semaine avant l\'événement';

  @override
  String get regSharePhone => 'Partager mon numéro avec mon équipe';

  @override
  String get regNote => 'Un mot pour l\'organisation';

  @override
  String get regCharter => 'J\'ai lu et j\'accepte la charte des bénévoles';

  @override
  String get regSubmit => 'S\'inscrire';

  @override
  String get regFix => 'Des réponses manquent ou sont incorrectes';

  @override
  String regDone(String name) {
    return 'Inscription enregistrée, merci $name !';
  }

  @override
  String get regRecap => 'Ce qui a été envoyé';

  @override
  String get regYes => 'Oui';

  @override
  String get regNo => 'Non';
}
