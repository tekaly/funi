// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'shop_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class ShopLocalizationsFr extends ShopLocalizations {
  ShopLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTagline => 'Épicerie du verger';

  @override
  String get otherLanguage => 'EN';

  @override
  String get otherLanguageCode => 'en';

  @override
  String get otherLanguageName => 'English';

  @override
  String get cartTooltip => 'Panier';

  @override
  String get heroTitle => 'De notre verger à votre table';

  @override
  String get heroText =>
      'Confitures, jus et miel d\'un verger qui n\'existe pas : une boutique de démonstration écrite une fois avec funi, montrée par Flutter ou en html.';

  @override
  String get categoryAll => 'Tout';

  @override
  String get categorySpreads => 'À tartiner';

  @override
  String get categoryDrinks => 'Boissons';

  @override
  String get categoryPantry => 'Épicerie';

  @override
  String fromPrice(String price) {
    return 'À partir de $price';
  }

  @override
  String get backToShop => 'Retour à la boutique';

  @override
  String get format => 'Format';

  @override
  String get quantity => 'Quantité';

  @override
  String get addToCart => 'Ajouter au panier';

  @override
  String added(String item) {
    return 'Ajouté au panier : $item';
  }

  @override
  String get viewCart => 'Voir le panier';

  @override
  String get cartTitle => 'Votre panier';

  @override
  String get cartEmpty => 'Votre panier est vide.';

  @override
  String get decrease => 'Un de moins';

  @override
  String get increase => 'Un de plus';

  @override
  String get removeLine => 'Retirer';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get shipping => 'Livraison';

  @override
  String get total => 'Total';

  @override
  String get shippingAtCheckout => 'Choisie à la commande';

  @override
  String shippingNote(String price, String free) {
    return 'Retrait gratuit au verger, ou livraison à domicile pour $price, offerte dès $free.';
  }

  @override
  String get checkout => 'Commander';

  @override
  String get checkoutTitle => 'Votre commande';

  @override
  String get demoNote =>
      'Une boutique de démonstration : aucune commande n\'est envoyée, rien n\'est payé.';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldStreet => 'Rue et numéro';

  @override
  String get fieldPostalCode => 'Code postal';

  @override
  String get fieldCity => 'Ville';

  @override
  String get required => 'Obligatoire';

  @override
  String get emailInvalid => 'Adresse e-mail invalide';

  @override
  String get deliveryTitle => 'Livraison';

  @override
  String get pickup => 'Retrait au verger';

  @override
  String get pickupDetail => 'Gratuit, le samedi matin';

  @override
  String get homeDelivery => 'Livraison à domicile';

  @override
  String homeDeliveryDetail(String price, String free) {
    return '$price, offerte dès $free';
  }

  @override
  String get free => 'Offerte';

  @override
  String get placeOrder => 'Passer la commande';

  @override
  String thanksTitle(String name) {
    return 'Merci, $name !';
  }

  @override
  String get thanksDemo =>
      'C\'était une démonstration : rien n\'a été envoyé, rien n\'a été payé.';

  @override
  String get thanksNone => 'Pas encore de commande.';

  @override
  String get footer =>
      'Brumaverger est une boutique imaginaire : une démo de funi, le même code Dart montré par Flutter ou en html.';

  @override
  String lineItem(String quantity, String name, String format) {
    return '$quantity × $name, $format';
  }
}
