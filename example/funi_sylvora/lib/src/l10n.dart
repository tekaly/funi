import 'package:funi_ui/funi_ui_material.dart';

import '../l10n/sylvora_localizations.dart';
import 'navigation.dart';

export '../l10n/sylvora_localizations.dart';

/// The messages of the app (`dart run tool/gen_l10n.dart` after an ARB
/// change).
extension SylvoraL10nContext on BuildContext {
  /// The messages in the language of the app.
  SylvoraLocalizations get l10n => SylvoraLocalizations.of(this);
}

/// The languages the menu offers, with their own names.
const sylvoraLanguages = {'fr': 'Français', 'en': 'English'};

/// The labels of the tabs and screens.
extension SylvoraL10nLabels on SylvoraLocalizations {
  /// The label of [tab] in the bottom bar.
  String tabLabel(SylvoraTab tab) => switch (tab) {
    SylvoraTab.home => tabHome,
    SylvoraTab.news => tabNews,
    SylvoraTab.agenda => tabAgenda,
    SylvoraTab.place => tabPlace,
    SylvoraTab.visit => tabVisit,
    SylvoraTab.menu => tabMenu,
  };

  /// The title of a screen not written yet, by its url ([route] title when
  /// unknown).
  String placeholderTitle(SylvoraRoute route) => switch (route.id) {
    'agenda' => screenAgenda,
    'le-lieu' => screenPlace,
    'venir' => screenVisit,
    'ateliers' => screenWorkshops,
    'residences' => screenResidencies,
    'soutenir' => screenSupport,
    'notifications' => notifications,
    _ => route.title,
  };
}
