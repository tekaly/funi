// The names are Flutter's (`Icons.home_outlined`).
// ignore_for_file: constant_identifier_names

import 'package:meta/meta.dart';

import 'painting.dart';

/// The default color and size of the icons, as a Flutter `IconThemeData`
/// (`ThemeData.iconTheme`).
@immutable
class IconThemeData {
  /// Creates an icon theme.
  const IconThemeData({this.color, this.size});

  /// The color of the icons without their own.
  final Color? color;

  /// The size of the icons without their own.
  final double? size;

  @override
  bool operator ==(Object other) =>
      other is IconThemeData && other.color == color && other.size == size;

  @override
  int get hashCode => Object.hash(color, size);
}

/// The description of an icon, as a Flutter `IconData`, plus its Flutter
/// [name] for the renderers without the Flutter icon font.
@immutable
class IconData {
  /// Creates an icon description.
  const IconData(this.codePoint, {this.fontFamily, this.name});

  /// The code point of the icon in the font of Flutter.
  final int codePoint;

  /// The font of the icon in Flutter.
  final String? fontFamily;

  /// The Flutter name of the icon (`home_outlined`).
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is IconData &&
      other.codePoint == codePoint &&
      other.fontFamily == fontFamily;

  @override
  int get hashCode => Object.hash(codePoint, fontFamily);

  @override
  String toString() => 'IconData(${name ?? codePoint})';
}

/// The Material icons funi knows, as Flutter `Icons` (same names, same code
/// points).
abstract final class Icons {
  /// The `add` icon.
  static const add = IconData(0xe047, fontFamily: 'MaterialIcons', name: 'add');

  /// The `remove` icon.
  static const remove = IconData(
    0xe516,
    fontFamily: 'MaterialIcons',
    name: 'remove',
  );

  /// The `refresh` icon.
  static const refresh = IconData(
    0xe514,
    fontFamily: 'MaterialIcons',
    name: 'refresh',
  );

  /// The `menu` icon.
  static const menu = IconData(
    0xe3dc,
    fontFamily: 'MaterialIcons',
    name: 'menu',
  );

  /// The `arrow_back` icon.
  static const arrow_back = IconData(
    0xe092,
    fontFamily: 'MaterialIcons',
    name: 'arrow_back',
  );

  /// The `arrow_forward` icon.
  static const arrow_forward = IconData(
    0xe09b,
    fontFamily: 'MaterialIcons',
    name: 'arrow_forward',
  );

  /// The `chevron_left` icon.
  static const chevron_left = IconData(
    0xe15e,
    fontFamily: 'MaterialIcons',
    name: 'chevron_left',
  );

  /// The `arrow_drop_up` icon.
  static const arrow_drop_up = IconData(
    0xe09a,
    fontFamily: 'MaterialIcons',
    name: 'arrow_drop_up',
  );

  /// The `calendar_today` icon.
  static const calendar_today = IconData(
    0xe122,
    fontFamily: 'MaterialIcons',
    name: 'calendar_today',
  );

  /// The `access_time` icon.
  static const access_time = IconData(
    0xe03a,
    fontFamily: 'MaterialIcons',
    name: 'access_time',
  );

  /// The `chevron_right` icon.
  static const chevron_right = IconData(
    0xe15f,
    fontFamily: 'MaterialIcons',
    name: 'chevron_right',
  );

  /// The `home_outlined` icon.
  static const home_outlined = IconData(
    0xf107,
    fontFamily: 'MaterialIcons',
    name: 'home_outlined',
  );

  /// The `article_outlined` icon.
  static const article_outlined = IconData(
    0xee93,
    fontFamily: 'MaterialIcons',
    name: 'article_outlined',
  );

  /// The `calendar_today_outlined` icon.
  static const calendar_today_outlined = IconData(
    0xef11,
    fontFamily: 'MaterialIcons',
    name: 'calendar_today_outlined',
  );

  /// The `build_outlined` icon.
  static const build_outlined = IconData(
    0xef06,
    fontFamily: 'MaterialIcons',
    name: 'build_outlined',
  );

  /// The `call_outlined` icon.
  static const call_outlined = IconData(
    0xef1a,
    fontFamily: 'MaterialIcons',
    name: 'call_outlined',
  );

  /// The `info_outlined` icon.
  static const info_outlined = IconData(
    0xf128,
    fontFamily: 'MaterialIcons',
    name: 'info_outlined',
  );

  /// The `campaign_outlined` icon.
  static const campaign_outlined = IconData(
    0xef27,
    fontFamily: 'MaterialIcons',
    name: 'campaign_outlined',
  );

  /// The `mail_outlined` icon.
  static const mail_outlined = IconData(
    0xf1aa,
    fontFamily: 'MaterialIcons',
    name: 'mail_outlined',
  );

  /// The `help_outline` icon.
  static const help_outline = IconData(
    0xe30b,
    fontFamily: 'MaterialIcons',
    name: 'help_outline',
  );

  /// The `group_outlined` icon.
  static const group_outlined = IconData(
    0xf0d9,
    fontFamily: 'MaterialIcons',
    name: 'group_outlined',
  );

  /// The `school_outlined` icon.
  static const school_outlined = IconData(
    0xf33c,
    fontFamily: 'MaterialIcons',
    name: 'school_outlined',
  );

  /// The `auto_awesome_outlined` icon.
  static const auto_awesome_outlined = IconData(
    0xeea9,
    fontFamily: 'MaterialIcons',
    name: 'auto_awesome_outlined',
  );

  /// The `notifications_outlined` icon.
  static const notifications_outlined = IconData(
    0xf237,
    fontFamily: 'MaterialIcons',
    name: 'notifications_outlined',
  );

  /// The `place_outlined` icon.
  static const place_outlined = IconData(
    0xf2ac,
    fontFamily: 'MaterialIcons',
    name: 'place_outlined',
  );

  /// The `search` icon.
  static const search = IconData(
    0xe567,
    fontFamily: 'MaterialIcons',
    name: 'search',
  );

  /// The `person_outline` icon.
  static const person_outline = IconData(
    0xe497,
    fontFamily: 'MaterialIcons',
    name: 'person_outline',
  );

  /// The `visibility_outlined` icon.
  static const visibility_outlined = IconData(
    0xf4a1,
    fontFamily: 'MaterialIcons',
    name: 'visibility_outlined',
  );

  /// The `visibility_off_outlined` icon.
  static const visibility_off_outlined = IconData(
    0xf4a0,
    fontFamily: 'MaterialIcons',
    name: 'visibility_off_outlined',
  );

  /// The `arrow_drop_down` icon.
  static const arrow_drop_down = IconData(
    0xe098,
    fontFamily: 'MaterialIcons',
    name: 'arrow_drop_down',
  );

  /// The `check` icon.
  static const check = IconData(
    0xe156,
    fontFamily: 'MaterialIcons',
    name: 'check',
  );

  /// The `close` icon.
  static const close = IconData(
    0xe16a,
    fontFamily: 'MaterialIcons',
    name: 'close',
  );

  /// The `send` icon.
  static const send = IconData(
    0xe571,
    fontFamily: 'MaterialIcons',
    name: 'send',
  );

  /// The `shopping_cart` icon.
  static const shopping_cart = IconData(
    0xe59c,
    fontFamily: 'MaterialIcons',
    name: 'shopping_cart',
  );

  /// The `add_shopping_cart` icon.
  static const add_shopping_cart = IconData(
    0xe05a,
    fontFamily: 'MaterialIcons',
    name: 'add_shopping_cart',
  );

  /// The `delete_outline` icon.
  static const delete_outline = IconData(
    0xe1bb,
    fontFamily: 'MaterialIcons',
    name: 'delete_outline',
  );

  /// The `park` icon.
  static const park = IconData(
    0xe478,
    fontFamily: 'MaterialIcons',
    name: 'park',
  );

  /// The `eco` icon.
  static const eco = IconData(0xe217, fontFamily: 'MaterialIcons', name: 'eco');

  /// The `content_copy` icon.
  static const content_copy = IconData(
    0xe190,
    fontFamily: 'MaterialIcons',
    name: 'content_copy',
  );

  /// The `lock_outline` icon.
  static const lock_outline = IconData(
    0xe3b1,
    fontFamily: 'MaterialIcons',
    name: 'lock_outline',
  );

  /// The `upload_file` icon.
  static const upload_file = IconData(
    0xe696,
    fontFamily: 'MaterialIcons',
    name: 'upload_file',
  );

  /// The `crop` icon.
  static const crop = IconData(
    0xe1a3,
    fontFamily: 'MaterialIcons',
    name: 'crop',
  );

  /// The `crop_free` icon.
  static const crop_free = IconData(
    0xe1a9,
    fontFamily: 'MaterialIcons',
    name: 'crop_free',
  );

  /// The `download` icon.
  static const download = IconData(
    0xe201,
    fontFamily: 'MaterialIcons',
    name: 'download',
  );

  /// The `image` icon.
  static const image = IconData(
    0xe332,
    fontFamily: 'MaterialIcons',
    name: 'image',
  );

  /// The `share` icon.
  static const share = IconData(
    0xe593,
    fontFamily: 'MaterialIcons',
    name: 'share',
  );

  /// The `chat_bubble_outline` icon.
  static const chat_bubble_outline = IconData(
    0xe155,
    fontFamily: 'MaterialIcons',
    name: 'chat_bubble_outline',
  );

  /// The `star` icon.
  static const star = IconData(
    0xe5f9,
    fontFamily: 'MaterialIcons',
    name: 'star',
  );

  /// The `event` icon.
  static const event = IconData(
    0xe23e,
    fontFamily: 'MaterialIcons',
    name: 'event',
  );

  /// The `question_mark` icon.
  static const question_mark = IconData(
    0xf0555,
    fontFamily: 'MaterialIcons',
    name: 'question_mark',
  );

  /// The `edit` icon.
  static const edit = IconData(
    0xe21a,
    fontFamily: 'MaterialIcons',
    name: 'edit',
  );

  /// The `verified` icon.
  static const verified = IconData(
    0xe699,
    fontFamily: 'MaterialIcons',
    name: 'verified',
  );

  /// The `how_to_vote` icon.
  static const how_to_vote = IconData(
    0xe32c,
    fontFamily: 'MaterialIcons',
    name: 'how_to_vote',
  );
}
