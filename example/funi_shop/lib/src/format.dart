/// The price of a home delivery, in cents.
const shopDeliveryPrice = 590;

/// The subtotal from which the home delivery is free, in cents.
const shopFreeDeliveryFrom = 4500;

/// [cents] in euros, as written in [language]: `€4.80` in English,
/// `4,80 €` (a no-break space) in French.
String formatPrice(int cents, String language) {
  final euros = cents ~/ 100;
  final rest = (cents % 100).toString().padLeft(2, '0');
  return language == 'fr' ? '$euros,$rest €' : '€$euros.$rest';
}
