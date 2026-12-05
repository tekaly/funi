import 'package:meta/meta.dart';

import 'foundation.dart';

/// A range of a text, as a Flutter `TextSelection`: from [baseOffset] to
/// [extentOffset] (collapsed, a cursor, when they are equal; -1 for none).
@immutable
class TextSelection {
  /// Creates a selection.
  const TextSelection({required this.baseOffset, required this.extentOffset});

  /// A cursor at [offset].
  const TextSelection.collapsed({required int offset})
    : baseOffset = offset,
      extentOffset = offset;

  /// Where the selection started.
  final int baseOffset;

  /// Where the selection ends (the cursor).
  final int extentOffset;

  /// The smaller offset.
  int get start => baseOffset < extentOffset ? baseOffset : extentOffset;

  /// The larger offset.
  int get end => baseOffset < extentOffset ? extentOffset : baseOffset;

  /// Whether it is in a text (not -1).
  bool get isValid => start >= 0 && end >= 0;

  /// Whether it is a cursor.
  bool get isCollapsed => baseOffset == extentOffset;

  @override
  bool operator ==(Object other) =>
      other is TextSelection &&
      other.baseOffset == baseOffset &&
      other.extentOffset == extentOffset;

  @override
  int get hashCode => Object.hash(baseOffset, extentOffset);

  @override
  String toString() => 'TextSelection($baseOffset, $extentOffset)';
}

/// The text of a field and its selection, as a Flutter `TextEditingValue`.
@immutable
class TextEditingValue {
  /// Creates a value.
  const TextEditingValue({
    this.text = '',
    this.selection = const TextSelection.collapsed(offset: -1),
  });

  /// An empty value.
  static const empty = TextEditingValue();

  /// The text.
  final String text;

  /// The selection, or the cursor.
  final TextSelection selection;

  /// A copy of this value with the given fields replaced.
  TextEditingValue copyWith({String? text, TextSelection? selection}) =>
      TextEditingValue(
        text: text ?? this.text,
        selection: selection ?? this.selection,
      );

  @override
  bool operator ==(Object other) =>
      other is TextEditingValue &&
      other.text == text &&
      other.selection == selection;

  @override
  int get hashCode => Object.hash(text, selection);

  @override
  String toString() => 'TextEditingValue($text, $selection)';
}

/// The text of a text field, as a Flutter `TextEditingController`: read
/// [text], set it, listen to its changes. The renderers keep the native
/// field and the controller in step, both ways.
class TextEditingController extends ValueNotifier<TextEditingValue> {
  /// A controller of [text].
  TextEditingController({String? text})
    : super(
        text == null ? TextEditingValue.empty : TextEditingValue(text: text),
      );

  /// A controller of [value].
  TextEditingController.fromValue(TextEditingValue? value)
    : super(value ?? TextEditingValue.empty);

  /// The text of the field.
  String get text => value.text;

  /// Replaces the text (the selection is reset, as Flutter's).
  set text(String newText) {
    value = value.copyWith(
      text: newText,
      selection: const TextSelection.collapsed(offset: -1),
    );
  }

  /// The selection of the field.
  TextSelection get selection => value.selection;

  set selection(TextSelection newSelection) {
    value = value.copyWith(selection: newSelection);
  }

  /// Empties the field.
  void clear() {
    value = const TextEditingValue(
      selection: TextSelection.collapsed(offset: 0),
    );
  }
}

/// The kind of text a field takes, for the keyboard of the device, as a
/// Flutter `TextInputType`; on the web, the `type` and `inputmode` of the
/// input.
@immutable
class TextInputType {
  const TextInputType._(this.index) : signed = null, decimal = null;

  /// A number, signed and with decimals or not.
  const TextInputType.numberWithOptions({
    bool this.signed = false,
    bool this.decimal = false,
  }) : index = 2;

  /// Its index in [values].
  final int index;

  /// A number with a sign.
  final bool? signed;

  /// A number with decimals.
  final bool? decimal;

  /// Any text.
  static const text = TextInputType._(0);

  /// Text of several lines.
  static const multiline = TextInputType._(1);

  /// A number.
  static const number = TextInputType.numberWithOptions();

  /// A phone number.
  static const phone = TextInputType._(3);

  /// A date and time.
  static const datetime = TextInputType._(4);

  /// An email address.
  static const emailAddress = TextInputType._(5);

  /// A url.
  static const url = TextInputType._(6);

  /// A password shown as typed.
  static const visiblePassword = TextInputType._(7);

  /// A person's name.
  static const name = TextInputType._(8);

  /// A postal address.
  static const streetAddress = TextInputType._(9);

  /// No keyboard.
  static const none = TextInputType._(10);

  /// A search on the web.
  static const webSearch = TextInputType._(11);

  /// The types, by [index].
  static const values = [
    text,
    multiline,
    number,
    phone,
    datetime,
    emailAddress,
    url,
    visiblePassword,
    name,
    streetAddress,
    none,
    webSearch,
  ];

  static const _names = [
    'text',
    'multiline',
    'number',
    'phone',
    'datetime',
    'emailAddress',
    'url',
    'visiblePassword',
    'name',
    'address',
    'none',
    'webSearch',
  ];

  @override
  bool operator ==(Object other) =>
      other is TextInputType &&
      other.index == index &&
      other.signed == signed &&
      other.decimal == decimal;

  @override
  int get hashCode => Object.hash(index, signed, decimal);

  @override
  String toString() =>
      'TextInputType(name: TextInputType.${_names[index]}, '
      'signed: $signed, decimal: $decimal)';
}

/// The action key of the keyboard of a field, as a Flutter
/// `TextInputAction`; on the web, its `enterkeyhint`.
enum TextInputAction {
  /// The platform's default.
  unspecified,

  /// No action.
  none,

  /// Done: the keyboard closes.
  done,

  /// Go to the target of the text.
  go,

  /// Search.
  search,

  /// Send.
  send,

  /// The next field takes the focus.
  next,

  /// The previous field takes the focus.
  previous,

  /// Continue.
  continueAction,

  /// Join.
  join,

  /// Route.
  route,

  /// An emergency call.
  emergencyCall,

  /// A new line.
  newline,
}

/// The capital letters a keyboard proposes, as a Flutter
/// `TextCapitalization`; on the web, `autocapitalize`.
enum TextCapitalization {
  /// The first letter of each word.
  words,

  /// The first letter of each sentence.
  sentences,

  /// Every letter.
  characters,

  /// None.
  none,
}

/// The kinds of values a platform fills in (a saved email, an address, a
/// password), as Flutter's `AutofillHints`: the same names and values. On
/// the web they become `autocomplete` tokens ([autofillHintHtmlToken]).
abstract final class AutofillHints {
  /// A city.
  static const addressCity = 'addressCity';

  /// A city and its state or region.
  static const addressCityAndState = 'addressCityAndState';

  /// A state, a region or a province.
  static const addressState = 'addressState';

  /// A full birth date.
  static const birthday = 'birthday';

  /// The day of a birth date.
  static const birthdayDay = 'birthdayDay';

  /// The month of a birth date.
  static const birthdayMonth = 'birthdayMonth';

  /// The year of a birth date.
  static const birthdayYear = 'birthdayYear';

  /// A country code (ISO 3166-1 alpha-2).
  static const countryCode = 'countryCode';

  /// A country name.
  static const countryName = 'countryName';

  /// The expiration date of a payment card.
  static const creditCardExpirationDate = 'creditCardExpirationDate';

  /// The expiration day of a payment card.
  static const creditCardExpirationDay = 'creditCardExpirationDay';

  /// The expiration month of a payment card.
  static const creditCardExpirationMonth = 'creditCardExpirationMonth';

  /// The expiration year of a payment card.
  static const creditCardExpirationYear = 'creditCardExpirationYear';

  /// The last name on a payment card.
  static const creditCardFamilyName = 'creditCardFamilyName';

  /// The first name on a payment card.
  static const creditCardGivenName = 'creditCardGivenName';

  /// The middle name on a payment card.
  static const creditCardMiddleName = 'creditCardMiddleName';

  /// The full name on a payment card.
  static const creditCardName = 'creditCardName';

  /// The number of a payment card.
  static const creditCardNumber = 'creditCardNumber';

  /// The security code of a payment card.
  static const creditCardSecurityCode = 'creditCardSecurityCode';

  /// The type of a payment card.
  static const creditCardType = 'creditCardType';

  /// An email address.
  static const email = 'email';

  /// A last name.
  static const familyName = 'familyName';

  /// A street address, on several lines.
  static const fullStreetAddress = 'fullStreetAddress';

  /// A gender.
  static const gender = 'gender';

  /// A first name.
  static const givenName = 'givenName';

  /// The url of an instant messaging endpoint.
  static const impp = 'impp';

  /// A job title.
  static const jobTitle = 'jobTitle';

  /// A preferred language.
  static const language = 'language';

  /// A location, as an address a map finds.
  static const location = 'location';

  /// The initial of a middle name.
  static const middleInitial = 'middleInitial';

  /// A middle name.
  static const middleName = 'middleName';

  /// A full name.
  static const name = 'name';

  /// A prefix or title (Mr, Dr).
  static const namePrefix = 'namePrefix';

  /// A suffix (Jr, II).
  static const nameSuffix = 'nameSuffix';

  /// A new password.
  static const newPassword = 'newPassword';

  /// A new user name.
  static const newUsername = 'newUsername';

  /// A nickname.
  static const nickname = 'nickname';

  /// A one time code.
  static const oneTimeCode = 'oneTimeCode';

  /// A one time code sent by email.
  static const emailOTPCode = 'emailOTPCode';

  /// An organization (a company).
  static const organizationName = 'organizationName';

  /// The password of an account.
  static const password = 'password';

  /// A photo, an icon or an image.
  static const photo = 'photo';

  /// A postal address.
  static const postalAddress = 'postalAddress';

  /// The auxiliary details of an address.
  static const postalAddressExtended = 'postalAddressExtended';

  /// An extended postal code (ZIP+4).
  static const postalAddressExtendedPostalCode =
      'postalAddressExtendedPostalCode';

  /// A postal code.
  static const postalCode = 'postalCode';

  /// The first administrative level of an address (a state, a province).
  static const streetAddressLevel1 = 'streetAddressLevel1';

  /// The second administrative level of an address (a city).
  static const streetAddressLevel2 = 'streetAddressLevel2';

  /// The third administrative level of an address.
  static const streetAddressLevel3 = 'streetAddressLevel3';

  /// The finest administrative level of an address.
  static const streetAddressLevel4 = 'streetAddressLevel4';

  /// The first line of a street address.
  static const streetAddressLine1 = 'streetAddressLine1';

  /// The second line of a street address.
  static const streetAddressLine2 = 'streetAddressLine2';

  /// The third line of a street address.
  static const streetAddressLine3 = 'streetAddressLine3';

  /// A district of a city.
  static const sublocality = 'sublocality';

  /// A phone number, its country code included.
  static const telephoneNumber = 'telephoneNumber';

  /// The area code of a phone number.
  static const telephoneNumberAreaCode = 'telephoneNumberAreaCode';

  /// The country code of a phone number.
  static const telephoneNumberCountryCode = 'telephoneNumberCountryCode';

  /// The phone number of the device.
  static const telephoneNumberDevice = 'telephoneNumberDevice';

  /// The extension of a phone number.
  static const telephoneNumberExtension = 'telephoneNumberExtension';

  /// A phone number without its country and area codes.
  static const telephoneNumberLocal = 'telephoneNumberLocal';

  /// The first part of a local phone number.
  static const telephoneNumberLocalPrefix = 'telephoneNumberLocalPrefix';

  /// The second part of a local phone number.
  static const telephoneNumberLocalSuffix = 'telephoneNumberLocalSuffix';

  /// A phone number without its country code.
  static const telephoneNumberNational = 'telephoneNumberNational';

  /// The amount of a transaction.
  static const transactionAmount = 'transactionAmount';

  /// The currency of a transaction (ISO 4217).
  static const transactionCurrency = 'transactionCurrency';

  /// A url.
  static const url = 'url';

  /// A user name.
  static const username = 'username';
}

/// The html `autocomplete` token of each hint of [AutofillHints] that has
/// one: Flutter's web engine map, plus the hints it passes as they are
/// (`addressCity`, `addressState`...), which a browser then ignores.
const _autofillHtmlTokens = <String, String>{
  AutofillHints.birthday: 'bday',
  AutofillHints.birthdayDay: 'bday-day',
  AutofillHints.birthdayMonth: 'bday-month',
  AutofillHints.birthdayYear: 'bday-year',
  AutofillHints.countryCode: 'country',
  AutofillHints.countryName: 'country-name',
  AutofillHints.creditCardExpirationDate: 'cc-exp',
  AutofillHints.creditCardExpirationMonth: 'cc-exp-month',
  AutofillHints.creditCardExpirationYear: 'cc-exp-year',
  AutofillHints.creditCardFamilyName: 'cc-family-name',
  AutofillHints.creditCardGivenName: 'cc-given-name',
  AutofillHints.creditCardMiddleName: 'cc-additional-name',
  AutofillHints.creditCardName: 'cc-name',
  AutofillHints.creditCardNumber: 'cc-number',
  AutofillHints.creditCardSecurityCode: 'cc-csc',
  AutofillHints.creditCardType: 'cc-type',
  AutofillHints.email: 'email',
  AutofillHints.familyName: 'family-name',
  AutofillHints.fullStreetAddress: 'street-address',
  AutofillHints.gender: 'sex',
  AutofillHints.givenName: 'given-name',
  AutofillHints.impp: 'impp',
  AutofillHints.jobTitle: 'organization-title',
  AutofillHints.language: 'language',
  AutofillHints.middleName: 'additional-name',
  AutofillHints.name: 'name',
  AutofillHints.namePrefix: 'honorific-prefix',
  AutofillHints.nameSuffix: 'honorific-suffix',
  AutofillHints.newPassword: 'new-password',
  AutofillHints.nickname: 'nickname',
  AutofillHints.oneTimeCode: 'one-time-code',
  AutofillHints.organizationName: 'organization',
  AutofillHints.password: 'current-password',
  AutofillHints.photo: 'photo',
  AutofillHints.postalCode: 'postal-code',
  AutofillHints.streetAddressLevel1: 'address-level1',
  AutofillHints.streetAddressLevel2: 'address-level2',
  AutofillHints.streetAddressLevel3: 'address-level3',
  AutofillHints.streetAddressLevel4: 'address-level4',
  AutofillHints.streetAddressLine1: 'address-line1',
  AutofillHints.streetAddressLine2: 'address-line2',
  AutofillHints.streetAddressLine3: 'address-line3',
  AutofillHints.telephoneNumber: 'tel',
  AutofillHints.telephoneNumberAreaCode: 'tel-area-code',
  AutofillHints.telephoneNumberCountryCode: 'tel-country-code',
  AutofillHints.telephoneNumberExtension: 'tel-extension',
  AutofillHints.telephoneNumberLocal: 'tel-local',
  AutofillHints.telephoneNumberLocalPrefix: 'tel-local-prefix',
  AutofillHints.telephoneNumberLocalSuffix: 'tel-local-suffix',
  AutofillHints.telephoneNumberNational: 'tel-national',
  AutofillHints.transactionAmount: 'transaction-amount',
  AutofillHints.transactionCurrency: 'transaction-currency',
  AutofillHints.url: 'url',
  AutofillHints.username: 'username',
  // Not in Flutter's web engine map.
  AutofillHints.addressCity: 'address-level2',
  AutofillHints.addressState: 'address-level1',
  AutofillHints.postalAddress: 'street-address',
  AutofillHints.newUsername: 'username',
  AutofillHints.emailOTPCode: 'one-time-code',
  AutofillHints.postalAddressExtendedPostalCode: 'postal-code',
  AutofillHints.sublocality: 'address-level3',
};

/// The html `autocomplete` token of an autofill [hint] (`given-name` for
/// [AutofillHints.givenName]); a hint without one, or a token already, is
/// returned as it is (as Flutter's web engine does).
String autofillHintHtmlToken(String hint) => _autofillHtmlTokens[hint] ?? hint;

/// What becomes of the values of an [AutofillGroup] when it leaves the
/// tree, as Flutter's `AutofillContextAction`.
enum AutofillContextAction {
  /// The platform may save them (a new address, a password).
  commit,

  /// They are dropped.
  cancel,
}
