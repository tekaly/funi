import 'dart:async';

import 'package:meta/meta.dart';

import 'foundation.dart';
import 'framework.dart';
import 'primitives.dart';

/// A language, its script and its region, as a Flutter `Locale`:
/// `Locale('fr')`, `Locale('en', 'US')`.
@immutable
class Locale {
  /// Creates a locale of a language and an optional region.
  const Locale(this.languageCode, [this.countryCode]) : scriptCode = null;

  /// Creates a locale from its subtags.
  const Locale.fromSubtags({
    this.languageCode = 'und',
    this.scriptCode,
    this.countryCode,
  });

  /// The language (`fr`, `en`).
  final String languageCode;

  /// The script (`Hant`), if any.
  final String? scriptCode;

  /// The region (`FR`, `US`), if any.
  final String? countryCode;

  /// The BCP 47 tag: `en-US`.
  String toLanguageTag() => _join('-');

  String _join(String separator) =>
      [languageCode, ?scriptCode, ?countryCode].join(separator);

  @override
  bool operator ==(Object other) =>
      other is Locale &&
      other.languageCode == languageCode &&
      other.scriptCode == scriptCode &&
      other.countryCode == countryCode;

  @override
  int get hashCode => Object.hash(languageCode, scriptCode, countryCode);

  /// `en_US`, as Flutter's (what `intl` canonicalizes).
  @override
  String toString() => _join('_');
}

/// The locale of a BCP 47 tag (`fr-FR`, `zh-Hant-TW`, `en`; `_` accepted):
/// what a browser gives (`navigator.languages`).
Locale localeOfLanguageTag(String tag) {
  final parts = tag.split(RegExp('[-_]')).where((part) => part.isNotEmpty);
  String? language;
  String? script;
  String? country;
  for (final part in parts) {
    if (language == null) {
      language = part.toLowerCase();
    } else if (part.length == 4 && script == null && country == null) {
      script = '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}';
    } else if ((part.length == 2 || part.length == 3) && country == null) {
      country = part.toUpperCase();
    }
  }
  return Locale.fromSubtags(
    languageCode: language ?? 'und',
    scriptCode: script,
    countryCode: country,
  );
}

/// The locale of the app among [supportedLocales] for the [preferredLocales]
/// of the user, as Flutter's `basicLocaleListResolution`: the first
/// preferred locale with a supported one of its language (the same one,
/// else of the same script, else of the same region, else of the language
/// only), else one of the same region, else the first supported.
Locale basicLocaleListResolution(
  List<Locale>? preferredLocales,
  Iterable<Locale> supportedLocales,
) {
  final supported = supportedLocales.toList();
  for (final preferred in preferredLocales ?? const <Locale>[]) {
    final sameLanguage = supported
        .where((locale) => locale.languageCode == preferred.languageCode)
        .toList();
    if (sameLanguage.isEmpty) {
      continue;
    }
    for (final match in [
      (Locale locale) => locale == preferred,
      (Locale locale) =>
          preferred.scriptCode != null &&
          locale.scriptCode == preferred.scriptCode,
      (Locale locale) =>
          preferred.countryCode != null &&
          locale.countryCode == preferred.countryCode,
    ]) {
      for (final locale in sameLanguage) {
        if (match(locale)) {
          return locale;
        }
      }
    }
    return sameLanguage.first;
  }
  for (final preferred in preferredLocales ?? const <Locale>[]) {
    for (final locale in supported) {
      if (preferred.countryCode != null &&
          locale.countryCode == preferred.countryCode) {
        return locale;
      }
    }
  }
  return supported.first;
}

/// Chooses the locale of the app for the first preferred [locale] of the
/// user, as Flutter's `LocaleResolutionCallback`; null: the basic
/// resolution.
typedef LocaleResolutionCallback =
    Locale? Function(Locale? locale, Iterable<Locale> supportedLocales);

/// Loads the resources of type [T] of a locale (the messages of the app),
/// as a Flutter `LocalizationsDelegate`: what gen-l10n generates.
abstract class LocalizationsDelegate<T> {
  /// Const constructor for subclasses.
  const LocalizationsDelegate();

  /// Whether [load] has resources for [locale].
  bool isSupported(Locale locale);

  /// The resources of [locale]; a [SynchronousFuture] builds the app at
  /// once (gen-l10n's do).
  Future<T> load(Locale locale);

  /// Whether the resources must be loaded again when this delegate replaces
  /// [old].
  bool shouldReload(covariant LocalizationsDelegate<T> old);

  /// The type of the resources, their key in [Localizations.of].
  Type get type => T;
}

/// Gives its subtree a locale and the resources of its [delegates] for it,
/// as a Flutter `Localizations` (the app puts one above the screens, with
/// the locale resolved). Built once the resources are loaded (at once for
/// synchronous delegates).
class Localizations extends StatefulWidget {
  /// Creates the localizations of [locale].
  const Localizations({
    super.key,
    required this.locale,
    required this.delegates,
    this.child,
  });

  /// The locale.
  final Locale locale;

  /// The delegates loading the resources (the first supported one of each
  /// type wins).
  final List<LocalizationsDelegate<dynamic>> delegates;

  /// The widget below this widget in the tree.
  final Widget? child;

  /// The locale of the nearest [Localizations]; throws without one.
  static Locale localeOf(BuildContext context) {
    final locale = maybeLocaleOf(context);
    if (locale == null) {
      throw FlutterError('No Localizations above ${context.widget}.');
    }
    return locale;
  }

  /// The locale of the nearest [Localizations], null without one.
  static Locale? maybeLocaleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LocalizationsScope>()?.locale;

  /// The resources of [type] (a delegate's) of the nearest [Localizations]
  /// (`SylvoraLocalizations.of(context)` calls it).
  static T? of<T>(BuildContext context, Type type) =>
      context
              .dependOnInheritedWidgetOfExactType<_LocalizationsScope>()
              ?.resources[type]
          as T?;

  @override
  State<Localizations> createState() => _LocalizationsState();
}

class _LocalizationsState extends State<Localizations> {
  Locale? _locale;
  Map<Type, Object?> _resources = const {};

  /// The last load asked: an older one finishing late is dropped.
  var _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(Localizations oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.locale != oldWidget.locale || _reload(oldWidget.delegates)) {
      _load();
    }
  }

  bool _reload(List<LocalizationsDelegate<dynamic>> old) {
    final delegates = widget.delegates;
    if (delegates.length != old.length) {
      return true;
    }
    for (var i = 0; i < delegates.length; i++) {
      if (delegates[i].runtimeType != old[i].runtimeType ||
          delegates[i].shouldReload(old[i])) {
        return true;
      }
    }
    return false;
  }

  /// Loads the resources, applied at once when every delegate answered
  /// synchronously (initState and didUpdateWidget are followed by a build),
  /// else when all have.
  void _load() {
    final generation = ++_generation;
    final locale = widget.locale;
    final resources = <Type, Object?>{};
    final pending = <Future<void>>[];
    for (final delegate in widget.delegates) {
      if (resources.containsKey(delegate.type) ||
          !delegate.isSupported(locale)) {
        continue;
      }
      var loaded = false;
      resources[delegate.type] = null;
      final future = delegate.load(locale).then((Object? value) {
        resources[delegate.type] = value;
        loaded = true;
      });
      if (!loaded) {
        pending.add(future);
      }
    }
    void apply() {
      _locale = locale;
      _resources = resources;
    }

    if (pending.isEmpty) {
      apply();
    } else {
      Future.wait(pending).then((_) {
        if (mounted && generation == _generation) {
          setState(apply);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = _locale;
    if (locale == null) {
      return const SizedBox();
    }
    return _LocalizationsScope(
      locale: locale,
      resources: _resources,
      child: widget.child ?? const SizedBox(),
    );
  }
}

class _LocalizationsScope extends InheritedWidget {
  const _LocalizationsScope({
    required this.locale,
    required this.resources,
    required super.child,
  });

  final Locale locale;
  final Map<Type, Object?> resources;

  @override
  bool updateShouldNotify(_LocalizationsScope oldWidget) =>
      locale != oldWidget.locale || !identical(resources, oldWidget.resources);
}

/// Material's own strings, as Flutter's `GlobalMaterialLocalizations`
/// (flutter_localizations, material_ui), listed by gen-l10n: in
/// `MaterialApp.localizationsDelegates`, its [delegate] gives the Flutter
/// renderer the Material strings of every locale (material_ui's
/// delegates). The html renderer does not read it: it has its own for
/// the locale of the app (the dates, times and numbers of the browser,
/// Material's strings in English, French, Spanish, German, Italian,
/// Portuguese and Dutch, English for the other languages), see
/// `MaterialLocalizations`.
class GlobalMaterialLocalizations {
  const GlobalMaterialLocalizations._(this.locale);

  /// The locale.
  final Locale locale;

  /// The delegate.
  static const LocalizationsDelegate<GlobalMaterialLocalizations> delegate =
      _GlobalMaterialDelegate();

  /// The delegates of the three (Cupertino, Material, widgets), as
  /// material_ui's.
  static const List<LocalizationsDelegate<dynamic>> delegates = [
    GlobalCupertinoLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];
}

class _GlobalMaterialDelegate
    extends LocalizationsDelegate<GlobalMaterialLocalizations> {
  const _GlobalMaterialDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<GlobalMaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(GlobalMaterialLocalizations._(locale));

  @override
  bool shouldReload(_GlobalMaterialDelegate old) => false;
}

/// Cupertino's own strings, as Flutter's `GlobalCupertinoLocalizations`,
/// listed by gen-l10n (see [GlobalMaterialLocalizations]).
class GlobalCupertinoLocalizations {
  const GlobalCupertinoLocalizations._(this.locale);

  /// The locale.
  final Locale locale;

  /// The delegate.
  static const LocalizationsDelegate<GlobalCupertinoLocalizations> delegate =
      _GlobalCupertinoDelegate();
}

class _GlobalCupertinoDelegate
    extends LocalizationsDelegate<GlobalCupertinoLocalizations> {
  const _GlobalCupertinoDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<GlobalCupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(GlobalCupertinoLocalizations._(locale));

  @override
  bool shouldReload(_GlobalCupertinoDelegate old) => false;
}

/// The widgets' own settings (the text direction), as Flutter's
/// `GlobalWidgetsLocalizations`, listed by gen-l10n (see
/// [GlobalMaterialLocalizations]).
class GlobalWidgetsLocalizations {
  const GlobalWidgetsLocalizations._(this.locale);

  /// The locale.
  final Locale locale;

  /// The delegate.
  static const LocalizationsDelegate<GlobalWidgetsLocalizations> delegate =
      _GlobalWidgetsDelegate();
}

class _GlobalWidgetsDelegate
    extends LocalizationsDelegate<GlobalWidgetsLocalizations> {
  const _GlobalWidgetsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<GlobalWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(GlobalWidgetsLocalizations._(locale));

  @override
  bool shouldReload(_GlobalWidgetsDelegate old) => false;
}

/// Whether a delegate is one of the three of Flutter's own strings (the
/// Flutter renderer gives material_ui's instead).
bool isGlobalLocalizationsDelegate(LocalizationsDelegate<dynamic> delegate) =>
    const {
      GlobalMaterialLocalizations,
      GlobalCupertinoLocalizations,
      GlobalWidgetsLocalizations,
    }.contains(delegate.type);
