import 'package:meta/meta.dart';

/// A key of the keyboard by what it means (the letter of the layout, not
/// its place), as Flutter's `LogicalKeyboardKey` of `services.dart`: the
/// same ids, a subset of its keys.
///
/// The keys both renderers know are the constants of this class
/// ([knownLogicalKeys]). Another
/// id is a valid Flutter key and never matches in html.
@immutable
class LogicalKeyboardKey {
  /// The key of the Flutter id [keyId].
  const LogicalKeyboardKey(this.keyId);

  /// Its id, Flutter's.
  final int keyId;

  /// The space bar.
  static const space = LogicalKeyboardKey(0x00000000020);

  /// The digit 0, of the row above the letters.
  static const digit0 = LogicalKeyboardKey(0x00000000030);

  /// The digit 1.
  static const digit1 = LogicalKeyboardKey(0x00000000031);

  /// The digit 2.
  static const digit2 = LogicalKeyboardKey(0x00000000032);

  /// The digit 3.
  static const digit3 = LogicalKeyboardKey(0x00000000033);

  /// The digit 4.
  static const digit4 = LogicalKeyboardKey(0x00000000034);

  /// The digit 5.
  static const digit5 = LogicalKeyboardKey(0x00000000035);

  /// The digit 6.
  static const digit6 = LogicalKeyboardKey(0x00000000036);

  /// The digit 7.
  static const digit7 = LogicalKeyboardKey(0x00000000037);

  /// The digit 8.
  static const digit8 = LogicalKeyboardKey(0x00000000038);

  /// The digit 9.
  static const digit9 = LogicalKeyboardKey(0x00000000039);

  /// The letter A.
  static const keyA = LogicalKeyboardKey(0x00000000061);

  /// The letter B.
  static const keyB = LogicalKeyboardKey(0x00000000062);

  /// The letter C.
  static const keyC = LogicalKeyboardKey(0x00000000063);

  /// The letter D.
  static const keyD = LogicalKeyboardKey(0x00000000064);

  /// The letter E.
  static const keyE = LogicalKeyboardKey(0x00000000065);

  /// The letter F.
  static const keyF = LogicalKeyboardKey(0x00000000066);

  /// The letter G.
  static const keyG = LogicalKeyboardKey(0x00000000067);

  /// The letter H.
  static const keyH = LogicalKeyboardKey(0x00000000068);

  /// The letter I.
  static const keyI = LogicalKeyboardKey(0x00000000069);

  /// The letter J.
  static const keyJ = LogicalKeyboardKey(0x0000000006a);

  /// The letter K.
  static const keyK = LogicalKeyboardKey(0x0000000006b);

  /// The letter L.
  static const keyL = LogicalKeyboardKey(0x0000000006c);

  /// The letter M.
  static const keyM = LogicalKeyboardKey(0x0000000006d);

  /// The letter N.
  static const keyN = LogicalKeyboardKey(0x0000000006e);

  /// The letter O.
  static const keyO = LogicalKeyboardKey(0x0000000006f);

  /// The letter P.
  static const keyP = LogicalKeyboardKey(0x00000000070);

  /// The letter Q.
  static const keyQ = LogicalKeyboardKey(0x00000000071);

  /// The letter R.
  static const keyR = LogicalKeyboardKey(0x00000000072);

  /// The letter S.
  static const keyS = LogicalKeyboardKey(0x00000000073);

  /// The letter T.
  static const keyT = LogicalKeyboardKey(0x00000000074);

  /// The letter U.
  static const keyU = LogicalKeyboardKey(0x00000000075);

  /// The letter V.
  static const keyV = LogicalKeyboardKey(0x00000000076);

  /// The letter W.
  static const keyW = LogicalKeyboardKey(0x00000000077);

  /// The letter X.
  static const keyX = LogicalKeyboardKey(0x00000000078);

  /// The letter Y.
  static const keyY = LogicalKeyboardKey(0x00000000079);

  /// The letter Z.
  static const keyZ = LogicalKeyboardKey(0x0000000007a);

  /// Backspace.
  static const backspace = LogicalKeyboardKey(0x00100000008);

  /// Tab.
  static const tab = LogicalKeyboardKey(0x00100000009);

  /// Enter.
  static const enter = LogicalKeyboardKey(0x0010000000d);

  /// Escape.
  static const escape = LogicalKeyboardKey(0x0010000001b);

  /// Delete.
  static const delete = LogicalKeyboardKey(0x0010000007f);

  /// The down arrow.
  static const arrowDown = LogicalKeyboardKey(0x00100000301);

  /// The left arrow.
  static const arrowLeft = LogicalKeyboardKey(0x00100000302);

  /// The right arrow.
  static const arrowRight = LogicalKeyboardKey(0x00100000303);

  /// The up arrow.
  static const arrowUp = LogicalKeyboardKey(0x00100000304);

  /// End.
  static const end = LogicalKeyboardKey(0x00100000305);

  /// Home.
  static const home = LogicalKeyboardKey(0x00100000306);

  /// Page down.
  static const pageDown = LogicalKeyboardKey(0x00100000307);

  /// Page up.
  static const pageUp = LogicalKeyboardKey(0x00100000308);

  /// The keys both renderers know: the constants of this class.
  static Iterable<LogicalKeyboardKey> get knownLogicalKeys => _names.keys;

  @override
  bool operator ==(Object other) =>
      other is LogicalKeyboardKey && other.keyId == keyId;

  @override
  int get hashCode => keyId.hashCode;

  @override
  String toString() {
    final name = _names[this];
    return name == null
        ? 'LogicalKeyboardKey(0x${keyId.toRadixString(16)})'
        : 'LogicalKeyboardKey.$name';
  }
}

/// The constants of [LogicalKeyboardKey], with their names.
final _names = <LogicalKeyboardKey, String>{
  LogicalKeyboardKey.space: 'space',
  LogicalKeyboardKey.digit0: 'digit0',
  LogicalKeyboardKey.digit1: 'digit1',
  LogicalKeyboardKey.digit2: 'digit2',
  LogicalKeyboardKey.digit3: 'digit3',
  LogicalKeyboardKey.digit4: 'digit4',
  LogicalKeyboardKey.digit5: 'digit5',
  LogicalKeyboardKey.digit6: 'digit6',
  LogicalKeyboardKey.digit7: 'digit7',
  LogicalKeyboardKey.digit8: 'digit8',
  LogicalKeyboardKey.digit9: 'digit9',
  LogicalKeyboardKey.keyA: 'keyA',
  LogicalKeyboardKey.keyB: 'keyB',
  LogicalKeyboardKey.keyC: 'keyC',
  LogicalKeyboardKey.keyD: 'keyD',
  LogicalKeyboardKey.keyE: 'keyE',
  LogicalKeyboardKey.keyF: 'keyF',
  LogicalKeyboardKey.keyG: 'keyG',
  LogicalKeyboardKey.keyH: 'keyH',
  LogicalKeyboardKey.keyI: 'keyI',
  LogicalKeyboardKey.keyJ: 'keyJ',
  LogicalKeyboardKey.keyK: 'keyK',
  LogicalKeyboardKey.keyL: 'keyL',
  LogicalKeyboardKey.keyM: 'keyM',
  LogicalKeyboardKey.keyN: 'keyN',
  LogicalKeyboardKey.keyO: 'keyO',
  LogicalKeyboardKey.keyP: 'keyP',
  LogicalKeyboardKey.keyQ: 'keyQ',
  LogicalKeyboardKey.keyR: 'keyR',
  LogicalKeyboardKey.keyS: 'keyS',
  LogicalKeyboardKey.keyT: 'keyT',
  LogicalKeyboardKey.keyU: 'keyU',
  LogicalKeyboardKey.keyV: 'keyV',
  LogicalKeyboardKey.keyW: 'keyW',
  LogicalKeyboardKey.keyX: 'keyX',
  LogicalKeyboardKey.keyY: 'keyY',
  LogicalKeyboardKey.keyZ: 'keyZ',
  LogicalKeyboardKey.backspace: 'backspace',
  LogicalKeyboardKey.tab: 'tab',
  LogicalKeyboardKey.enter: 'enter',
  LogicalKeyboardKey.escape: 'escape',
  LogicalKeyboardKey.delete: 'delete',
  LogicalKeyboardKey.arrowDown: 'arrowDown',
  LogicalKeyboardKey.arrowLeft: 'arrowLeft',
  LogicalKeyboardKey.arrowRight: 'arrowRight',
  LogicalKeyboardKey.arrowUp: 'arrowUp',
  LogicalKeyboardKey.end: 'end',
  LogicalKeyboardKey.home: 'home',
  LogicalKeyboardKey.pageDown: 'pageDown',
  LogicalKeyboardKey.pageUp: 'pageUp',
};

/// What starts a shortcut of a [CallbackShortcuts], as Flutter's
/// `ShortcutActivator`. Sealed: a [SingleActivator] is the only one, and a
/// renderer maps each kind.
@immutable
sealed class ShortcutActivator {
  const ShortcutActivator();
}

/// A key, alone or with the modifiers named, as Flutter's
/// `SingleActivator`: it starts its shortcut when [trigger] goes down while
/// the modifiers are exactly these (a [control] not asked must be up).
class SingleActivator extends ShortcutActivator {
  /// The key [trigger] with the modifiers given; [includeRepeats] false
  /// leaves out the repeats of a key held down.
  const SingleActivator(
    this.trigger, {
    this.control = false,
    this.shift = false,
    this.alt = false,
    this.meta = false,
    this.includeRepeats = true,
  });

  /// The key.
  final LogicalKeyboardKey trigger;

  /// Whether a Control key is held.
  final bool control;

  /// Whether a Shift key is held.
  final bool shift;

  /// Whether an Alt key is held (Option on a Mac).
  final bool alt;

  /// Whether a Meta key is held (Command on a Mac, the Windows key).
  final bool meta;

  /// Whether the repeats of the key held down start the shortcut too.
  final bool includeRepeats;

  @override
  String toString() =>
      'SingleActivator('
      '${[if (control) 'control', if (shift) 'shift', if (alt) 'alt', if (meta) 'meta', '$trigger'].join(' + ')}'
      '${includeRepeats ? '' : ', no repeats'})';
}
