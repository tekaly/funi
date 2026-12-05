import 'package:funi_ui/funi_ui_material.dart';

import '../l10n/shop_localizations.dart';
import 'catalog.dart';

export '../l10n/shop_localizations.dart';

/// The messages of the shop (`dart run tool/gen_l10n.dart` after an ARB
/// change).
extension ShopL10nContext on BuildContext {
  /// The messages in the language of the app.
  ShopLocalizations get l10n => ShopLocalizations.of(this);

  /// The language of the app, `en` or `fr`: the one of the product texts.
  String get shopLanguage => l10n.localeName;
}

/// The languages of the shop, with their own names.
const shopLanguages = {'en': 'English', 'fr': 'Français'};

/// The labels of the aisles.
extension ShopL10nLabels on ShopLocalizations {
  /// The label of [category], every product when null.
  String categoryLabel(ShopCategory? category) => switch (category) {
    null => categoryAll,
    ShopCategory.spreads => categorySpreads,
    ShopCategory.drinks => categoryDrinks,
    ShopCategory.pantry => categoryPantry,
  };
}
