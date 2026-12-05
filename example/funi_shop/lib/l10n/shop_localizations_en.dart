// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'shop_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ShopLocalizationsEn extends ShopLocalizations {
  ShopLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Orchard pantry';

  @override
  String get otherLanguage => 'FR';

  @override
  String get otherLanguageCode => 'fr';

  @override
  String get otherLanguageName => 'Français';

  @override
  String get cartTooltip => 'Cart';

  @override
  String get heroTitle => 'From our orchard to your table';

  @override
  String get heroText =>
      'Jams, juices and honey from an orchard that does not exist: a demo shop written once with funi, shown by Flutter or as html.';

  @override
  String get categoryAll => 'All';

  @override
  String get categorySpreads => 'Spreads';

  @override
  String get categoryDrinks => 'Drinks';

  @override
  String get categoryPantry => 'Pantry';

  @override
  String fromPrice(String price) {
    return 'From $price';
  }

  @override
  String get backToShop => 'Back to the shop';

  @override
  String get format => 'Format';

  @override
  String get quantity => 'Quantity';

  @override
  String get addToCart => 'Add to cart';

  @override
  String added(String item) {
    return 'Added to your cart: $item';
  }

  @override
  String get viewCart => 'View the cart';

  @override
  String get cartTitle => 'Your cart';

  @override
  String get cartEmpty => 'Your cart is empty.';

  @override
  String get decrease => 'One less';

  @override
  String get increase => 'One more';

  @override
  String get removeLine => 'Remove';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get shipping => 'Delivery';

  @override
  String get total => 'Total';

  @override
  String get shippingAtCheckout => 'Chosen at checkout';

  @override
  String shippingNote(String price, String free) {
    return 'Free pickup at the orchard, or home delivery for $price, free from $free.';
  }

  @override
  String get checkout => 'Checkout';

  @override
  String get checkoutTitle => 'Your order';

  @override
  String get demoNote => 'A demo shop: no order is sent, nothing is paid.';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldStreet => 'Street and number';

  @override
  String get fieldPostalCode => 'Postal code';

  @override
  String get fieldCity => 'City';

  @override
  String get required => 'Required';

  @override
  String get emailInvalid => 'Not an email address';

  @override
  String get deliveryTitle => 'Delivery';

  @override
  String get pickup => 'Pickup at the orchard';

  @override
  String get pickupDetail => 'Free, on Saturday mornings';

  @override
  String get homeDelivery => 'Home delivery';

  @override
  String homeDeliveryDetail(String price, String free) {
    return '$price, free from $free';
  }

  @override
  String get free => 'Free';

  @override
  String get placeOrder => 'Place the order';

  @override
  String thanksTitle(String name) {
    return 'Thank you, $name!';
  }

  @override
  String get thanksDemo =>
      'This was a demo: nothing was sent, nothing was paid.';

  @override
  String get thanksNone => 'No order yet.';

  @override
  String get footer =>
      'Brumaverger is a fictional shop: a demo of funi, the same Dart code shown by Flutter or as html.';

  @override
  String lineItem(String quantity, String name, String format) {
    return '$quantity × $name, $format';
  }
}
