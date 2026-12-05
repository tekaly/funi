import 'dart:async';

import 'package:funi_ui/funi_ui_material.dart';
import 'package:intl/intl.dart' as intl;

import 'shop_localizations_en.dart';
import 'shop_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ShopLocalizations
/// returned by `ShopLocalizations.of(context)`.
///
/// Applications need to include `ShopLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/shop_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ShopLocalizations.localizationsDelegates,
///   supportedLocales: ShopLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ShopLocalizations.supportedLocales
/// property.
abstract class ShopLocalizations {
  ShopLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ShopLocalizations of(BuildContext context) {
    return Localizations.of<ShopLocalizations>(context, ShopLocalizations)!;
  }

  static const LocalizationsDelegate<ShopLocalizations> delegate =
      _ShopLocalizationsDelegate();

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
    Locale('en'),
    Locale('fr'),
  ];

  /// Under the name of the shop.
  ///
  /// In en, this message translates to:
  /// **'Orchard pantry'**
  String get appTagline;

  /// The button switching to the other language.
  ///
  /// In en, this message translates to:
  /// **'FR'**
  String get otherLanguage;

  /// The code of the other language.
  ///
  /// In en, this message translates to:
  /// **'fr'**
  String get otherLanguageCode;

  /// The name of the other language, its tooltip.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get otherLanguageName;

  /// The tooltip of the cart button.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTooltip;

  /// The title of the catalog.
  ///
  /// In en, this message translates to:
  /// **'From our orchard to your table'**
  String get heroTitle;

  /// The text of the catalog.
  ///
  /// In en, this message translates to:
  /// **'Jams, juices and honey from an orchard that does not exist: a demo shop written once with funi, shown by Flutter or as html.'**
  String get heroText;

  /// The chip of every category.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// A category of products.
  ///
  /// In en, this message translates to:
  /// **'Spreads'**
  String get categorySpreads;

  /// A category of products.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get categoryDrinks;

  /// A category of products.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get categoryPantry;

  /// The lowest price of a product.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String fromPrice(String price);

  /// A button back to the catalog.
  ///
  /// In en, this message translates to:
  /// **'Back to the shop'**
  String get backToShop;

  /// The label of the format menu.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// The label of the quantity menu.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// The button of the product page.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// After a product is added.
  ///
  /// In en, this message translates to:
  /// **'Added to your cart: {item}'**
  String added(String item);

  /// A button to the cart.
  ///
  /// In en, this message translates to:
  /// **'View the cart'**
  String get viewCart;

  /// The title of the cart.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get cartTitle;

  /// An empty cart.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty.'**
  String get cartEmpty;

  /// The tooltip of the minus button.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get decrease;

  /// The tooltip of the plus button.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get increase;

  /// The tooltip of the remove button.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLine;

  /// A line of the totals.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// A line of the totals.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get shipping;

  /// A line of the totals.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// The delivery in the cart.
  ///
  /// In en, this message translates to:
  /// **'Chosen at checkout'**
  String get shippingAtCheckout;

  /// Under the totals of the cart.
  ///
  /// In en, this message translates to:
  /// **'Free pickup at the orchard, or home delivery for {price}, free from {free}.'**
  String shippingNote(String price, String free);

  /// The button of the cart.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// The title of the checkout.
  ///
  /// In en, this message translates to:
  /// **'Your order'**
  String get checkoutTitle;

  /// The note of the checkout.
  ///
  /// In en, this message translates to:
  /// **'A demo shop: no order is sent, nothing is paid.'**
  String get demoNote;

  /// A field of the checkout.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// A field of the checkout.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// A field of the checkout.
  ///
  /// In en, this message translates to:
  /// **'Street and number'**
  String get fieldStreet;

  /// A field of the checkout.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get fieldPostalCode;

  /// A field of the checkout.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get fieldCity;

  /// The error of an empty field.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// The error of an email field.
  ///
  /// In en, this message translates to:
  /// **'Not an email address'**
  String get emailInvalid;

  /// A section of the checkout.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryTitle;

  /// A way of delivery.
  ///
  /// In en, this message translates to:
  /// **'Pickup at the orchard'**
  String get pickup;

  /// Under the pickup.
  ///
  /// In en, this message translates to:
  /// **'Free, on Saturday mornings'**
  String get pickupDetail;

  /// A way of delivery.
  ///
  /// In en, this message translates to:
  /// **'Home delivery'**
  String get homeDelivery;

  /// Under the home delivery.
  ///
  /// In en, this message translates to:
  /// **'{price}, free from {free}'**
  String homeDeliveryDetail(String price, String free);

  /// A delivery that costs nothing.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// The button of the checkout.
  ///
  /// In en, this message translates to:
  /// **'Place the order'**
  String get placeOrder;

  /// The title of the confirmation.
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}!'**
  String thanksTitle(String name);

  /// The text of the confirmation.
  ///
  /// In en, this message translates to:
  /// **'This was a demo: nothing was sent, nothing was paid.'**
  String get thanksDemo;

  /// The confirmation without an order.
  ///
  /// In en, this message translates to:
  /// **'No order yet.'**
  String get thanksNone;

  /// The footer of every page.
  ///
  /// In en, this message translates to:
  /// **'Brumaverger is a fictional shop: a demo of funi, the same Dart code shown by Flutter or as html.'**
  String get footer;

  /// A line of an order.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {name}, {format}'**
  String lineItem(String quantity, String name, String format);
}

class _ShopLocalizationsDelegate
    extends LocalizationsDelegate<ShopLocalizations> {
  const _ShopLocalizationsDelegate();

  @override
  Future<ShopLocalizations> load(Locale locale) {
    return SynchronousFuture<ShopLocalizations>(
      lookupShopLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_ShopLocalizationsDelegate old) => false;
}

ShopLocalizations lookupShopLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ShopLocalizationsEn();
    case 'fr':
      return ShopLocalizationsFr();
  }

  throw FlutterError(
    'ShopLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
