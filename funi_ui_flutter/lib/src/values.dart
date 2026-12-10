// Internal to the renderer (not exported), each name says what it converts.
// ignore_for_file: public_member_api_docs

import 'package:flutter/services.dart' as sv;
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:material_ui/material_ui.dart' as m;

// The Flutter values of the funi values (colors, styles, geometry...).

m.Color flutterColor(funi.Color color) => m.Color(color.toARGB32());

m.Color? flutterColorOrNull(funi.Color? color) =>
    color == null ? null : flutterColor(color);

m.FontWeight flutterFontWeight(funi.FontWeight weight) =>
    m.FontWeight.values[(weight.value ~/ 100).clamp(1, 9) - 1];

m.TextStyle flutterTextStyle(funi.TextStyle style) {
  final weight = style.fontWeight;
  final fontStyle = style.fontStyle;
  final decoration = style.decoration;
  return m.TextStyle(
    color: flutterColorOrNull(style.color),
    backgroundColor: flutterColorOrNull(style.backgroundColor),
    fontSize: style.fontSize,
    fontWeight: weight == null ? null : flutterFontWeight(weight),
    fontStyle: fontStyle == null
        ? null
        : (fontStyle == funi.FontStyle.italic
              ? m.FontStyle.italic
              : m.FontStyle.normal),
    fontFamily: style.fontFamily,
    letterSpacing: style.letterSpacing,
    height: style.height,
    decoration: decoration == null ? null : _textDecoration(decoration),
    decorationColor: flutterColorOrNull(style.decorationColor),
  );
}

m.TextDecoration _textDecoration(funi.TextDecoration decoration) =>
    m.TextDecoration.combine([
      if (decoration.contains(funi.TextDecoration.underline))
        m.TextDecoration.underline,
      if (decoration.contains(funi.TextDecoration.overline))
        m.TextDecoration.overline,
      if (decoration.contains(funi.TextDecoration.lineThrough))
        m.TextDecoration.lineThrough,
    ]);

m.TextStyle? flutterTextStyleOrNull(funi.TextStyle? style) =>
    style == null ? null : flutterTextStyle(style);

m.TextAlign? flutterTextAlign(funi.TextAlign? value) => switch (value) {
  null => null,
  funi.TextAlign.left => m.TextAlign.left,
  funi.TextAlign.right => m.TextAlign.right,
  funi.TextAlign.center => m.TextAlign.center,
  funi.TextAlign.justify => m.TextAlign.justify,
  funi.TextAlign.start => m.TextAlign.start,
  funi.TextAlign.end => m.TextAlign.end,
};

m.TextOverflow? flutterTextOverflow(funi.TextOverflow? value) =>
    switch (value) {
      null => null,
      funi.TextOverflow.clip => m.TextOverflow.clip,
      funi.TextOverflow.fade => m.TextOverflow.fade,
      funi.TextOverflow.ellipsis => m.TextOverflow.ellipsis,
      funi.TextOverflow.visible => m.TextOverflow.visible,
    };

m.MainAxisAlignment flutterMainAxisAlignment(funi.MainAxisAlignment value) =>
    switch (value) {
      funi.MainAxisAlignment.start => m.MainAxisAlignment.start,
      funi.MainAxisAlignment.end => m.MainAxisAlignment.end,
      funi.MainAxisAlignment.center => m.MainAxisAlignment.center,
      funi.MainAxisAlignment.spaceBetween => m.MainAxisAlignment.spaceBetween,
      funi.MainAxisAlignment.spaceAround => m.MainAxisAlignment.spaceAround,
      funi.MainAxisAlignment.spaceEvenly => m.MainAxisAlignment.spaceEvenly,
    };

m.CrossAxisAlignment flutterCrossAxisAlignment(funi.CrossAxisAlignment value) =>
    switch (value) {
      funi.CrossAxisAlignment.start => m.CrossAxisAlignment.start,
      funi.CrossAxisAlignment.end => m.CrossAxisAlignment.end,
      funi.CrossAxisAlignment.center => m.CrossAxisAlignment.center,
      funi.CrossAxisAlignment.stretch => m.CrossAxisAlignment.stretch,
    };

m.MainAxisSize flutterMainAxisSize(funi.MainAxisSize value) =>
    value == funi.MainAxisSize.min ? m.MainAxisSize.min : m.MainAxisSize.max;

m.WrapAlignment flutterWrapAlignment(funi.WrapAlignment value) =>
    switch (value) {
      funi.WrapAlignment.start => m.WrapAlignment.start,
      funi.WrapAlignment.end => m.WrapAlignment.end,
      funi.WrapAlignment.center => m.WrapAlignment.center,
      funi.WrapAlignment.spaceBetween => m.WrapAlignment.spaceBetween,
      funi.WrapAlignment.spaceAround => m.WrapAlignment.spaceAround,
      funi.WrapAlignment.spaceEvenly => m.WrapAlignment.spaceEvenly,
    };

m.WrapCrossAlignment flutterWrapCrossAlignment(funi.WrapCrossAlignment value) =>
    switch (value) {
      funi.WrapCrossAlignment.start => m.WrapCrossAlignment.start,
      funi.WrapCrossAlignment.end => m.WrapCrossAlignment.end,
      funi.WrapCrossAlignment.center => m.WrapCrossAlignment.center,
    };

m.EdgeInsets flutterEdgeInsets(funi.EdgeInsets value) =>
    m.EdgeInsets.fromLTRB(value.left, value.top, value.right, value.bottom);

m.EdgeInsets? flutterEdgeInsetsOrNull(funi.EdgeInsets? value) =>
    value == null ? null : flutterEdgeInsets(value);

m.Radius _radius(funi.Radius radius) => m.Radius.circular(radius.x);

m.BorderRadius flutterBorderRadius(funi.BorderRadius value) =>
    m.BorderRadius.only(
      topLeft: _radius(value.topLeft),
      topRight: _radius(value.topRight),
      bottomLeft: _radius(value.bottomLeft),
      bottomRight: _radius(value.bottomRight),
    );

m.BorderRadius? flutterBorderRadiusOrNull(funi.BorderRadius? value) =>
    value == null ? null : flutterBorderRadius(value);

m.BorderSide flutterBorderSide(funi.BorderSide side) => side.width == 0
    ? m.BorderSide.none
    : m.BorderSide(color: flutterColor(side.color), width: side.width);

m.Border _border(funi.Border border) => m.Border(
  top: flutterBorderSide(border.top),
  right: flutterBorderSide(border.right),
  bottom: flutterBorderSide(border.bottom),
  left: flutterBorderSide(border.left),
);

m.BoxShadow _boxShadow(funi.BoxShadow shadow) => m.BoxShadow(
  color: flutterColor(shadow.color),
  offset: m.Offset(shadow.offset.dx, shadow.offset.dy),
  blurRadius: shadow.blurRadius,
  spreadRadius: shadow.spreadRadius,
);

/// The Flutter alignment of a funi one.
m.Alignment flutterAlignment(funi.Alignment value) =>
    m.Alignment(value.x, value.y);

/// The Flutter clip of a funi one.
/// Flutter's own linear curve for the linear cubic (exact), a cubic of the
/// same control points otherwise.
m.Curve flutterCurve(funi.Curve curve) => switch (curve) {
  funi.Cubic(a: 0, b: 0, c: 1, d: 1) => m.Curves.linear,
  funi.Cubic(:final a, :final b, :final c, :final d) => m.Cubic(a, b, c, d),
};

m.Clip flutterClip(funi.Clip value) => switch (value) {
  funi.Clip.none => m.Clip.none,
  funi.Clip.hardEdge => m.Clip.hardEdge,
  funi.Clip.antiAlias => m.Clip.antiAlias,
};

m.Gradient _gradient(funi.Gradient gradient) => switch (gradient) {
  funi.LinearGradient() => m.LinearGradient(
    begin: flutterAlignment(gradient.begin),
    end: flutterAlignment(gradient.end),
    colors: [for (final color in gradient.colors) flutterColor(color)],
    stops: gradient.stops,
  ),
};

m.BoxDecoration? flutterBoxDecorationOrNull(funi.BoxDecoration? decoration) {
  if (decoration == null) {
    return null;
  }
  final border = decoration.border;
  final shadows = decoration.boxShadow;
  final gradient = decoration.gradient;
  return m.BoxDecoration(
    color: flutterColorOrNull(decoration.color),
    border: border == null ? null : _border(border),
    borderRadius: flutterBorderRadiusOrNull(decoration.borderRadius),
    boxShadow: shadows == null
        ? null
        : [for (final shadow in shadows) _boxShadow(shadow)],
    gradient: gradient == null ? null : _gradient(gradient),
  );
}

m.BoxConstraints? flutterBoxConstraintsOrNull(funi.BoxConstraints? value) =>
    value == null
    ? null
    : m.BoxConstraints(
        minWidth: value.minWidth,
        maxWidth: value.maxWidth,
        minHeight: value.minHeight,
        maxHeight: value.maxHeight,
      );

/// The funi constraints of Flutter's [value] (a `LayoutBuilder`).
funi.BoxConstraints funiBoxConstraints(m.BoxConstraints value) =>
    funi.BoxConstraints(
      minWidth: value.minWidth,
      maxWidth: value.maxWidth,
      minHeight: value.minHeight,
      maxHeight: value.maxHeight,
    );

m.ShapeBorder? flutterShapeBorderOrNull(funi.ShapeBorder? shape) =>
    switch (shape) {
      null => null,
      funi.RoundedRectangleBorder() => m.RoundedRectangleBorder(
        side: flutterBorderSide(shape.side),
        borderRadius: flutterBorderRadius(shape.borderRadius),
      ),
      funi.StadiumBorder() => m.StadiumBorder(
        side: flutterBorderSide(shape.side),
      ),
    };

/// The Flutter outlined border of a funi shape (the shape of a button).
m.OutlinedBorder? flutterOutlinedBorderOrNull(funi.ShapeBorder? shape) =>
    flutterShapeBorderOrNull(shape) as m.OutlinedBorder?;

/// The Flutter image provider of a funi image. On the web, a network
/// image falls back to an html `<img>` element when its bytes cannot be
/// fetched (a host of another origin without a CORS header): it shows
/// as in the html renderer, which uses `<img>`.
m.ImageProvider flutterImageProvider(funi.ImageProvider image) =>
    switch (image) {
      funi.NetworkImage(:final url) => m.NetworkImage(
        url,
        webHtmlElementStrategy: m.WebHtmlElementStrategy.fallback,
      ),
      funi.AssetImage(:final assetName, :final package) => m.AssetImage(
        assetName,
        package: package,
      ),
      funi.MemoryImage(:final bytes) => m.MemoryImage(bytes),
    };

m.BoxFit? flutterBoxFit(funi.BoxFit? value) => switch (value) {
  null => null,
  funi.BoxFit.fill => m.BoxFit.fill,
  funi.BoxFit.contain => m.BoxFit.contain,
  funi.BoxFit.cover => m.BoxFit.cover,
  funi.BoxFit.fitWidth => m.BoxFit.fitWidth,
  funi.BoxFit.fitHeight => m.BoxFit.fitHeight,
  funi.BoxFit.none => m.BoxFit.none,
  funi.BoxFit.scaleDown => m.BoxFit.scaleDown,
};

/// The const Flutter icons of the funi icons: a non const `IconData` would
/// break the icon tree shaking of the release builds.
const _icons = <int, m.IconData>{
  0xe047: m.Icons.add,
  0xe516: m.Icons.remove,
  0xe514: m.Icons.refresh,
  0xe3dc: m.Icons.menu,
  0xe092: m.Icons.arrow_back,
  0xe09b: m.Icons.arrow_forward,
  0xe15f: m.Icons.chevron_right,
  0xe15e: m.Icons.chevron_left,
  0xe03a: m.Icons.access_time,
  0xe122: m.Icons.calendar_today,
  0xe09a: m.Icons.arrow_drop_up,
  0xe098: m.Icons.arrow_drop_down,
  0xf107: m.Icons.home_outlined,
  0xee93: m.Icons.article_outlined,
  0xef11: m.Icons.calendar_today_outlined,
  0xef06: m.Icons.build_outlined,
  0xef1a: m.Icons.call_outlined,
  0xf128: m.Icons.info_outlined,
  0xef27: m.Icons.campaign_outlined,
  0xf1aa: m.Icons.mail_outlined,
  0xe30b: m.Icons.help_outline,
  0xf0d9: m.Icons.group_outlined,
  0xf33c: m.Icons.school_outlined,
  0xeea9: m.Icons.auto_awesome_outlined,
  0xf237: m.Icons.notifications_outlined,
  0xf2ac: m.Icons.place_outlined,
  0xe567: m.Icons.search,
  0xe497: m.Icons.person_outline,
  0xf4a1: m.Icons.visibility_outlined,
  0xf4a0: m.Icons.visibility_off_outlined,
  0xe156: m.Icons.check,
  0xe16a: m.Icons.close,
  0xe571: m.Icons.send,
  0xe59c: m.Icons.shopping_cart,
  0xe05a: m.Icons.add_shopping_cart,
  0xe1bb: m.Icons.delete_outline,
  0xe478: m.Icons.park,
  0xe217: m.Icons.eco,
  0xe190: m.Icons.content_copy,
  0xe3b1: m.Icons.lock_outline,
  0xe696: m.Icons.upload_file,
  0xe1a3: m.Icons.crop,
  0xe1a9: m.Icons.crop_free,
  0xe201: m.Icons.download,
  0xe332: m.Icons.image,
};

m.IconData? flutterIconData(funi.IconData? icon) {
  if (icon == null) {
    return null;
  }
  return _icons[icon.codePoint] ?? m.Icons.question_mark;
}

/// The Flutter theme of a funi theme: the funi roles on top of the native
/// scheme of the same seed (the roles funi does not have).
m.ThemeData flutterThemeData(funi.ThemeData theme) {
  final scheme = theme.colorScheme;
  final brightness = scheme.brightness == funi.Brightness.dark
      ? m.Brightness.dark
      : m.Brightness.light;
  final seedColor = scheme.seedColor;
  final base = seedColor != null
      ? m.ColorScheme.fromSeed(
          seedColor: flutterColor(seedColor),
          brightness: brightness,
          dynamicSchemeVariant: m.DynamicSchemeVariant.values.byName(
            (scheme.dynamicSchemeVariant ?? funi.DynamicSchemeVariant.tonalSpot)
                .name,
          ),
        )
      : (brightness == m.Brightness.dark
            ? const m.ColorScheme.dark()
            : const m.ColorScheme.light());
  final text = theme.textTheme;
  m.Color c(funi.Color color) => flutterColor(color);
  m.TextStyle t(funi.TextStyle style) => flutterTextStyle(style);
  // One family in every style: the native ThemeData's too (the styles of
  // the native widgets not taken from the text theme).
  final families = {for (final style in text.styles) style.fontFamily};
  final fontFamily = families.length == 1 ? families.single : null;
  final icons = theme.iconTheme;
  final appBar = theme.appBarTheme;
  final card = theme.cardTheme;
  final tile = theme.listTileTheme;
  final divider = theme.dividerTheme;
  final fab = theme.floatingActionButtonTheme;
  return m.ThemeData(
    fontFamily: fontFamily,
    scaffoldBackgroundColor: c(theme.scaffoldBackgroundColor),
    canvasColor: c(theme.canvasColor),
    // Null without values: Flutter's default (an empty one would make the
    // icons black87 in a dark theme).
    iconTheme: icons.color == null && icons.size == null
        ? null
        : m.IconThemeData(
            color:
                flutterColorOrNull(icons.color) ??
                (brightness == m.Brightness.dark
                    ? const m.Color(0xFFFFFFFF)
                    : const m.Color(0xDD000000)),
            size: icons.size,
          ),
    appBarTheme: m.AppBarThemeData(
      backgroundColor: flutterColorOrNull(appBar.backgroundColor),
      foregroundColor: flutterColorOrNull(appBar.foregroundColor),
      centerTitle: appBar.centerTitle,
      titleTextStyle: flutterTextStyleOrNull(appBar.titleTextStyle),
      toolbarHeight: appBar.toolbarHeight,
      elevation: appBar.elevation,
      scrolledUnderElevation: appBar.scrolledUnderElevation,
    ),
    cardTheme: m.CardThemeData(
      color: flutterColorOrNull(card.color),
      elevation: card.elevation,
      margin: flutterEdgeInsetsOrNull(card.margin),
      shape: flutterShapeBorderOrNull(card.shape),
    ),
    listTileTheme: m.ListTileThemeData(
      iconColor: flutterColorOrNull(tile.iconColor),
      textColor: flutterColorOrNull(tile.textColor),
      selectedColor: flutterColorOrNull(tile.selectedColor),
      titleTextStyle: flutterTextStyleOrNull(tile.titleTextStyle),
      subtitleTextStyle: flutterTextStyleOrNull(tile.subtitleTextStyle),
      contentPadding: flutterEdgeInsetsOrNull(tile.contentPadding),
      minVerticalPadding: tile.minVerticalPadding,
      tileColor: flutterColorOrNull(tile.tileColor),
      selectedTileColor: flutterColorOrNull(tile.selectedTileColor),
    ),
    dividerTheme: m.DividerThemeData(
      color: flutterColorOrNull(divider.color),
      thickness: divider.thickness,
      space: divider.space,
    ),
    floatingActionButtonTheme: m.FloatingActionButtonThemeData(
      backgroundColor: flutterColorOrNull(fab.backgroundColor),
      foregroundColor: flutterColorOrNull(fab.foregroundColor),
      elevation: fab.elevation,
      shape: flutterShapeBorderOrNull(fab.shape),
    ),
    filledButtonTheme: m.FilledButtonThemeData(
      style: flutterButtonStyleOrNull(theme.filledButtonTheme.style),
    ),
    elevatedButtonTheme: m.ElevatedButtonThemeData(
      style: flutterButtonStyleOrNull(theme.elevatedButtonTheme.style),
    ),
    outlinedButtonTheme: m.OutlinedButtonThemeData(
      style: flutterButtonStyleOrNull(theme.outlinedButtonTheme.style),
    ),
    textButtonTheme: m.TextButtonThemeData(
      style: flutterButtonStyleOrNull(theme.textButtonTheme.style),
    ),
    iconButtonTheme: m.IconButtonThemeData(
      style: flutterButtonStyleOrNull(theme.iconButtonTheme.style),
    ),
    inputDecorationTheme: flutterInputDecorationTheme(
      theme.inputDecorationTheme,
    ),
    checkboxTheme: flutterCheckboxTheme(theme.checkboxTheme),
    switchTheme: flutterSwitchTheme(theme.switchTheme),
    // One density everywhere: Flutter's default is compact on the desktop
    // platforms (and in a desktop browser), a list tile 8px smaller than on
    // a phone and in the jaspr rendering.
    visualDensity: m.VisualDensity.standard,
    // One tap target everywhere: Flutter's default shrinks it on the
    // desktop platforms (a button 40px high, 48 on a phone); the css of the
    // jaspr rendering gives the 48px of a phone.
    materialTapTargetSize: m.MaterialTapTargetSize.padded,
    colorScheme: base.copyWith(
      primary: c(scheme.primary),
      onPrimary: c(scheme.onPrimary),
      primaryContainer: c(scheme.primaryContainer),
      onPrimaryContainer: c(scheme.onPrimaryContainer),
      secondary: c(scheme.secondary),
      onSecondary: c(scheme.onSecondary),
      secondaryContainer: c(scheme.secondaryContainer),
      onSecondaryContainer: c(scheme.onSecondaryContainer),
      tertiary: c(scheme.tertiary),
      onTertiary: c(scheme.onTertiary),
      error: c(scheme.error),
      onError: c(scheme.onError),
      surface: c(scheme.surface),
      onSurface: c(scheme.onSurface),
      onSurfaceVariant: c(scheme.onSurfaceVariant),
      surfaceContainerLow: c(scheme.surfaceContainerLow),
      surfaceContainerHighest: c(scheme.surfaceContainerHighest),
      outline: c(scheme.outline),
      outlineVariant: c(scheme.outlineVariant),
      shadow: c(scheme.shadow),
      inverseSurface: c(scheme.inverseSurface),
      onInverseSurface: c(scheme.onInverseSurface),
      inversePrimary: c(scheme.inversePrimary),
      tertiaryContainer: c(scheme.tertiaryContainer),
      onTertiaryContainer: c(scheme.onTertiaryContainer),
      errorContainer: c(scheme.errorContainer),
      onErrorContainer: c(scheme.onErrorContainer),
      surfaceDim: c(scheme.surfaceDim),
      surfaceBright: c(scheme.surfaceBright),
      surfaceContainerLowest: c(scheme.surfaceContainerLowest),
      surfaceContainer: c(scheme.surfaceContainer),
      surfaceContainerHigh: c(scheme.surfaceContainerHigh),
      scrim: c(scheme.scrim),
      surfaceTint: c(scheme.surfaceTint),
    ),
    textTheme: m.TextTheme(
      displayLarge: t(text.displayLarge),
      displayMedium: t(text.displayMedium),
      displaySmall: t(text.displaySmall),
      headlineLarge: t(text.headlineLarge),
      headlineMedium: t(text.headlineMedium),
      headlineSmall: t(text.headlineSmall),
      titleLarge: t(text.titleLarge),
      titleMedium: t(text.titleMedium),
      titleSmall: t(text.titleSmall),
      labelLarge: t(text.labelLarge),
      labelMedium: t(text.labelMedium),
      labelSmall: t(text.labelSmall),
      bodyLarge: t(text.bodyLarge),
      bodyMedium: t(text.bodyMedium),
      bodySmall: t(text.bodySmall),
    ),
  );
}

/// The Flutter locale of a funi one.
m.Locale flutterLocale(funi.Locale locale) => m.Locale.fromSubtags(
  languageCode: locale.languageCode,
  scriptCode: locale.scriptCode,
  countryCode: locale.countryCode,
);

/// The funi locale of a Flutter one.
funi.Locale funiLocale(m.Locale locale) => funi.Locale.fromSubtags(
  languageCode: locale.languageCode,
  scriptCode: locale.scriptCode,
  countryCode: locale.countryCode,
);

const _funiFontWeights = [
  funi.FontWeight.w100,
  funi.FontWeight.w200,
  funi.FontWeight.w300,
  funi.FontWeight.w400,
  funi.FontWeight.w500,
  funi.FontWeight.w600,
  funi.FontWeight.w700,
  funi.FontWeight.w800,
  funi.FontWeight.w900,
];

funi.Color _funiColor(m.Color color) => funi.Color(color.toARGB32());

/// The funi size of a Flutter one.
funi.Size funiSize(m.Size size) => funi.Size(size.width, size.height);

funi.Color? _funiColorOrNull(m.Color? color) =>
    color == null ? null : _funiColor(color);

funi.TextStyle? _funiTextStyleOrNull(m.TextStyle? style) =>
    style == null ? null : _funiTextStyle(style, const funi.TextStyle());

funi.EdgeInsets? _funiEdgeInsetsOrNull(m.EdgeInsetsGeometry? value) {
  if (value == null) {
    return null;
  }
  final insets = value.resolve(m.TextDirection.ltr);
  return funi.EdgeInsets.fromLTRB(
    insets.left,
    insets.top,
    insets.right,
    insets.bottom,
  );
}

/// The funi side of a Flutter one.
funi.BorderSide _funiBorderSide(m.BorderSide side) =>
    side.style == m.BorderStyle.none
    ? funi.BorderSide.none
    : funi.BorderSide(color: _funiColor(side.color), width: side.width);

/// The funi shape of a Flutter one: a rounded rectangle or a stadium (null
/// for the others: the funi default).
funi.ShapeBorder? _funiShapeOrNull(m.ShapeBorder? shape) {
  if (shape is m.StadiumBorder) {
    return funi.StadiumBorder(side: _funiBorderSide(shape.side));
  }
  if (shape is! m.RoundedRectangleBorder) {
    return null;
  }
  final radius = shape.borderRadius.resolve(m.TextDirection.ltr);
  funi.Radius r(m.Radius value) => funi.Radius.circular(value.x);
  return funi.RoundedRectangleBorder(
    side: _funiBorderSide(shape.side),
    borderRadius: funi.BorderRadius.only(
      topLeft: r(radius.topLeft),
      topRight: r(radius.topRight),
      bottomLeft: r(radius.bottomLeft),
      bottomRight: r(radius.bottomRight),
    ),
  );
}

/// The funi text style of a Flutter one (its color, font, size, weight,
/// spacing), the fields it leaves null taken from [base].
funi.TextStyle _funiTextStyle(m.TextStyle? style, funi.TextStyle base) {
  if (style == null) {
    return base;
  }
  final color = style.color;
  final weight = style.fontWeight;
  final fontStyle = style.fontStyle;
  return funi.TextStyle(
    color: color == null ? base.color : _funiColor(color),
    backgroundColor: base.backgroundColor,
    fontSize: style.fontSize ?? base.fontSize,
    fontWeight: weight == null
        ? base.fontWeight
        : _funiFontWeights[m.FontWeight.values.indexOf(weight)],
    fontStyle: fontStyle == null
        ? base.fontStyle
        : (fontStyle == m.FontStyle.italic
              ? funi.FontStyle.italic
              : funi.FontStyle.normal),
    fontFamily: style.fontFamily ?? base.fontFamily,
    letterSpacing: style.letterSpacing ?? base.letterSpacing,
    height: style.height ?? base.height,
    decoration: base.decoration,
    decorationColor: base.decorationColor,
  );
}

/// The funi theme of a Flutter one (its color scheme and its type scale):
/// what the funi widgets of a Flutter app see ([FuniWidget]).
funi.ThemeData funiThemeData(m.ThemeData theme) {
  final scheme = theme.colorScheme;
  final text = theme.textTheme;
  const base = funi.TextTheme();
  funi.Color c(m.Color color) => _funiColor(color);
  return funi.ThemeData(
    colorScheme: funi.ColorScheme(
      brightness: scheme.brightness == m.Brightness.dark
          ? funi.Brightness.dark
          : funi.Brightness.light,
      primary: c(scheme.primary),
      onPrimary: c(scheme.onPrimary),
      primaryContainer: c(scheme.primaryContainer),
      onPrimaryContainer: c(scheme.onPrimaryContainer),
      secondary: c(scheme.secondary),
      onSecondary: c(scheme.onSecondary),
      secondaryContainer: c(scheme.secondaryContainer),
      onSecondaryContainer: c(scheme.onSecondaryContainer),
      tertiary: c(scheme.tertiary),
      onTertiary: c(scheme.onTertiary),
      error: c(scheme.error),
      onError: c(scheme.onError),
      surface: c(scheme.surface),
      onSurface: c(scheme.onSurface),
      onSurfaceVariant: c(scheme.onSurfaceVariant),
      surfaceContainerLow: c(scheme.surfaceContainerLow),
      surfaceContainerHighest: c(scheme.surfaceContainerHighest),
      outline: c(scheme.outline),
      outlineVariant: c(scheme.outlineVariant),
      shadow: c(scheme.shadow),
      inverseSurface: c(scheme.inverseSurface),
      onInverseSurface: c(scheme.onInverseSurface),
      inversePrimary: c(scheme.inversePrimary),
      tertiaryContainer: c(scheme.tertiaryContainer),
      onTertiaryContainer: c(scheme.onTertiaryContainer),
      errorContainer: c(scheme.errorContainer),
      onErrorContainer: c(scheme.onErrorContainer),
      surfaceDim: c(scheme.surfaceDim),
      surfaceBright: c(scheme.surfaceBright),
      surfaceContainerLowest: c(scheme.surfaceContainerLowest),
      surfaceContainer: c(scheme.surfaceContainer),
      surfaceContainerHigh: c(scheme.surfaceContainerHigh),
      scrim: c(scheme.scrim),
      surfaceTint: c(scheme.surfaceTint),
    ),
    scaffoldBackgroundColor: c(theme.scaffoldBackgroundColor),
    canvasColor: c(theme.canvasColor),
    iconTheme: funi.IconThemeData(
      color: _funiColorOrNull(theme.iconTheme.color),
      size: theme.iconTheme.size,
    ),
    appBarTheme: funi.AppBarThemeData(
      backgroundColor: _funiColorOrNull(theme.appBarTheme.backgroundColor),
      foregroundColor: _funiColorOrNull(theme.appBarTheme.foregroundColor),
      centerTitle: theme.appBarTheme.centerTitle,
      titleTextStyle: _funiTextStyleOrNull(theme.appBarTheme.titleTextStyle),
      toolbarHeight: theme.appBarTheme.toolbarHeight,
      elevation: theme.appBarTheme.elevation,
      scrolledUnderElevation: theme.appBarTheme.scrolledUnderElevation,
    ),
    cardTheme: funi.CardThemeData(
      color: _funiColorOrNull(theme.cardTheme.color),
      elevation: theme.cardTheme.elevation,
      margin: _funiEdgeInsetsOrNull(theme.cardTheme.margin),
      shape: _funiShapeOrNull(theme.cardTheme.shape),
    ),
    listTileTheme: funi.ListTileThemeData(
      iconColor: _funiColorOrNull(theme.listTileTheme.iconColor),
      textColor: _funiColorOrNull(theme.listTileTheme.textColor),
      selectedColor: _funiColorOrNull(theme.listTileTheme.selectedColor),
      titleTextStyle: _funiTextStyleOrNull(theme.listTileTheme.titleTextStyle),
      subtitleTextStyle: _funiTextStyleOrNull(
        theme.listTileTheme.subtitleTextStyle,
      ),
      contentPadding: _funiEdgeInsetsOrNull(theme.listTileTheme.contentPadding),
      minVerticalPadding: theme.listTileTheme.minVerticalPadding,
      tileColor: _funiColorOrNull(theme.listTileTheme.tileColor),
      selectedTileColor: _funiColorOrNull(
        theme.listTileTheme.selectedTileColor,
      ),
    ),
    dividerTheme: funi.DividerThemeData(
      color: _funiColorOrNull(theme.dividerTheme.color),
      thickness: theme.dividerTheme.thickness,
      space: theme.dividerTheme.space,
    ),
    floatingActionButtonTheme: funi.FloatingActionButtonThemeData(
      backgroundColor: _funiColorOrNull(
        theme.floatingActionButtonTheme.backgroundColor,
      ),
      foregroundColor: _funiColorOrNull(
        theme.floatingActionButtonTheme.foregroundColor,
      ),
      elevation: theme.floatingActionButtonTheme.elevation,
      shape: _funiShapeOrNull(theme.floatingActionButtonTheme.shape),
    ),
    filledButtonTheme: funi.FilledButtonThemeData(
      style: funiButtonStyleOrNull(theme.filledButtonTheme.style),
    ),
    elevatedButtonTheme: funi.ElevatedButtonThemeData(
      style: funiButtonStyleOrNull(theme.elevatedButtonTheme.style),
    ),
    outlinedButtonTheme: funi.OutlinedButtonThemeData(
      style: funiButtonStyleOrNull(theme.outlinedButtonTheme.style),
    ),
    textButtonTheme: funi.TextButtonThemeData(
      style: funiButtonStyleOrNull(theme.textButtonTheme.style),
    ),
    iconButtonTheme: funi.IconButtonThemeData(
      style: funiButtonStyleOrNull(theme.iconButtonTheme.style),
    ),
    inputDecorationTheme: _funiInputDecorationTheme(theme.inputDecorationTheme),
    checkboxTheme: _funiCheckboxTheme(theme.checkboxTheme),
    switchTheme: _funiSwitchTheme(theme.switchTheme),
    textTheme: funi.TextTheme(
      displayLarge: _funiTextStyle(text.displayLarge, base.displayLarge),
      displayMedium: _funiTextStyle(text.displayMedium, base.displayMedium),
      displaySmall: _funiTextStyle(text.displaySmall, base.displaySmall),
      headlineLarge: _funiTextStyle(text.headlineLarge, base.headlineLarge),
      headlineMedium: _funiTextStyle(text.headlineMedium, base.headlineMedium),
      headlineSmall: _funiTextStyle(text.headlineSmall, base.headlineSmall),
      titleLarge: _funiTextStyle(text.titleLarge, base.titleLarge),
      titleMedium: _funiTextStyle(text.titleMedium, base.titleMedium),
      titleSmall: _funiTextStyle(text.titleSmall, base.titleSmall),
      labelLarge: _funiTextStyle(text.labelLarge, base.labelLarge),
      labelMedium: _funiTextStyle(text.labelMedium, base.labelMedium),
      labelSmall: _funiTextStyle(text.labelSmall, base.labelSmall),
      bodyLarge: _funiTextStyle(text.bodyLarge, base.bodyLarge),
      bodyMedium: _funiTextStyle(text.bodyMedium, base.bodyMedium),
      bodySmall: _funiTextStyle(text.bodySmall, base.bodySmall),
    ),
  );
}

/// The Flutter theme mode of a funi one.
m.ThemeMode flutterThemeMode(funi.ThemeMode mode) => switch (mode) {
  funi.ThemeMode.system => m.ThemeMode.system,
  funi.ThemeMode.light => m.ThemeMode.light,
  funi.ThemeMode.dark => m.ThemeMode.dark,
};

/// The funi brightness of a Flutter one.
funi.Brightness funiBrightness(m.Brightness brightness) =>
    brightness == m.Brightness.dark
    ? funi.Brightness.dark
    : funi.Brightness.light;

final _funiWidgetStates = {
  for (final state in funi.WidgetState.values) state.name: state,
};

final _flutterWidgetStates = {
  for (final state in m.WidgetState.values) state.name: state,
};

/// The funi states of Flutter states (the same names).
Set<funi.WidgetState> funiWidgetStates(Set<m.WidgetState> states) => {
  for (final state in states) ?_funiWidgetStates[state.name],
};

/// The Flutter states of funi states.
Set<m.WidgetState> flutterWidgetStates(Set<funi.WidgetState> states) => {
  for (final state in states) ?_flutterWidgetStates[state.name],
};

/// The Flutter property of a funi one, its values converted.
m.WidgetStateProperty<R?>? _flutterProperty<T, R>(
  funi.WidgetStateProperty<T?>? property,
  R Function(T value) convert,
) => property == null
    ? null
    : m.WidgetStateProperty.resolveWith((states) {
        final value = property.resolve(funiWidgetStates(states));
        return value == null ? null : convert(value);
      });

/// The funi property of a Flutter one, its values converted.
funi.WidgetStateProperty<R?>? _funiProperty<T, R>(
  m.WidgetStateProperty<T?>? property,
  R Function(T value) convert,
) => property == null
    ? null
    : funi.WidgetStateProperty.resolveWith((states) {
        final value = property.resolve(flutterWidgetStates(states));
        return value == null ? null : convert(value);
      });

/// The Flutter style of a funi button style.
m.ButtonStyle? flutterButtonStyleOrNull(funi.ButtonStyle? style) {
  if (style == null) {
    return null;
  }
  final iconAlignment = style.iconAlignment;
  return m.ButtonStyle(
    textStyle: _flutterProperty(style.textStyle, flutterTextStyle),
    backgroundColor: _flutterProperty(style.backgroundColor, flutterColor),
    foregroundColor: _flutterProperty(style.foregroundColor, flutterColor),
    overlayColor: _flutterProperty(style.overlayColor, flutterColor),
    elevation: _flutterProperty(style.elevation, (double value) => value),
    padding: _flutterProperty(style.padding, flutterEdgeInsets),
    minimumSize: _flutterProperty(
      style.minimumSize,
      (funi.Size size) => m.Size(size.width, size.height),
    ),
    iconColor: _flutterProperty(style.iconColor, flutterColor),
    iconSize: _flutterProperty(style.iconSize, (double value) => value),
    side: _flutterProperty(style.side, flutterBorderSide),
    shape: _flutterProperty(style.shape, flutterOutlinedBorder),
    iconAlignment: iconAlignment == null
        ? null
        : m.IconAlignment.values.byName(iconAlignment.name),
  );
}

/// The Flutter outlined border of a funi shape (a button's).
m.OutlinedBorder flutterOutlinedBorder(funi.ShapeBorder shape) =>
    flutterShapeBorderOrNull(shape)! as m.OutlinedBorder;

/// The funi style of a Flutter button style (a theme's: a `FuniWidget` in
/// a Flutter app).
funi.ButtonStyle? funiButtonStyleOrNull(m.ButtonStyle? style) {
  if (style == null) {
    return null;
  }
  final iconAlignment = style.iconAlignment;
  const empty = funi.TextStyle();
  return funi.ButtonStyle(
    textStyle: _funiProperty(
      style.textStyle,
      (m.TextStyle value) => _funiTextStyle(value, empty),
    ),
    backgroundColor: _funiProperty(style.backgroundColor, _funiColor),
    foregroundColor: _funiProperty(style.foregroundColor, _funiColor),
    overlayColor: _funiProperty(style.overlayColor, _funiColor),
    elevation: _funiProperty(style.elevation, (double value) => value),
    padding: _funiProperty(
      style.padding,
      (m.EdgeInsetsGeometry value) => _funiEdgeInsetsOrNull(value)!,
    ),
    minimumSize: _funiProperty(style.minimumSize, funiSize),
    iconColor: _funiProperty(style.iconColor, _funiColor),
    iconSize: _funiProperty(style.iconSize, (double value) => value),
    side: _funiProperty(style.side, _funiBorderSide),
    shape: _funiProperty(
      style.shape,
      (m.OutlinedBorder value) =>
          _funiShapeOrNull(value) ?? const funi.StadiumBorder(),
    ),
    iconAlignment: iconAlignment == null
        ? null
        : funi.IconAlignment.values.byName(iconAlignment.name),
  );
}

/// The Flutter border of a funi text field border.
m.InputBorder flutterInputBorder(funi.InputBorder border) => switch (border) {
  funi.NoInputBorder() => m.InputBorder.none,
  funi.UnderlineInputBorder(:final borderSide, :final borderRadius) =>
    m.UnderlineInputBorder(
      borderSide: flutterBorderSide(borderSide),
      borderRadius: flutterBorderRadius(borderRadius),
    ),
  funi.OutlineInputBorder(
    :final borderSide,
    :final borderRadius,
    :final gapPadding,
  ) =>
    m.OutlineInputBorder(
      borderSide: flutterBorderSide(borderSide),
      borderRadius: flutterBorderRadius(borderRadius),
      gapPadding: gapPadding,
    ),
};

/// [flutterInputBorder], null for null.
m.InputBorder? flutterInputBorderOrNull(funi.InputBorder? border) =>
    border == null ? null : flutterInputBorder(border);

funi.BorderRadius _funiBorderRadius(m.BorderRadiusGeometry value) {
  final radius = value.resolve(m.TextDirection.ltr);
  funi.Radius r(m.Radius value) => funi.Radius.circular(value.x);
  return funi.BorderRadius.only(
    topLeft: r(radius.topLeft),
    topRight: r(radius.topRight),
    bottomLeft: r(radius.bottomLeft),
    bottomRight: r(radius.bottomRight),
  );
}

/// The funi border of a Flutter text field border (null for the others).
funi.InputBorder? _funiInputBorderOrNull(m.InputBorder? border) {
  if (border == null) {
    return null;
  }
  if (identical(border, m.InputBorder.none)) {
    return funi.InputBorder.none;
  }
  if (border is m.UnderlineInputBorder) {
    return funi.UnderlineInputBorder(
      borderSide: _funiBorderSide(border.borderSide),
      borderRadius: _funiBorderRadius(border.borderRadius),
    );
  }
  if (border is m.OutlineInputBorder) {
    return funi.OutlineInputBorder(
      borderSide: _funiBorderSide(border.borderSide),
      borderRadius: _funiBorderRadius(border.borderRadius),
      gapPadding: border.gapPadding,
    );
  }
  return null;
}

/// The Flutter defaults of the text fields of a funi theme.
m.InputDecorationThemeData flutterInputDecorationTheme(
  funi.InputDecorationThemeData theme,
) => m.InputDecorationThemeData(
  labelStyle: flutterTextStyleOrNull(theme.labelStyle),
  floatingLabelStyle: flutterTextStyleOrNull(theme.floatingLabelStyle),
  helperStyle: flutterTextStyleOrNull(theme.helperStyle),
  hintStyle: flutterTextStyleOrNull(theme.hintStyle),
  errorStyle: flutterTextStyleOrNull(theme.errorStyle),
  floatingLabelBehavior: m.FloatingLabelBehavior.values.byName(
    theme.floatingLabelBehavior.name,
  ),
  isDense: theme.isDense,
  contentPadding: flutterEdgeInsetsOrNull(theme.contentPadding),
  prefixIconColor: flutterColorOrNull(theme.prefixIconColor),
  suffixIconColor: flutterColorOrNull(theme.suffixIconColor),
  filled: theme.filled,
  fillColor: flutterColorOrNull(theme.fillColor),
  hoverColor: flutterColorOrNull(theme.hoverColor),
  errorBorder: flutterInputBorderOrNull(theme.errorBorder),
  focusedBorder: flutterInputBorderOrNull(theme.focusedBorder),
  focusedErrorBorder: flutterInputBorderOrNull(theme.focusedErrorBorder),
  disabledBorder: flutterInputBorderOrNull(theme.disabledBorder),
  enabledBorder: flutterInputBorderOrNull(theme.enabledBorder),
  border: flutterInputBorderOrNull(theme.border),
);

funi.InputDecorationThemeData _funiInputDecorationTheme(
  m.InputDecorationThemeData theme,
) {
  funi.TextStyle? style(Object? value) =>
      value is m.TextStyle ? _funiTextStyleOrNull(value) : null;
  funi.Color? color(Object? value) =>
      value is m.Color ? _funiColorOrNull(value) : null;
  return funi.InputDecorationThemeData(
    labelStyle: style(theme.labelStyle),
    floatingLabelStyle: style(theme.floatingLabelStyle),
    helperStyle: style(theme.helperStyle),
    hintStyle: style(theme.hintStyle),
    errorStyle: style(theme.errorStyle),
    floatingLabelBehavior: funi.FloatingLabelBehavior.values.byName(
      theme.floatingLabelBehavior.name,
    ),
    isDense: theme.isDense,
    contentPadding: _funiEdgeInsetsOrNull(theme.contentPadding),
    prefixIconColor: color(theme.prefixIconColor),
    suffixIconColor: color(theme.suffixIconColor),
    filled: theme.filled,
    fillColor: color(theme.fillColor),
    hoverColor: color(theme.hoverColor),
    errorBorder: _funiInputBorderOrNull(theme.errorBorder),
    focusedBorder: _funiInputBorderOrNull(theme.focusedBorder),
    focusedErrorBorder: _funiInputBorderOrNull(theme.focusedErrorBorder),
    disabledBorder: _funiInputBorderOrNull(theme.disabledBorder),
    enabledBorder: _funiInputBorderOrNull(theme.enabledBorder),
    border: _funiInputBorderOrNull(theme.border),
  );
}

/// The Flutter checkbox theme of a funi one.
m.CheckboxThemeData flutterCheckboxTheme(funi.CheckboxThemeData theme) =>
    m.CheckboxThemeData(
      fillColor: _flutterProperty(theme.fillColor, flutterColor),
      checkColor: _flutterProperty(theme.checkColor, flutterColor),
      overlayColor: _flutterProperty(theme.overlayColor, flutterColor),
      side: theme.side == null ? null : flutterBorderSide(theme.side!),
      shape: theme.shape == null ? null : flutterOutlinedBorder(theme.shape!),
    );

funi.CheckboxThemeData _funiCheckboxTheme(m.CheckboxThemeData theme) {
  final shape = _funiShapeOrNull(theme.shape);
  return funi.CheckboxThemeData(
    fillColor: _funiProperty(theme.fillColor, _funiColor),
    checkColor: _funiProperty(theme.checkColor, _funiColor),
    overlayColor: _funiProperty(theme.overlayColor, _funiColor),
    side: theme.side == null ? null : _funiBorderSide(theme.side!),
    shape: shape is funi.RoundedRectangleBorder ? shape : null,
  );
}

/// The Flutter switch theme of a funi one.
m.SwitchThemeData flutterSwitchTheme(funi.SwitchThemeData theme) =>
    m.SwitchThemeData(
      thumbColor: _flutterProperty(theme.thumbColor, flutterColor),
      trackColor: _flutterProperty(theme.trackColor, flutterColor),
      trackOutlineColor: _flutterProperty(
        theme.trackOutlineColor,
        flutterColor,
      ),
      overlayColor: _flutterProperty(theme.overlayColor, flutterColor),
    );

funi.SwitchThemeData _funiSwitchTheme(m.SwitchThemeData theme) =>
    funi.SwitchThemeData(
      thumbColor: _funiProperty(theme.thumbColor, _funiColor),
      trackColor: _funiProperty(theme.trackColor, _funiColor),
      trackOutlineColor: _funiProperty(theme.trackOutlineColor, _funiColor),
      overlayColor: _funiProperty(theme.overlayColor, _funiColor),
    );

/// The Flutter color property of a funi one.
m.WidgetStateProperty<m.Color?>? flutterColorPropertyOrNull(
  funi.WidgetStateProperty<funi.Color?>? property,
) => _flutterProperty(property, flutterColor);

/// The Flutter keyboard type of a funi one.
sv.TextInputType flutterTextInputType(funi.TextInputType type) =>
    type.index == funi.TextInputType.number.index
    ? sv.TextInputType.numberWithOptions(
        signed: type.signed ?? false,
        decimal: type.decimal ?? false,
      )
    : sv.TextInputType.values[type.index];

/// The Flutter text editing value of a funi one.
sv.TextEditingValue flutterTextEditingValue(funi.TextEditingValue value) =>
    sv.TextEditingValue(
      text: value.text,
      selection: sv.TextSelection(
        baseOffset: value.selection.baseOffset,
        extentOffset: value.selection.extentOffset,
      ),
    );

/// The funi text editing value of a Flutter one.
funi.TextEditingValue funiTextEditingValue(sv.TextEditingValue value) =>
    funi.TextEditingValue(
      text: value.text,
      selection: funi.TextSelection(
        baseOffset: value.selection.baseOffset,
        extentOffset: value.selection.extentOffset,
      ),
    );

/// The Flutter time of a funi one.
m.TimeOfDay flutterTimeOfDay(funi.TimeOfDay time) =>
    m.TimeOfDay(hour: time.hour, minute: time.minute);

/// The funi time of a Flutter one.
funi.TimeOfDay funiTimeOfDay(m.TimeOfDay time) =>
    funi.TimeOfDay(hour: time.hour, minute: time.minute);

/// Flutter's own Material localizations (those of the locale of the app),
/// behind funi's interface.
class FlutterMaterialLocalizations implements funi.MaterialLocalizations {
  /// The funi side of [native].
  const FlutterMaterialLocalizations(this.native);

  /// Flutter's localizations.
  final m.MaterialLocalizations native;

  @override
  String get okButtonLabel => native.okButtonLabel;

  @override
  String get cancelButtonLabel => native.cancelButtonLabel;

  @override
  String get datePickerHelpText => native.datePickerHelpText;

  @override
  String get unspecifiedDate => native.unspecifiedDate;

  @override
  String get previousMonthTooltip => native.previousMonthTooltip;

  @override
  String get nextMonthTooltip => native.nextMonthTooltip;

  @override
  String get selectYearSemanticsLabel => native.selectYearSemanticsLabel;

  @override
  String get timePickerDialHelpText => native.timePickerDialHelpText;

  @override
  String get timePickerInputHelpText => native.timePickerInputHelpText;

  @override
  String get timePickerHourLabel => native.timePickerHourLabel;

  @override
  String get timePickerMinuteLabel => native.timePickerMinuteLabel;

  @override
  String get invalidTimeLabel => native.invalidTimeLabel;

  @override
  String get anteMeridiemAbbreviation => native.anteMeridiemAbbreviation;

  @override
  String get postMeridiemAbbreviation => native.postMeridiemAbbreviation;

  @override
  List<String> get narrowWeekdays => native.narrowWeekdays;

  @override
  int get firstDayOfWeekIndex => native.firstDayOfWeekIndex;

  @override
  funi.TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) =>
      funi.TimeOfDayFormat.values.byName(
        native
            .timeOfDayFormat(alwaysUse24HourFormat: alwaysUse24HourFormat)
            .name,
      );

  @override
  String formatDecimal(int number) => native.formatDecimal(number);

  @override
  String formatHour(
    funi.TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  }) => native.formatHour(
    flutterTimeOfDay(timeOfDay),
    alwaysUse24HourFormat: alwaysUse24HourFormat,
  );

  @override
  String formatMinute(funi.TimeOfDay timeOfDay) =>
      native.formatMinute(flutterTimeOfDay(timeOfDay));

  @override
  String formatTimeOfDay(
    funi.TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  }) => native.formatTimeOfDay(
    flutterTimeOfDay(timeOfDay),
    alwaysUse24HourFormat: alwaysUse24HourFormat,
  );

  @override
  String formatYear(DateTime date) => native.formatYear(date);

  @override
  String formatCompactDate(DateTime date) => native.formatCompactDate(date);

  @override
  String formatShortDate(DateTime date) => native.formatShortDate(date);

  @override
  String formatMediumDate(DateTime date) => native.formatMediumDate(date);

  @override
  String formatFullDate(DateTime date) => native.formatFullDate(date);

  @override
  String formatMonthYear(DateTime date) => native.formatMonthYear(date);

  @override
  String formatShortMonthDay(DateTime date) => native.formatShortMonthDay(date);
}
