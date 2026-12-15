import 'dart:async';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart' as xf;
import 'package:desktop_drop/desktop_drop.dart' as dd;
import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/foundation.dart' as f;
import 'package:flutter/gestures.dart' as g;
import 'package:flutter/scheduler.dart' as s;
import 'package:flutter/services.dart' as sv;
import 'package:funi_ui/desktop_drop.dart' as funi;
import 'package:funi_ui/file_selector.dart' as funi;
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui/funi_ui_web.dart' as funi;
import 'package:funi_ui/link.dart' as funi;
import 'package:funi_ui/responsive.dart' as funi;
import 'package:funi_ui/vector_shape.dart' as funi;
import 'package:material_ui/material_ui.dart' as m;
import 'package:path_parsing/path_parsing.dart' as pp;
import 'package:tekartik_app_flutter_common_web_utils/url_strategy.dart' as web;
import 'package:url_launcher/link.dart' as ul;
import 'package:url_launcher/url_launcher.dart' as ul;

import 'values.dart';

/// The services of funi on Flutter's own (the clipboard, url_launcher).
class _FlutterPlatformServices implements FuniPlatformServices {
  const _FlutterPlatformServices();

  @override
  Future<void> setClipboardText(String text) =>
      sv.Clipboard.setData(sv.ClipboardData(text: text));

  @override
  Future<String?> getClipboardText() async =>
      (await sv.Clipboard.getData(sv.Clipboard.kTextPlain))?.text;

  @override
  Future<bool> launchUrl(Uri url, {String? webOnlyWindowName}) =>
      ul.launchUrl(url, webOnlyWindowName: webOnlyWindowName);

  @override
  Future<funi.XFile?> openFile({
    List<funi.XTypeGroup> acceptedTypeGroups = const [],
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    final file = await fs.openFile(
      acceptedTypeGroups: _typeGroups(acceptedTypeGroups),
      initialDirectory: initialDirectory,
      confirmButtonText: confirmButtonText,
    );
    return file == null ? null : _FlutterXFile(file);
  }

  /// A download on the web, file_selector's save dialog elsewhere (false
  /// where it has none: Android, iOS).
  @override
  Future<bool> saveFile(
    funi.XFile file, {
    List<funi.XTypeGroup> acceptedTypeGroups = const [],
    String? confirmButtonText,
  }) async {
    final bytes = await file.readAsBytes();
    final native = xf.XFile.fromData(
      bytes,
      name: file.name,
      mimeType: file.mimeType,
      length: bytes.length,
    );
    if (f.kIsWeb) {
      await native.saveTo(file.name);
      return true;
    }
    final fs.FileSaveLocation? location;
    try {
      location = await fs.getSaveLocation(
        acceptedTypeGroups: _typeGroups(acceptedTypeGroups),
        suggestedName: file.name,
        confirmButtonText: confirmButtonText,
      );
    } on UnimplementedError {
      return false;
    }
    if (location == null) {
      return false;
    }
    await native.saveTo(location.path);
    return true;
  }
}

List<fs.XTypeGroup> _typeGroups(List<funi.XTypeGroup> groups) => [
  for (final group in groups)
    fs.XTypeGroup(
      label: group.label,
      extensions: group.extensions,
      mimeTypes: group.mimeTypes,
      uniformTypeIdentifiers: group.uniformTypeIdentifiers,
      webWildCards: group.webWildCards,
    ),
];

/// A cross_file file as a funi one.
class _FlutterXFile extends funi.XFile {
  _FlutterXFile(this._file) : super.platform();

  final xf.XFile _file;

  @override
  String get name => _file.name;

  @override
  String? get mimeType => _file.mimeType;

  @override
  Future<int> length() => _file.length();

  @override
  Future<Uint8List> readAsBytes() => _file.readAsBytes();
}

funi.Offset _funiOffset(m.Offset offset) => funi.Offset(offset.dx, offset.dy);

m.MouseCursor _flutterCursor(funi.MouseCursor cursor) => switch (cursor.kind) {
  'basic' => m.SystemMouseCursors.basic,
  'click' => m.SystemMouseCursors.click,
  'text' => m.SystemMouseCursors.text,
  'forbidden' => m.SystemMouseCursors.forbidden,
  'move' => m.SystemMouseCursors.move,
  'grab' => m.SystemMouseCursors.grab,
  'grabbing' => m.SystemMouseCursors.grabbing,
  'precise' => m.SystemMouseCursors.precise,
  'resizeLeftRight' => m.SystemMouseCursors.resizeLeftRight,
  'resizeUpDown' => m.SystemMouseCursors.resizeUpDown,
  'resizeUpLeftDownRight' => m.SystemMouseCursors.resizeUpLeftDownRight,
  'resizeUpRightDownLeft' => m.SystemMouseCursors.resizeUpRightDownLeft,
  _ => m.MouseCursor.defer,
};

/// The Flutter platform of funi.
class FuniUiFlutter implements funi.FuniUi {
  /// The Flutter platform of funi, see [funiUiFlutter].
  const FuniUiFlutter();

  @override
  String get name => 'flutter';

  /// Runs [app]; on the web, a router app writes its route in the url as
  /// [urlStrategy] says (unless the page enforces one: `?url-strategy=`,
  /// `<meta name="url-strategy">`).
  @override
  void runApp(
    funi.Widget app, {
    FuniUrlStrategy urlStrategy = FuniUrlStrategy.hash,
  }) {
    funiPlatformServices = const _FlutterPlatformServices();
    funiWidgetsBinding = const _FlutterWidgetsBinding();
    web.webUseUrlStrategy(switch (urlStrategy) {
      FuniUrlStrategy.hash => web.WebUrlStrategy.hash,
      FuniUrlStrategy.path => web.WebUrlStrategy.path,
    });
    m.runApp(_toFlutter(app));
  }

  /// The Flutter widget of a funi [widget], to embed it in a Flutter app: a
  /// [FuniWidget] (the theme and the locale of the app).
  m.Widget widget(funi.Widget widget) {
    funiPlatformServices = const _FlutterPlatformServices();
    funiWidgetsBinding = const _FlutterWidgetsBinding();
    return FuniWidget(widget);
  }

  /// Loads [fonts], each file once. A `MaterialApp` loads its own
  /// (`MaterialApp.fonts`) without waiting, its first frames in the
  /// platform font: an app awaits this before [runApp] to start in its
  /// fonts, a test to lay out in them. A file that does not load is
  /// reported (`FlutterError.reportError`), the future completes anyway.
  Future<void> loadFonts(List<funi.FontAsset> fonts) => _loadFonts(fonts);
}

/// A funi widget in a Flutter app (`FuniWidget(const SomeFuniWidget())`
/// anywhere in its tree): the funi widgets below see the theme of the app
/// (`Theme.of`: its colors and its type scale, unless [theme] is given)
/// and its locale (`Localizations.localeOf`, with the funi
/// [localizationsDelegates] of their own messages). Native Flutter widgets
/// and funi ones mix freely: a funi app is built of Flutter widgets on this
/// renderer.
class FuniWidget extends m.StatelessWidget {
  /// Embeds [widget].
  const FuniWidget(
    this.widget, {
    super.key,
    this.theme,
    this.localizationsDelegates = const [],
  });

  /// The funi widget.
  final funi.Widget widget;

  /// The funi theme of [widget], the one of the app converted when null.
  final funi.ThemeData? theme;

  /// The delegates of the messages of the funi widgets (their gen-l10n
  /// `localizationsDelegates`), loaded for the locale of the app.
  final List<funi.LocalizationsDelegate<dynamic>> localizationsDelegates;

  @override
  m.Widget build(m.BuildContext context) {
    // A FuniWidget placed in a Flutter app by hand has no runApp of funi.
    funiWidgetsBinding = const _FlutterWidgetsBinding();
    final locale = m.Localizations.maybeLocaleOf(context);
    final brightness = m.MediaQuery.maybePlatformBrightnessOf(context);
    final size = m.MediaQuery.maybeSizeOf(context);
    funi.Widget child = funi.Theme(
      data: theme ?? funiThemeData(m.Theme.of(context)),
      child: locale == null
          ? widget
          : funi.Localizations(
              locale: funiLocale(locale),
              delegates: localizationsDelegates,
              child: widget,
            ),
    );
    if (brightness != null) {
      child = funi.MediaQuery(
        data: funi.MediaQueryData(
          size: size == null ? funi.Size.zero : funiSize(size),
          platformBrightness: funiBrightness(brightness),
          alwaysUse24HourFormat: m.MediaQuery.alwaysUse24HourFormatOf(context),
          disableAnimations: m.MediaQuery.disableAnimationsOf(context),
        ),
        child: child,
      );
    }
    return _cssTextHeight(_toFlutter(child));
  }
}

/// The Flutter activator of a funi one: the same key (the ids are
/// Flutter's) and the same modifiers.
m.ShortcutActivator _flutterActivator(funi.ShortcutActivator activator) =>
    switch (activator) {
      funi.SingleActivator() => m.SingleActivator(
        sv.LogicalKeyboardKey(activator.trigger.keyId),
        control: activator.control,
        shift: activator.shift,
        alt: activator.alt,
        meta: activator.meta,
        includeRepeats: activator.includeRepeats,
      ),
    };

/// A [funi.VectorShape]: a box of its size painted with its path, read by
/// screen readers as an image when it has a label.
m.Widget _vectorShape(funi.VectorShape shape, m.Key? key) {
  final size = shape.size;
  final label = shape.semanticLabel;
  final paint = m.CustomPaint(
    key: label == null ? key : null,
    size: m.Size(size.width, size.height),
    painter: _VectorShapePainter(shape),
  );
  return label == null
      ? paint
      : m.Semantics(key: key, label: label, image: true, child: paint);
}

/// The paths read from svg path data, by their data: a shape is built at
/// each build of its parent, its data is read once.
final _vectorPaths = <String, m.Path>{};

/// The path of [data], the `d` of an svg path; up to its first error when
/// it is not valid, as a browser draws it.
m.Path _vectorPath(String data) {
  final cached = _vectorPaths[data];
  if (cached != null) {
    return cached;
  }
  final path = m.Path();
  try {
    pp.writeSvgPathDataToPath(data, _PathWriter(path));
  } on StateError {
    // What was read before the error stays in the path.
  }
  if (_vectorPaths.length >= 200) {
    _vectorPaths.remove(_vectorPaths.keys.first);
  }
  return _vectorPaths[data] = path;
}

/// Writes the commands of an svg path to a Flutter [m.Path].
class _PathWriter extends pp.PathProxy {
  _PathWriter(this.path);

  final m.Path path;

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}

/// Paints a [funi.VectorShape]: its path scaled to the box and centered,
/// filled then outlined, as an svg `<path>` is.
class _VectorShapePainter extends m.CustomPainter {
  _VectorShapePainter(this.shape);

  final funi.VectorShape shape;

  @override
  void paint(m.Canvas canvas, m.Size size) {
    // The box may differ from the shape's own (a parent forcing a size):
    // fitted to the box it is given.
    final box = shape.viewBox;
    if (box.width <= 0 || box.height <= 0) {
      return;
    }
    final scaleX = size.width / box.width;
    final scaleY = size.height / box.height;
    final scale = scaleX < scaleY ? scaleX : scaleY;
    if (scale <= 0) {
      return;
    }
    final path = _vectorPath(shape.pathData);
    canvas.save();
    canvas.translate(
      (size.width - box.width * scale) / 2,
      (size.height - box.height * scale) / 2,
    );
    canvas.scale(scale, scale);
    final fill = shape.color;
    if (fill != null) {
      canvas.drawPath(path, m.Paint()..color = flutterColor(fill));
    }
    final stroke = shape.strokeColor;
    if (stroke != null && shape.strokeWidth > 0) {
      canvas.drawPath(
        path,
        m.Paint()
          ..style = m.PaintingStyle.stroke
          ..strokeWidth = shape.strokeWidth
          ..color = flutterColor(stroke),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VectorShapePainter oldDelegate) {
    final old = oldDelegate.shape;
    return old.pathData != shape.pathData ||
        old.viewBox != shape.viewBox ||
        old.color != shape.color ||
        old.strokeColor != shape.strokeColor ||
        old.strokeWidth != shape.strokeWidth;
  }
}

/// The rows of a [funi.ResponsiveGrid] [width] wide: the columns of css
/// grid's auto-fill, the items of a row stretched to its tallest.
m.Widget _responsiveGrid(funi.ResponsiveGrid grid, double width) {
  final children = _toFlutterList(grid.children);
  final columns = funi
      .responsiveGridColumns(
        width,
        minItemWidth: grid.minItemWidth,
        spacing: grid.spacing,
      )
      .clamp(1, children.isEmpty ? 1 : children.length);
  return m.Column(
    mainAxisSize: m.MainAxisSize.min,
    crossAxisAlignment: m.CrossAxisAlignment.stretch,
    children: [
      for (var start = 0; start < children.length; start += columns) ...[
        if (start > 0) m.SizedBox(height: grid.runSpacing),
        m.IntrinsicHeight(
          child: m.Row(
            crossAxisAlignment: m.CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) m.SizedBox(width: grid.spacing),
                // An empty track at the end of the last row, as css.
                m.Expanded(
                  child: start + column < children.length
                      ? children[start + column]
                      : const m.SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

/// The runs of a [funi.ResponsiveRow] [width] wide: css flex-wrap's, each
/// child at the top of its run, at the width of [funi.responsiveRowRuns].
m.Widget _responsiveRow(funi.ResponsiveRow row, double width) {
  final children = _toFlutterList([
    for (final child in row.children) child.child,
  ]);
  final runs = funi.responsiveRowRuns(
    width,
    minWidths: [for (final child in row.children) child.minWidth],
    flexes: [for (final child in row.children) child.flex],
    spacing: row.spacing,
  );
  var next = 0;
  return m.Column(
    mainAxisSize: m.MainAxisSize.min,
    crossAxisAlignment: m.CrossAxisAlignment.start,
    children: [
      for (final (index, widths) in runs.indexed) ...[
        if (index > 0) m.SizedBox(height: row.runSpacing),
        m.Row(
          mainAxisSize: m.MainAxisSize.min,
          crossAxisAlignment: m.CrossAxisAlignment.start,
          children: [
            for (final (column, childWidth) in widths.indexed) ...[
              if (column > 0) m.SizedBox(width: row.spacing),
              m.SizedBox(width: childWidth, child: children[next++]),
            ],
          ],
        ),
      ],
    ],
  );
}

/// The text height of css: the leading split evenly above and below the
/// line (Flutter's default puts it in proportion to the ascent and the
/// descent), so a `height` places the text as a browser does.
const _cssTextHeightBehavior = m.TextHeightBehavior(
  leadingDistribution: m.TextLeadingDistribution.even,
);

/// [child] with the text height of css.
m.Widget _cssTextHeight(m.Widget child) => m.DefaultTextHeightBehavior(
  textHeightBehavior: _cssTextHeightBehavior,
  child: child,
);

/// The Flutter platform of funi: `funiUiFlutter.runApp(const MyApp())`.
const funiUiFlutter = FuniUiFlutter();

/// The native key of a funi key.
m.Key? _key(funi.Key? key) => key == null ? null : m.ValueKey<funi.Key>(key);

m.Widget? _toFlutterOrNull(funi.Widget? widget) =>
    widget == null ? null : _toFlutter(widget);

/// Converts a funi widget into a Flutter widget.
///
/// The funi widgets with a build (stateless, stateful) become hosts that
/// call it in their own native build, with their own native context, so a
/// rebuild is as local as in Flutter. The primitives are converted at once.
m.Widget _toFlutter(funi.Widget widget) => switch (widget) {
  funi.PrimitiveWidget() => _primitive(widget),
  // The funi theme must reach the native Material widgets too.
  funi.Theme() => m.Theme(
    data: flutterThemeData(widget.data),
    child: _FuniStatelessHost(widget),
  ),
  // The native radios below look for a native group (of any type: the
  // funi group is the nearest one, whatever its type).
  funi.RadioGroup() => m.RadioGroup<Object?>(
    groupValue: widget.groupValue,
    onChanged: widget.select,
    child: _FuniStatelessHost(widget),
  ),
  funi.StatelessWidget() => _FuniStatelessHost(widget),
  funi.StatefulWidget() => _FuniStatefulHost(widget),
  funi.InheritedWidget() => _FuniInheritedHost(widget),
  _ => throw UnsupportedError(
    'funi_ui_flutter: ${widget.runtimeType} is not a funi widget '
    '(extend StatelessWidget, StatefulWidget or InheritedWidget)',
  ),
};

/// Converts a primitive: no default case, a new primitive does not compile
/// until it is mapped here.
m.Widget _primitive(funi.PrimitiveWidget widget) {
  final key = _key(widget.key);
  return switch (widget) {
    funi.Text(:final data?) => _FontsFresh(
      key: key,
      child: m.Text(
        data,
        style: flutterTextStyleOrNull(widget.style),
        textAlign: flutterTextAlign(widget.textAlign),
        maxLines: widget.maxLines,
        overflow: flutterTextOverflow(widget.overflow),
      ),
    ),
    funi.Text() => _FuniRichText(widget, key: key),
    funi.Icon() => m.Icon(
      flutterIconData(widget.icon),
      key: key,
      size: widget.size,
      color: flutterColorOrNull(widget.color),
      semanticLabel: widget.semanticLabel,
    ),
    funi.VectorShape() => _vectorShape(widget, key),
    funi.Image() => m.Image(
      image: flutterImageProvider(widget.image),
      key: key,
      width: widget.width,
      height: widget.height,
      fit: flutterBoxFit(widget.fit),
      semanticLabel: widget.semanticLabel,
      // A failed image keeps its size, empty (as a broken html image
      // without its icon), instead of reporting an error.
      errorBuilder: (context, error, stackTrace) =>
          m.SizedBox(width: widget.width, height: widget.height),
    ),
    funi.Center() => m.Center(key: key, child: _toFlutterOrNull(widget.child)),
    funi.Row() => m.Row(
      key: key,
      mainAxisAlignment: flutterMainAxisAlignment(widget.mainAxisAlignment),
      crossAxisAlignment: flutterCrossAxisAlignment(widget.crossAxisAlignment),
      mainAxisSize: flutterMainAxisSize(widget.mainAxisSize),
      children: _toFlutterList(widget.children),
    ),
    funi.Column() => m.Column(
      key: key,
      mainAxisAlignment: flutterMainAxisAlignment(widget.mainAxisAlignment),
      crossAxisAlignment: flutterCrossAxisAlignment(widget.crossAxisAlignment),
      mainAxisSize: flutterMainAxisSize(widget.mainAxisSize),
      children: _toFlutterList(widget.children),
    ),
    funi.Expanded() => m.Expanded(
      key: key,
      flex: widget.flex,
      child: _toFlutter(widget.child),
    ),
    funi.Flexible() => m.Flexible(
      key: key,
      flex: widget.flex,
      fit: widget.fit == funi.FlexFit.tight ? m.FlexFit.tight : m.FlexFit.loose,
      child: _toFlutter(widget.child),
    ),
    funi.SizedBox() => m.SizedBox(
      key: key,
      width: widget.width,
      height: widget.height,
      child: _toFlutterOrNull(widget.child),
    ),
    funi.Padding() => m.Padding(
      key: key,
      padding: flutterEdgeInsets(widget.padding),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.Container() => m.Container(
      key: key,
      padding: flutterEdgeInsetsOrNull(widget.padding),
      margin: flutterEdgeInsetsOrNull(widget.margin),
      color: flutterColorOrNull(widget.color),
      decoration: flutterBoxDecorationOrNull(widget.decoration),
      width: widget.width,
      height: widget.height,
      constraints: flutterBoxConstraintsOrNull(widget.constraints),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.ClipRRect() => m.ClipRRect(
      key: key,
      borderRadius: flutterBorderRadius(widget.borderRadius),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.IntrinsicHeight() => m.IntrinsicHeight(
      key: key,
      child: _toFlutterOrNull(widget.child),
    ),
    funi.Wrap() => m.Wrap(
      key: key,
      alignment: flutterWrapAlignment(widget.alignment),
      spacing: widget.spacing,
      runSpacing: widget.runSpacing,
      crossAxisAlignment: flutterWrapCrossAlignment(widget.crossAxisAlignment),
      children: _toFlutterList(widget.children),
    ),
    funi.Align() => m.Align(
      key: key,
      alignment: flutterAlignment(widget.alignment),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.Stack() => m.Stack(
      key: key,
      alignment: flutterAlignment(widget.alignment),
      fit: widget.fit == funi.StackFit.expand
          ? m.StackFit.expand
          : m.StackFit.loose,
      clipBehavior: flutterClip(widget.clipBehavior),
      children: _toFlutterList(widget.children),
    ),
    funi.Positioned() => m.Positioned(
      key: key,
      left: widget.left,
      top: widget.top,
      right: widget.right,
      bottom: widget.bottom,
      width: widget.width,
      height: widget.height,
      child: _toFlutter(widget.child),
    ),
    funi.AnimatedPositioned() => m.AnimatedPositioned(
      key: key,
      left: widget.left,
      top: widget.top,
      right: widget.right,
      bottom: widget.bottom,
      width: widget.width,
      height: widget.height,
      duration: widget.duration,
      curve: flutterCurve(widget.curve),
      child: _toFlutter(widget.child),
    ),
    funi.Opacity() => m.Opacity(
      key: key,
      opacity: widget.opacity,
      child: _toFlutterOrNull(widget.child),
    ),
    funi.AnimatedOpacity() => m.AnimatedOpacity(
      key: key,
      opacity: widget.opacity,
      duration: widget.duration,
      curve: flutterCurve(widget.curve),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.Transform(:final offset?) => m.Transform.translate(
      key: key,
      offset: m.Offset(offset.dx, offset.dy),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.Transform() => m.Transform.scale(
      key: key,
      scaleX: widget.scaleX,
      scaleY: widget.scaleY,
      alignment: flutterAlignment(widget.alignment),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.IgnorePointer() => m.IgnorePointer(
      key: key,
      ignoring: widget.ignoring,
      child: _toFlutterOrNull(widget.child),
    ),
    funi.AnimatedScale() => m.AnimatedScale(
      key: key,
      scale: widget.scale,
      alignment: flutterAlignment(widget.alignment),
      duration: widget.duration,
      curve: flutterCurve(widget.curve),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.AnimatedSlide() => m.AnimatedSlide(
      key: key,
      offset: m.Offset(widget.offset.dx, widget.offset.dy),
      duration: widget.duration,
      curve: flutterCurve(widget.curve),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.DefaultTextStyle() => m.DefaultTextStyle.merge(
      key: key,
      style: flutterTextStyleOrNull(widget.style),
      child: _toFlutter(widget.child),
    ),
    // The whole box takes the taps, as an html element (Flutter's default
    // only where a child paints).
    funi.GestureDetector() => m.GestureDetector(
      key: key,
      behavior: m.HitTestBehavior.opaque,
      onTap: widget.onTap,
      onDoubleTap: widget.onDoubleTap,
      onLongPress: widget.onLongPress,
      // Started where the pointer went down, as on html: a handle dragged
      // from its edge moves with the whole drag.
      dragStartBehavior: g.DragStartBehavior.down,
      // Only when set: a pan recognizer takes the drags from a scroll view.
      onPanStart: _flutterPanStart(widget.onPanStart),
      onPanUpdate: _flutterPanUpdate(widget.onPanUpdate),
      onPanEnd: _flutterPanEnd(widget.onPanEnd),
      onPanCancel: widget.onPanCancel,
      child: _toFlutterOrNull(widget.child),
    ),
    funi.MouseRegion() => m.MouseRegion(
      key: key,
      cursor: _flutterCursor(widget.cursor),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.DropTarget() => dd.DropTarget(
      key: key,
      enable: widget.enable,
      onDragEntered: _flutterDropEvent(widget.onDragEntered),
      onDragUpdated: _flutterDropEvent(widget.onDragUpdated),
      onDragExited: _flutterDropEvent(widget.onDragExited),
      onDragDone: switch (widget.onDragDone) {
        final onDragDone? => (details) => onDragDone(
          funi.DropDoneDetails(
            // The files only, not the folders.
            files: [
              for (final file in details.files)
                if (file is dd.DropItemFile) _FlutterXFile(file),
            ],
            localPosition: _funiOffset(details.localPosition),
            globalPosition: _funiOffset(details.globalPosition),
          ),
        ),
        null => null,
      },
      child: _toFlutter(widget.child),
    ),
    // Exact: the funi constraints of Flutter's, the funi builder run in
    // a funi context of its own native element.
    funi.LayoutBuilder() => m.LayoutBuilder(
      key: key,
      builder: (context, constraints) => _toFlutter(
        widget.builder(
          _FuniBuildContext(context, () => widget),
          funiBoxConstraints(constraints),
        ),
      ),
    ),
    funi.ResponsiveGrid() => m.LayoutBuilder(
      key: key,
      builder: (context, constraints) =>
          _responsiveGrid(widget, constraints.maxWidth),
    ),
    funi.ResponsiveRow() => m.LayoutBuilder(
      key: key,
      builder: (context, constraints) =>
          _responsiveRow(widget, constraints.maxWidth),
    ),
    funi.SingleChildScrollView() => m.SingleChildScrollView(
      key: key,
      scrollDirection: widget.scrollDirection == funi.Axis.horizontal
          ? m.Axis.horizontal
          : m.Axis.vertical,
      padding: flutterEdgeInsetsOrNull(widget.padding),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.ListView(:final itemBuilder?) => m.ListView.builder(
      key: key,
      padding: flutterEdgeInsetsOrNull(widget.padding),
      itemCount: widget.itemCount,
      // Each item built in a funi context of its own native element.
      itemBuilder: (context, index) {
        final item = itemBuilder(
          _FuniBuildContext(context, () => widget),
          index,
        );
        return item == null ? null : _toFlutter(item);
      },
    ),
    funi.ListView() => m.ListView(
      key: key,
      padding: flutterEdgeInsetsOrNull(widget.padding),
      children: _toFlutterList(widget.children),
    ),
    funi.MaterialApp() => _materialApp(widget, key),
    funi.Semantics() => m.Semantics(
      key: key,
      container: widget.container,
      header: widget.effectiveHeadingLevel != null ? true : null,
      headingLevel: widget.headingLevel,
      label: widget.label,
      image: widget.image,
      liveRegion: widget.liveRegion,
      identifier: widget.identifier,
      child: _toFlutterOrNull(widget.child),
    ),
    funi.ExcludeSemantics() => m.ExcludeSemantics(
      key: key,
      excluding: widget.excluding,
      child: _toFlutterOrNull(widget.child),
    ),
    funi.ExcludeFocus() => m.ExcludeFocus(
      key: key,
      excluding: widget.excluding,
      child: _toFlutter(widget.child),
    ),
    funi.CallbackShortcuts() => m.CallbackShortcuts(
      key: key,
      bindings: {
        for (final MapEntry(key: activator, value: callback)
            in widget.bindings.entries)
          _flutterActivator(activator): callback,
      },
      child: _toFlutter(widget.child),
    ),
    // The mock of the web only head: the title of the app (the tab of the
    // browser, the task switcher).
    funi.DocumentHead(:final title?) => m.Builder(
      key: key,
      builder: (context) => m.Title(
        title: title,
        color: m.Theme.of(context).colorScheme.primary.withAlpha(0xFF),
        child: _toFlutter(widget.child),
      ),
    ),
    funi.DocumentHead() => m.KeyedSubtree(
      key: key,
      child: _toFlutter(widget.child),
    ),
    funi.Link() => ul.Link(
      key: key,
      uri: widget.uri,
      target: switch (widget.target) {
        funi.LinkTarget.defaultTarget => ul.LinkTarget.defaultTarget,
        funi.LinkTarget.self => ul.LinkTarget.self,
        funi.LinkTarget.blank => ul.LinkTarget.blank,
      },
      builder: (context, followLink) => _toFlutter(
        widget.builder(_FuniBuildContext(context, () => widget), followLink),
      ),
    ),
    funi.Scaffold() => m.Scaffold(
      key: key,
      appBar: _appBar(widget.appBar),
      body: _toFlutterOrNull(widget.body),
      floatingActionButton: _toFlutterOrNull(widget.floatingActionButton),
      bottomNavigationBar: _toFlutterOrNull(widget.bottomNavigationBar),
      backgroundColor: flutterColorOrNull(widget.backgroundColor),
    ),
    funi.AppBar() => m.AppBar(
      key: key,
      leading: _toFlutterOrNull(widget.leading),
      title: _toFlutterOrNull(widget.title),
      actions: widget.actions == null ? null : _toFlutterList(widget.actions!),
      backgroundColor: flutterColorOrNull(widget.backgroundColor),
      foregroundColor: flutterColorOrNull(widget.foregroundColor),
      toolbarHeight: widget.toolbarHeight,
      centerTitle: widget.centerTitle,
    ),
    funi.FloatingActionButton() => m.FloatingActionButton(
      key: key,
      onPressed: widget.onPressed,
      tooltip: widget.tooltip,
      backgroundColor: flutterColorOrNull(widget.backgroundColor),
      foregroundColor: flutterColorOrNull(widget.foregroundColor),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.Material() => m.Material(
      key: key,
      color: flutterColorOrNull(widget.color),
      elevation: widget.elevation,
      borderRadius: flutterBorderRadiusOrNull(widget.borderRadius),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.InkWell() => _inkWell(widget, key),
    funi.ButtonStyleButton() => _button(widget, key),
    funi.IconButton() => _iconButton(widget, key),
    funi.TextField() => _FuniTextField(widget, key: key),
    funi.Checkbox() => m.Checkbox(
      key: key,
      value: widget.value,
      tristate: widget.tristate,
      onChanged: widget.onChanged,
      activeColor: flutterColorOrNull(widget.activeColor),
      fillColor: flutterColorPropertyOrNull(widget.fillColor),
      checkColor: flutterColorOrNull(widget.checkColor),
      side: widget.side == null ? null : flutterBorderSide(widget.side!),
      shape: widget.shape == null ? null : flutterOutlinedBorder(widget.shape!),
      semanticLabel: widget.semanticLabel,
    ),
    funi.Switch() => m.Switch(
      key: key,
      value: widget.value,
      onChanged: widget.onChanged,
      activeThumbColor: flutterColorOrNull(widget.activeThumbColor),
      activeTrackColor: flutterColorOrNull(widget.activeTrackColor),
      inactiveThumbColor: flutterColorOrNull(widget.inactiveThumbColor),
      inactiveTrackColor: flutterColorOrNull(widget.inactiveTrackColor),
      thumbColor: flutterColorPropertyOrNull(widget.thumbColor),
      trackColor: flutterColorPropertyOrNull(widget.trackColor),
      trackOutlineColor: flutterColorPropertyOrNull(widget.trackOutlineColor),
    ),
    funi.AutofillGroup() => m.AutofillGroup(
      key: key,
      onDisposeAction: m.AutofillContextAction.values.byName(
        widget.onDisposeAction.name,
      ),
      child: _toFlutter(widget.child),
    ),
    funi.Radio() => m.Radio<Object?>(
      key: key,
      value: widget.value,
      toggleable: widget.toggleable,
      activeColor: flutterColorOrNull(widget.activeColor),
      fillColor: flutterColorPropertyOrNull(widget.fillColor),
      autofocus: widget.autofocus,
      enabled: widget.enabled,
    ),
    funi.ToggleListTile() => _toggleListTile(widget, key),
    funi.SelectableChip() => _chip(widget, key),
    RawDropdownField() => _dropdownField(widget, key),
    RawDropdownMenu() => _FuniDropdownMenu(widget, key: key),
    funi.Card() => m.Card(
      key: key,
      color: flutterColorOrNull(widget.color),
      elevation: widget.elevation,
      shape: flutterShapeBorderOrNull(widget.shape),
      margin: flutterEdgeInsetsOrNull(widget.margin),
      child: _toFlutterOrNull(widget.child),
    ),
    funi.ListTile() => _listTile(widget, key),
    funi.CircularProgressIndicator() => m.CircularProgressIndicator(
      key: key,
      value: widget.value,
      backgroundColor: flutterColorOrNull(widget.backgroundColor),
      color: flutterColorOrNull(widget.color),
      strokeWidth: widget.strokeWidth,
      semanticsLabel: widget.semanticsLabel,
    ),
    funi.Divider() => m.Divider(
      key: key,
      height: widget.height,
      thickness: widget.thickness,
      indent: widget.indent,
      endIndent: widget.endIndent,
      color: flutterColorOrNull(widget.color),
    ),
  };
}

List<m.Widget> _toFlutterList(List<funi.Widget> widgets) => [
  for (final widget in widgets) _toFlutter(widget),
];

/// An enabled ink well is a button of its own in the semantics tree, as
/// the `role=button` element of the jaspr renderer (a bare Flutter
/// `InkWell` merges its text and its tap into the nearest node: a whole
/// card becomes the button).
/// The Flutter node of each funi focus node, made the first time a widget
/// with the node is converted and disposed with it.
final _flutterFocusNodes = Expando<m.FocusNode>();

/// The Flutter node of [node], null without one.
m.FocusNode? _flutterFocusNode(funi.FocusNode? node) {
  if (node == null) {
    return null;
  }
  return _flutterFocusNodes[node] ??= _newFlutterFocusNode(node);
}

m.FocusNode _newFlutterFocusNode(funi.FocusNode node) {
  final flutter = m.FocusNode(debugLabel: node.debugLabel);
  flutter.addListener(() => funiFocusNodeChanged(node));
  funiAttachFocusNode(node, _FlutterFocusAttachment(flutter));
  return flutter;
}

/// A funi focus node on Flutter's own.
class _FlutterFocusAttachment implements FuniFocusAttachment {
  _FlutterFocusAttachment(this.node);

  final m.FocusNode node;

  @override
  bool get hasFocus => node.hasFocus;

  @override
  bool get hasPrimaryFocus => node.hasPrimaryFocus;

  @override
  void requestFocus() => node.requestFocus();

  @override
  void unfocus() => node.unfocus();

  @override
  void nodeDisposed() => node.dispose();
}

m.Widget _inkWell(funi.InkWell inkWell, m.Key? key) {
  // Always the same widgets: enabling it keeps the states below.
  final enabled = inkWell.onTap != null;
  return m.Semantics(
    key: key,
    container: enabled,
    button: enabled ? true : null,
    child: m.InkWell(
      onTap: inkWell.onTap,
      focusNode: _flutterFocusNode(inkWell.focusNode),
      borderRadius: flutterBorderRadiusOrNull(inkWell.borderRadius),
      child: _toFlutterOrNull(inkWell.child),
    ),
  );
}

/// A Material button: the native one, its funi style converted.
m.Widget _button(funi.ButtonStyleButton button, m.Key? key) {
  final style = flutterButtonStyleOrNull(button.style);
  final child = _toFlutterOrNull(button.child);
  final funiIcon = button.icon;
  final onPressed = button.onPressed;
  final onLongPress = button.onLongPress;
  final focusNode = _flutterFocusNode(button.focusNode);
  if (funiIcon == null) {
    return switch (button) {
      funi.TextButton() => m.TextButton(
        key: key,
        onPressed: onPressed,
        focusNode: focusNode,
        onLongPress: onLongPress,
        style: style,
        child: child ?? const m.SizedBox.shrink(),
      ),
      funi.ElevatedButton() => m.ElevatedButton(
        key: key,
        onPressed: onPressed,
        focusNode: focusNode,
        onLongPress: onLongPress,
        style: style,
        child: child,
      ),
      funi.FilledButton(isTonal: true) => m.FilledButton.tonal(
        key: key,
        onPressed: onPressed,
        focusNode: focusNode,
        onLongPress: onLongPress,
        style: style,
        child: child,
      ),
      funi.FilledButton() => m.FilledButton(
        key: key,
        onPressed: onPressed,
        focusNode: focusNode,
        onLongPress: onLongPress,
        style: style,
        child: child,
      ),
      funi.OutlinedButton() => m.OutlinedButton(
        key: key,
        onPressed: onPressed,
        focusNode: focusNode,
        onLongPress: onLongPress,
        style: style,
        child: child,
      ),
    };
  }
  final icon = _toFlutter(funiIcon);
  final label = child ?? const m.SizedBox.shrink();
  final iconAlignment = switch (button.iconAlignment) {
    null => null,
    final alignment => m.IconAlignment.values.byName(alignment.name),
  };
  return switch (button) {
    funi.TextButton() => m.TextButton.icon(
      key: key,
      onPressed: onPressed,
      focusNode: focusNode,
      onLongPress: onLongPress,
      style: style,
      icon: icon,
      label: label,
      iconAlignment: iconAlignment,
    ),
    funi.ElevatedButton() => m.ElevatedButton.icon(
      key: key,
      onPressed: onPressed,
      focusNode: focusNode,
      onLongPress: onLongPress,
      style: style,
      icon: icon,
      label: label,
      iconAlignment: iconAlignment,
    ),
    funi.FilledButton(isTonal: true) => m.FilledButton.tonalIcon(
      key: key,
      onPressed: onPressed,
      focusNode: focusNode,
      onLongPress: onLongPress,
      style: style,
      icon: icon,
      label: label,
      iconAlignment: iconAlignment,
    ),
    funi.FilledButton() => m.FilledButton.icon(
      key: key,
      onPressed: onPressed,
      focusNode: focusNode,
      onLongPress: onLongPress,
      style: style,
      icon: icon,
      label: label,
      iconAlignment: iconAlignment,
    ),
    funi.OutlinedButton() => m.OutlinedButton.icon(
      key: key,
      onPressed: onPressed,
      focusNode: focusNode,
      onLongPress: onLongPress,
      style: style,
      icon: icon,
      label: label,
      iconAlignment: iconAlignment,
    ),
  };
}

/// A Material icon button: the native one.
m.Widget _iconButton(funi.IconButton button, m.Key? key) {
  final style = flutterButtonStyleOrNull(button.style);
  final icon = _toFlutter(button.icon);
  final color = flutterColorOrNull(button.color);
  final padding = flutterEdgeInsetsOrNull(button.padding);
  final focusNode = _flutterFocusNode(button.focusNode);
  return switch (button.variant) {
    funi.IconButtonVariant.standard => m.IconButton(
      key: key,
      onPressed: button.onPressed,
      focusNode: focusNode,
      icon: icon,
      tooltip: button.tooltip,
      color: color,
      iconSize: button.iconSize,
      padding: padding,
      style: style,
    ),
    funi.IconButtonVariant.filled => m.IconButton.filled(
      key: key,
      onPressed: button.onPressed,
      focusNode: focusNode,
      icon: icon,
      tooltip: button.tooltip,
      color: color,
      iconSize: button.iconSize,
      padding: padding,
      style: style,
    ),
    funi.IconButtonVariant.filledTonal => m.IconButton.filledTonal(
      key: key,
      onPressed: button.onPressed,
      focusNode: focusNode,
      icon: icon,
      tooltip: button.tooltip,
      color: color,
      iconSize: button.iconSize,
      padding: padding,
      style: style,
    ),
    funi.IconButtonVariant.outlined => m.IconButton.outlined(
      key: key,
      onPressed: button.onPressed,
      focusNode: focusNode,
      icon: icon,
      tooltip: button.tooltip,
      color: color,
      iconSize: button.iconSize,
      padding: padding,
      style: style,
    ),
  };
}

/// A list tile with a tap is a button node of its own (disabled or not), as
/// the `role=button` element of the jaspr renderer (a bare Flutter
/// `ListTile` merges into the nearest node).
m.Widget _listTile(funi.ListTile tile, m.Key? key) {
  final contentPadding = tile.contentPadding;
  return m.Semantics(
    key: key,
    container: tile.onTap != null,
    child: m.ListTile(
      leading: _toFlutterOrNull(tile.leading),
      title: _toFlutterOrNull(tile.title),
      subtitle: _toFlutterOrNull(tile.subtitle),
      trailing: _toFlutterOrNull(tile.trailing),
      isThreeLine: tile.isThreeLine,
      dense: tile.dense,
      shape: flutterShapeBorderOrNull(tile.shape),
      selectedColor: flutterColorOrNull(tile.selectedColor),
      iconColor: flutterColorOrNull(tile.iconColor),
      textColor: flutterColorOrNull(tile.textColor),
      contentPadding: contentPadding == null
          ? null
          : flutterEdgeInsets(contentPadding),
      enabled: tile.enabled,
      onTap: tile.onTap,
      selected: tile.selected,
      tileColor: flutterColorOrNull(tile.tileColor),
      selectedTileColor: flutterColorOrNull(tile.selectedTileColor),
      horizontalTitleGap: tile.horizontalTitleGap,
      minVerticalPadding: tile.minVerticalPadding,
      minLeadingWidth: tile.minLeadingWidth,
      minTileHeight: tile.minTileHeight,
    ),
  );
}

/// A list tile with a control: Flutter's own (`CheckboxListTile`,
/// `SwitchListTile`, `RadioListTile`).
m.Widget _toggleListTile(funi.ToggleListTile tile, m.Key? key) {
  final title = _toFlutterOrNull(tile.title);
  final subtitle = _toFlutterOrNull(tile.subtitle);
  final secondary = _toFlutterOrNull(tile.secondary);
  final affinity = tile.controlAffinity;
  final controlAffinity = affinity == null
      ? null
      : m.ListTileControlAffinity.values.byName(affinity.name);
  final activeColor = flutterColorOrNull(tile.activeColor);
  final tileColor = flutterColorOrNull(tile.tileColor);
  final selectedTileColor = flutterColorOrNull(tile.selectedTileColor);
  final contentPadding = flutterEdgeInsetsOrNull(tile.contentPadding);
  final shape = flutterShapeBorderOrNull(tile.shape);
  return switch (tile) {
    funi.CheckboxListTile() => m.CheckboxListTile(
      key: key,
      value: tile.value,
      onChanged: tile.onChanged,
      activeColor: activeColor,
      fillColor: flutterColorPropertyOrNull(tile.fillColor),
      checkColor: flutterColorOrNull(tile.checkColor),
      shape: shape,
      side: tile.side == null ? null : flutterBorderSide(tile.side!),
      enabled: tile.enabled,
      tileColor: tileColor,
      title: title,
      subtitle: subtitle,
      isThreeLine: tile.isThreeLine,
      dense: tile.dense,
      secondary: secondary,
      selected: tile.selected,
      controlAffinity: controlAffinity,
      contentPadding: contentPadding,
      tristate: tile.tristate,
      checkboxShape: tile.checkboxShape == null
          ? null
          : flutterOutlinedBorder(tile.checkboxShape!),
      selectedTileColor: selectedTileColor,
    ),
    funi.SwitchListTile() => m.SwitchListTile(
      key: key,
      value: tile.value,
      onChanged: tile.onChanged,
      activeThumbColor: activeColor,
      activeTrackColor: flutterColorOrNull(tile.activeTrackColor),
      inactiveThumbColor: flutterColorOrNull(tile.inactiveThumbColor),
      inactiveTrackColor: flutterColorOrNull(tile.inactiveTrackColor),
      tileColor: tileColor,
      title: title,
      subtitle: subtitle,
      isThreeLine: tile.isThreeLine,
      dense: tile.dense,
      contentPadding: contentPadding,
      secondary: secondary,
      selected: tile.selected,
      controlAffinity: controlAffinity,
      shape: shape,
      selectedTileColor: selectedTileColor,
    ),
    funi.RadioListTile() => m.RadioListTile<Object?>(
      key: key,
      value: tile.value,
      toggleable: tile.toggleable,
      activeColor: activeColor,
      fillColor: flutterColorPropertyOrNull(tile.fillColor),
      title: title,
      subtitle: subtitle,
      isThreeLine: tile.isThreeLine,
      dense: tile.dense,
      secondary: secondary,
      selected: tile.selected,
      controlAffinity: controlAffinity,
      contentPadding: contentPadding,
      shape: shape,
      tileColor: tileColor,
      selectedTileColor: selectedTileColor,
      enabled: tile.enabled,
    ),
  };
}

/// A selectable chip: Flutter's own (`FilterChip`, `ChoiceChip`).
m.Widget _chip(funi.SelectableChip chip, m.Key? key) {
  final label = _toFlutter(chip.label);
  final labelStyle = flutterTextStyleOrNull(chip.labelStyle);
  final selectedColor = flutterColorOrNull(chip.selectedColor);
  final backgroundColor = flutterColorOrNull(chip.backgroundColor);
  final disabledColor = flutterColorOrNull(chip.disabledColor);
  final checkmarkColor = flutterColorOrNull(chip.checkmarkColor);
  final side = chip.side == null ? null : flutterBorderSide(chip.side!);
  final shape = flutterOutlinedBorderOrNull(chip.shape);
  return switch (chip) {
    funi.FilterChip() => m.FilterChip(
      key: key,
      label: label,
      labelStyle: labelStyle,
      selected: chip.selected,
      onSelected: chip.onSelected,
      disabledColor: disabledColor,
      selectedColor: selectedColor,
      side: side,
      shape: shape,
      backgroundColor: backgroundColor,
      showCheckmark: chip.showCheckmark,
      checkmarkColor: checkmarkColor,
    ),
    funi.ChoiceChip() => m.ChoiceChip(
      key: key,
      label: label,
      labelStyle: labelStyle,
      selected: chip.selected,
      onSelected: chip.onSelected,
      disabledColor: disabledColor,
      selectedColor: selectedColor,
      side: side,
      shape: shape,
      backgroundColor: backgroundColor,
      showCheckmark: chip.showCheckmark,
      checkmarkColor: checkmarkColor,
    ),
  };
}

/// The field of a dropdown: Flutter's `DropdownButtonFormField`, its value
/// that of the funi field (Flutter takes a new `initialValue` as its
/// value), its error the funi one (no native form around it).
m.Widget _dropdownField(RawDropdownField field, m.Key? key) {
  final items = field.items;
  return m.DropdownButtonFormField<Object?>(
    key: key,
    items: items == null
        ? null
        : [
            for (final item in items)
              m.DropdownMenuItem<Object?>(
                value: item.value,
                enabled: item.enabled,
                onTap: item.onTap,
                child: _toFlutter(item.child),
              ),
          ],
    // Flutter asserts one item has the value: none is selected otherwise.
    initialValue: field.selectedItem == null ? null : field.value,
    hint: _toFlutterOrNull(field.hint),
    disabledHint: _toFlutterOrNull(field.disabledHint),
    onChanged: field.onChanged,
    style: flutterTextStyleOrNull(field.style),
    icon: _toFlutterOrNull(field.icon),
    iconDisabledColor: flutterColorOrNull(field.iconDisabledColor),
    iconEnabledColor: flutterColorOrNull(field.iconEnabledColor),
    iconSize: field.iconSize,
    isExpanded: field.isExpanded,
    autofocus: field.autofocus,
    decoration: _inputDecoration(field.decoration),
  );
}

/// Flutter's `DropdownMenu` of a funi one; its text in a native controller
/// kept in step with the funi one, both ways (the native field always has
/// one: Flutter's own when none is given behaves the same).
class _FuniDropdownMenu extends m.StatefulWidget {
  const _FuniDropdownMenu(this.menu, {super.key});

  final RawDropdownMenu menu;

  @override
  m.State<_FuniDropdownMenu> createState() => _FuniDropdownMenuState();
}

class _FuniDropdownMenuState extends m.State<_FuniDropdownMenu> {
  late final m.TextEditingController _native;
  funi.TextEditingController? _funi;

  /// Set while one side copies the other: no echo.
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    final controller = widget.menu.controller;
    _native = m.TextEditingController.fromValue(
      controller == null ? null : flutterTextEditingValue(controller.value),
    );
    _native.addListener(_nativeChanged);
    _attach(controller);
  }

  void _attach(funi.TextEditingController? controller) {
    _funi?.removeListener(_funiChanged);
    _funi = controller;
    controller?.addListener(_funiChanged);
  }

  void _nativeChanged() {
    final controller = _funi;
    if (_syncing || controller == null) {
      return;
    }
    _syncing = true;
    try {
      controller.value = funiTextEditingValue(_native.value);
    } finally {
      _syncing = false;
    }
  }

  void _funiChanged() {
    final controller = _funi;
    if (_syncing || controller == null) {
      return;
    }
    final value = flutterTextEditingValue(controller.value);
    if (value == _native.value) {
      return;
    }
    _syncing = true;
    try {
      _native.value = value.selection.isValid
          ? value
          : value.copyWith(
              selection: sv.TextSelection.collapsed(offset: value.text.length),
            );
    } finally {
      _syncing = false;
    }
  }

  @override
  void didUpdateWidget(_FuniDropdownMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = widget.menu.controller;
    if (controller != oldWidget.menu.controller) {
      _attach(controller);
      if (controller != null) {
        _funiChanged();
      }
    }
  }

  @override
  void dispose() {
    _funi?.removeListener(_funiChanged);
    _native.dispose();
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) {
    final menu = widget.menu;
    final theme = menu.inputDecorationTheme;
    return m.DropdownMenu<Object?>(
      enabled: menu.enabled,
      width: menu.width,
      menuHeight: menu.menuHeight,
      leadingIcon: _toFlutterOrNull(menu.leadingIcon),
      trailingIcon: _toFlutterOrNull(menu.trailingIcon),
      showTrailingIcon: menu.showTrailingIcon,
      label: _toFlutterOrNull(menu.label),
      hintText: menu.hintText,
      helperText: menu.helperText,
      errorText: menu.errorText,
      selectedTrailingIcon: _toFlutterOrNull(menu.selectedTrailingIcon),
      textStyle: flutterTextStyleOrNull(menu.textStyle),
      inputDecorationTheme: theme == null
          ? null
          : flutterInputDecorationTheme(theme),
      controller: _native,
      initialSelection: menu.initialSelection,
      onSelected: menu.onSelected,
      requestFocusOnTap: menu.requestFocusOnTap,
      selectOnly: menu.selectOnly,
      enableFilter: menu.enableFilter,
      enableSearch: menu.enableSearch,
      expandedInsets: flutterEdgeInsetsOrNull(menu.expandedInsets),
      dropdownMenuEntries: [
        for (final entry in menu.entries)
          m.DropdownMenuEntry<Object?>(
            value: entry.value,
            label: entry.label,
            // Its label measured in the fonts loaded: the menu is as wide as
            // its widest label, measured in the font of the first frame
            // otherwise (a web app's fonts arrive after it).
            labelWidget: entry.labelWidget == null
                ? _FontsFresh(child: m.Text(entry.label))
                : _toFlutter(entry.labelWidget!),
            leadingIcon: _toFlutterOrNull(entry.leadingIcon),
            trailingIcon: _toFlutterOrNull(entry.trailingIcon),
            enabled: entry.enabled,
          ),
      ],
    );
  }
}

/// The Flutter decoration of a funi one, its icons converted.
m.InputDecoration? _inputDecoration(funi.InputDecoration? decoration) {
  if (decoration == null) {
    return null;
  }
  final behavior = decoration.floatingLabelBehavior;
  return m.InputDecoration(
    labelText: decoration.labelText,
    labelStyle: flutterTextStyleOrNull(decoration.labelStyle),
    floatingLabelStyle: flutterTextStyleOrNull(decoration.floatingLabelStyle),
    helperText: decoration.helperText,
    helperStyle: flutterTextStyleOrNull(decoration.helperStyle),
    hintText: decoration.hintText,
    hintStyle: flutterTextStyleOrNull(decoration.hintStyle),
    errorText: decoration.errorText,
    errorStyle: flutterTextStyleOrNull(decoration.errorStyle),
    floatingLabelBehavior: behavior == null
        ? null
        : m.FloatingLabelBehavior.values.byName(behavior.name),
    isDense: decoration.isDense,
    contentPadding: flutterEdgeInsetsOrNull(decoration.contentPadding),
    prefixIcon: _toFlutterOrNull(decoration.prefixIcon),
    prefixIconColor: flutterColorOrNull(decoration.prefixIconColor),
    suffixIcon: _toFlutterOrNull(decoration.suffixIcon),
    suffixIconColor: flutterColorOrNull(decoration.suffixIconColor),
    counterText: decoration.counterText,
    filled: decoration.filled,
    fillColor: flutterColorOrNull(decoration.fillColor),
    hoverColor: flutterColorOrNull(decoration.hoverColor),
    errorBorder: flutterInputBorderOrNull(decoration.errorBorder),
    focusedBorder: flutterInputBorderOrNull(decoration.focusedBorder),
    focusedErrorBorder: flutterInputBorderOrNull(decoration.focusedErrorBorder),
    disabledBorder: flutterInputBorderOrNull(decoration.disabledBorder),
    enabledBorder: flutterInputBorderOrNull(decoration.enabledBorder),
    border: flutterInputBorderOrNull(decoration.border),
    enabled: decoration.enabled,
  );
}

/// A native text field kept in step with its funi controller, both ways
/// (a field without one keeps its own, as Flutter's).
class _FuniTextField extends m.StatefulWidget {
  const _FuniTextField(this.field, {super.key});

  final funi.TextField field;

  @override
  m.State<_FuniTextField> createState() => _FuniTextFieldState();
}

class _FuniTextFieldState extends m.State<_FuniTextField> {
  late final m.TextEditingController _native;
  funi.TextEditingController? _funi;

  /// Set while one side copies the other: no echo.
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    final controller = widget.field.controller;
    _native = m.TextEditingController.fromValue(
      controller == null ? null : flutterTextEditingValue(controller.value),
    );
    _native.addListener(_nativeChanged);
    _attach(controller);
  }

  void _attach(funi.TextEditingController? controller) {
    _funi?.removeListener(_funiChanged);
    _funi = controller;
    controller?.addListener(_funiChanged);
  }

  void _nativeChanged() {
    final controller = _funi;
    if (_syncing || controller == null) {
      return;
    }
    _syncing = true;
    try {
      controller.value = funiTextEditingValue(_native.value);
    } finally {
      _syncing = false;
    }
  }

  void _funiChanged() {
    final controller = _funi;
    if (_syncing || controller == null) {
      return;
    }
    final value = flutterTextEditingValue(controller.value);
    if (value == _native.value) {
      return;
    }
    _syncing = true;
    try {
      // An invalid selection (a text set by code): the cursor at the end,
      // as a Flutter field shows it.
      _native.value = value.selection.isValid
          ? value
          : value.copyWith(
              selection: sv.TextSelection.collapsed(offset: value.text.length),
            );
    } finally {
      _syncing = false;
    }
  }

  @override
  void didUpdateWidget(_FuniTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = widget.field.controller;
    if (controller != oldWidget.field.controller) {
      _attach(controller);
      if (controller != null) {
        _funiChanged();
      }
    }
  }

  @override
  void dispose() {
    _funi?.removeListener(_funiChanged);
    _native.dispose();
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) {
    final field = widget.field;
    final action = field.textInputAction;
    return m.TextField(
      controller: _native,
      decoration: _inputDecoration(field.decoration),
      keyboardType: flutterTextInputType(field.effectiveKeyboardType),
      textInputAction: action == null
          ? null
          : sv.TextInputAction.values.byName(action.name),
      textCapitalization: sv.TextCapitalization.values.byName(
        field.textCapitalization.name,
      ),
      style: flutterTextStyleOrNull(field.style),
      textAlign: flutterTextAlign(field.textAlign) ?? m.TextAlign.start,
      autofocus: field.autofocus,
      obscureText: field.obscureText,
      autocorrect: field.autocorrect,
      maxLines: field.maxLines,
      minLines: field.minLines,
      maxLength: field.maxLength,
      onChanged: field.onChanged,
      onEditingComplete: field.onEditingComplete,
      onSubmitted: field.onSubmitted,
      enabled: field.enabled,
      readOnly: field.readOnly,
      autofillHints: f.kIsWeb
          ? [
              for (final hint in field.autofillHints)
                funi.autofillHintHtmlToken(hint),
            ]
          : field.autofillHints,
    );
  }
}

/// A rich text: each funi recognizer of its spans gets a native one, kept
/// as long as the funi one is in the spans, disposed after.
class _FuniRichText extends m.StatefulWidget {
  const _FuniRichText(this.text, {super.key});

  final funi.Text text;

  @override
  m.State<_FuniRichText> createState() => _FuniRichTextState();
}

class _FuniRichTextState extends m.State<_FuniRichText> {
  // Keyed by identity (a funi recognizer has no ==).
  var _recognizers = <funi.GestureRecognizer, g.GestureRecognizer>{};

  m.InlineSpan _span(
    funi.InlineSpan span,
    Map<funi.GestureRecognizer, g.GestureRecognizer> used,
  ) => switch (span) {
    funi.TextSpan() => m.TextSpan(
      text: span.text,
      style: flutterTextStyleOrNull(span.style),
      recognizer: _recognizer(span.recognizer, used),
      children: span.children == null
          ? null
          : [for (final child in span.children!) _span(child, used)],
    ),
  };

  g.GestureRecognizer? _recognizer(
    funi.GestureRecognizer? recognizer,
    Map<funi.GestureRecognizer, g.GestureRecognizer> used,
  ) {
    switch (recognizer) {
      case null:
        return null;
      case funi.TapGestureRecognizer():
        final native =
            (used[recognizer] ??=
                    _recognizers.remove(recognizer) ?? g.TapGestureRecognizer())
                as g.TapGestureRecognizer;
        // Read at tap time: the owner may change it without a rebuild.
        native.onTap = recognizer.onTap == null
            ? null
            : () => recognizer.onTap?.call();
        return native;
    }
  }

  void _disposeLater(Iterable<g.GestureRecognizer> recognizers) {
    final stale = recognizers.toList();
    if (stale.isEmpty) {
      return;
    }
    // The current paragraph holds them until this frame is laid out.
    s.SchedulerBinding.instance.addPostFrameCallback((_) {
      for (final recognizer in stale) {
        recognizer.dispose();
      }
    });
  }

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    _recognizers = {};
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) {
    final text = widget.text;
    final used = <funi.GestureRecognizer, g.GestureRecognizer>{};
    final span = _span(text.textSpan!, used);
    _disposeLater(_recognizers.values);
    _recognizers = used;
    // Inside: the recognizers stay when the paragraph is made again.
    return _FontsFresh(
      child: m.Text.rich(
        span,
        style: flutterTextStyleOrNull(text.style),
        textAlign: flutterTextAlign(text.textAlign),
        maxLines: text.maxLines,
        overflow: flutterTextOverflow(text.overflow),
      ),
    );
  }
}

/// [child], a text, its paragraph made again when the fonts change (a
/// `FontLoader` load: the fonts of `MaterialApp.fonts`).
///
/// Flutter's `RenderParagraph` lays its text out again then, but keeps
/// measuring its intrinsic size (`IntrinsicHeight`, a dry layout) in the
/// font it had before, as long as its text stays the same (its
/// `systemFontsDidChange` resets the painter of its layout, not the one of
/// its intrinsic size). On the web the fonts load after the first frame: a
/// `ResponsiveGrid` row (an `IntrinsicHeight`) ended a line short of its
/// tallest card. A new paragraph measures in the fonts loaded.
class _FontsFresh extends m.StatefulWidget {
  const _FontsFresh({super.key, required this.child});

  final m.Widget child;

  @override
  m.State<_FontsFresh> createState() => _FontsFreshState();
}

class _FontsFreshState extends m.State<_FontsFresh> {
  var _fonts = 0;

  @override
  void initState() {
    super.initState();
    m.PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  void _fontsChanged() {
    if (mounted) {
      setState(() => _fonts++);
    }
  }

  @override
  void dispose() {
    m.PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) =>
      m.KeyedSubtree(key: m.ValueKey(_fonts), child: widget.child);
}

/// The loads of the font files, by asset key: one per file, for good.
final _fontLoads = <String, Future<void>>{};

/// The keys of the font files loaded, or failed: nothing to wait for.
///
/// A completed future runs its listeners in its zone: waiting for the one
/// of a zone gone (a test's fake async zone) would never end.
final _fontsSettled = <String>{};

/// Loads the files of [fonts] not loaded yet, a `FontLoader` per family.
/// The text laid out before uses the platform font, laid out again once a
/// family is loaded (Flutter notifies the change). A file that does not
/// load is reported (`FlutterError.reportError`) once, not retried: the
/// future completes anyway.
Future<void> _loadFonts(List<funi.FontAsset> fonts) {
  final byFamily = <String, List<String>>{};
  for (final font in fonts) {
    if (!_fontLoads.containsKey(font.asset)) {
      byFamily.putIfAbsent(font.family, () => []).add(font.asset);
    }
  }
  for (final MapEntry(key: family, value: assets) in byFamily.entries) {
    final load = _loadFontFamily(family, assets).then(
      (_) => _fontsSettled.addAll(assets),
      onError: (Object error, StackTrace stack) {
        _fontsSettled.addAll(assets);
        f.FlutterError.reportError(
          f.FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'funi_ui_flutter',
            context: f.ErrorDescription('while loading the font $family'),
          ),
        );
      },
    );
    for (final asset in assets) {
      _fontLoads[asset] = load;
    }
  }
  return Future.wait([
    for (final font in fonts)
      if (!_fontsSettled.contains(font.asset)) _fontLoads[font.asset]!,
  ]);
}

/// Loads the files of [family], all read before any is added: a file
/// that does not load fails the family (`FontLoader.load` awaits its files
/// one by one, the errors of the next ones would not be handled).
Future<void> _loadFontFamily(String family, List<String> assets) async {
  final files = await Future.wait([
    for (final asset in assets) _loadAsset(asset),
  ]);
  final loader = sv.FontLoader(family);
  for (final file in files) {
    loader.addFont(Future.value(file));
  }
  await loader.load();
}

/// The bytes of [asset], as a future `Future.wait` counts: flutter_test's
/// asset bundle answers with a `SynchronousFuture`, whose `then` calls back
/// before `Future.wait` counts it (two of them: an empty list, no font
/// loaded). A missing asset may also throw at once: an error of the future.
Future<sv.ByteData> _loadAsset(String asset) async =>
    await sv.rootBundle.load(asset);

m.Widget _materialApp(funi.MaterialApp app, m.Key? key) {
  unawaited(_loadFonts(app.fonts));
  final theme = app.theme ?? funi.ThemeData.fallback();
  final home = app.home;
  final routerDelegate = app.routerDelegate;
  final delegates = [...?app.localizationsDelegates];
  // Flutter resolves the locale (the device's, its changes): the funi
  // screens get it from the native localizations above them, the Material
  // widgets get material_ui's strings when the app lists funi's Global ones
  // or speaks another language than English (Flutter reports a locale
  // without them).
  final locale = app.locale;
  final supportedLocales = [
    for (final locale in app.supportedLocales) flutterLocale(locale),
  ];
  final nativeDelegates =
      delegates.any(isGlobalLocalizationsDelegate) ||
          supportedLocales.any((locale) => locale.languageCode != 'en')
      ? m.GlobalMaterialLocalizations.delegates
      : null;
  final callback = app.localeResolutionCallback;
  final resolution = callback == null
      ? null
      : (m.Locale? locale, Iterable<m.Locale> supported) {
          final resolved = callback(
            locale == null ? null : funiLocale(locale),
            [for (final locale in supported) funiLocale(locale)],
          );
          return resolved == null ? null : flutterLocale(resolved);
        };
  // The funi side: the theme Flutter shows (light or dark, as the native
  // MaterialApp chooses), the platform brightness, the locale.
  funi.Widget scope(m.BuildContext context, funi.Widget child) {
    final brightness = funiBrightness(
      m.MediaQuery.platformBrightnessOf(context),
    );
    return funi.MediaQuery(
      data: funi.MediaQueryData(
        size: funiSize(m.MediaQuery.sizeOf(context)),
        platformBrightness: brightness,
        alwaysUse24HourFormat: m.MediaQuery.alwaysUse24HourFormatOf(context),
        disableAnimations: m.MediaQuery.disableAnimationsOf(context),
      ),
      child: funi.Theme(
        data: app.themeFor(brightness),
        child: funi.Localizations(
          locale: funiLocale(m.Localizations.localeOf(context)),
          delegates: delegates,
          child: child,
        ),
      ),
    );
  }

  final darkTheme = app.darkTheme;
  if (routerDelegate != null) {
    final parser = app.routeInformationParser;
    // Flutter's router: the url of the platform (the hash on the web,
    // `defaultRouteName` on start), its history, the back button.
    return m.MaterialApp.router(
      key: key,
      title: app.title,
      theme: flutterThemeData(theme),
      darkTheme: darkTheme == null ? null : flutterThemeData(darkTheme),
      themeMode: flutterThemeMode(app.themeMode),
      debugShowCheckedModeBanner: app.debugShowCheckedModeBanner,
      locale: locale == null ? null : flutterLocale(locale),
      supportedLocales: supportedLocales,
      localizationsDelegates: nativeDelegates,
      localeResolutionCallback: resolution,
      routerDelegate: _FlutterRouterDelegate.of(routerDelegate)..scope = scope,
      routeInformationParser: parser == null
          ? null
          : _FlutterRouteInformationParser.of(parser),
      builder: (context, child) => _cssTextHeight(child!),
    );
  }
  return m.MaterialApp(
    key: key,
    title: app.title,
    theme: flutterThemeData(theme),
    darkTheme: darkTheme == null ? null : flutterThemeData(darkTheme),
    themeMode: flutterThemeMode(app.themeMode),
    debugShowCheckedModeBanner: app.debugShowCheckedModeBanner,
    locale: locale == null ? null : flutterLocale(locale),
    supportedLocales: supportedLocales,
    localizationsDelegates: nativeDelegates,
    localeResolutionCallback: resolution,
    builder: (context, child) => _cssTextHeight(child!),
    // The funi theme for funi Theme.of, the native one is set above.
    home: home == null
        ? null
        : m.Builder(builder: (context) => _toFlutter(scope(context, home))),
  );
}

/// The Flutter delegate of a funi router delegate: one per funi delegate
/// (the app rebuilds with the same), notified with it.
class _FlutterRouterDelegate extends m.RouterDelegate<Object>
    with f.ChangeNotifier {
  _FlutterRouterDelegate._(this.funiDelegate) {
    funiDelegate.addListener(notifyListeners);
  }

  static final _adapters = Expando<_FlutterRouterDelegate>();

  static _FlutterRouterDelegate of(funi.RouterDelegate<Object> delegate) =>
      _adapters[delegate] ??= _FlutterRouterDelegate._(delegate);

  final funi.RouterDelegate<Object> funiDelegate;

  /// The funi theme and localizations of the screens, the ones of the last
  /// app build.
  funi.Widget Function(m.BuildContext context, funi.Widget child) scope =
      (context, child) => child;

  @override
  Object? get currentConfiguration => funiDelegate.currentConfiguration;

  @override
  Future<void> setInitialRoutePath(Object configuration) =>
      funiDelegate.setInitialRoutePath(configuration);

  @override
  Future<void> setNewRoutePath(Object configuration) =>
      funiDelegate.setNewRoutePath(configuration);

  final _navigatorKey = m.GlobalKey<m.NavigatorState>();

  @override
  Future<bool> popRoute() {
    // What Flutter pushed over the screen first (the menu of a dropdown).
    final navigator = _navigatorKey.currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
      return f.SynchronousFuture(true);
    }
    return funiDelegate.popRoute();
  }

  @override
  m.Widget build(m.BuildContext context) =>
      // A navigator of one page, the screen of the funi delegate, as a
      // Flutter router app has one: its overlay (the tooltips) and its
      // routes (the menu of a dropdown is one).
      m.Navigator(
        key: _navigatorKey,
        pages: [
          m.MaterialPage<void>(
            key: const m.ValueKey('funi-router-view'),
            child: _toFlutter(scope(context, _FuniRouterView(funiDelegate))),
          ),
        ],
        // The page stays: only the routes over it are popped.
        onDidRemovePage: (page) {},
      );
}

/// Builds the screen of a funi router delegate, in a funi context.
class _FuniRouterView extends funi.StatelessWidget {
  const _FuniRouterView(this.delegate);

  final funi.RouterDelegate<Object> delegate;

  @override
  funi.Widget build(funi.BuildContext context) => delegate.build(context);
}

/// The Flutter parser of a funi parser.
class _FlutterRouteInformationParser extends m.RouteInformationParser<Object> {
  _FlutterRouteInformationParser._(this.funiParser);

  static final _adapters = Expando<_FlutterRouteInformationParser>();

  static _FlutterRouteInformationParser of(
    funi.RouteInformationParser<Object> parser,
  ) => _adapters[parser] ??= _FlutterRouteInformationParser._(parser);

  final funi.RouteInformationParser<Object> funiParser;

  @override
  Future<Object> parseRouteInformation(m.RouteInformation routeInformation) =>
      funiParser.parseRouteInformation(
        funi.RouteInformation(
          uri: routeInformation.uri,
          state: routeInformation.state,
        ),
      );

  @override
  m.RouteInformation? restoreRouteInformation(Object configuration) {
    final information = funiParser.restoreRouteInformation(configuration);
    return information == null
        ? null
        : m.RouteInformation(uri: information.uri, state: information.state);
  }
}

/// A native app bar is a PreferredSizeWidget: a funi widget building one is
/// given the toolbar height.
m.PreferredSizeWidget? _appBar(funi.Widget? appBar) {
  if (appBar == null) {
    return null;
  }
  final native = _toFlutter(appBar);
  if (native is m.PreferredSizeWidget) {
    return native;
  }
  return m.PreferredSize(
    preferredSize: const m.Size.fromHeight(m.kToolbarHeight),
    child: native,
  );
}

/// The funi context of a native element: Flutter's own pickers and
/// Material localizations, from that element.
/// The frames of Flutter, for `WidgetsBinding.instance`.
class _FlutterWidgetsBinding extends funi.WidgetsBinding {
  const _FlutterWidgetsBinding();

  @override
  void addPostFrameCallback(funi.FrameCallback callback) =>
      s.SchedulerBinding.instance.addPostFrameCallback(callback);
}

/// A Flutter render box as a funi one.
class _FlutterRenderBox extends funi.RenderBox {
  const _FlutterRenderBox(this.box);

  final m.RenderBox box;

  @override
  funi.Size get size => funiSize(box.size);

  @override
  funi.Offset localToGlobal(funi.Offset point, {funi.RenderObject? ancestor}) {
    final global = box.localToGlobal(
      m.Offset(point.dx, point.dy),
      ancestor: ancestor is _FlutterRenderBox ? ancestor.box : null,
    );
    return funi.Offset(global.dx, global.dy);
  }
}

class _FuniBuildContext implements PlatformBuildContext {
  _FuniBuildContext(this.element, this._widget);

  final m.BuildContext element;
  final funi.Widget Function() _widget;

  @override
  funi.Widget get widget => _widget();

  @override
  bool get mounted => element.mounted;

  @override
  funi.RenderObject? get renderObject {
    if (!element.mounted) {
      return null;
    }
    final object = element.findRenderObject();
    return object is m.RenderBox && object.attached && object.hasSize
        ? _FlutterRenderBox(object)
        : null;
  }

  @override
  Future<void> ensureVisible({
    required double alignment,
    required Duration duration,
    required funi.Curve curve,
  }) async {
    if (!element.mounted) {
      return;
    }
    // A jump when the system asks for less motion, as in html.
    final lessMotion = m.MediaQuery.maybeDisableAnimationsOf(element) ?? false;
    await m.Scrollable.ensureVisible(
      element,
      alignment: alignment,
      duration: lessMotion ? Duration.zero : duration,
      curve: flutterCurve(curve),
    );
  }

  @override
  T? dependOnInheritedWidgetOfExactType<T extends funi.InheritedWidget>() {
    m.InheritedElement? found;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is _FuniInheritedHost && widget.funiWidget.runtimeType == T) {
        found = ancestor as m.InheritedElement;
        return false;
      }
      return true;
    });
    final inherited = found;
    if (inherited == null) {
      return null;
    }
    element.dependOnInheritedElement(inherited);
    return (inherited.widget as _FuniInheritedHost).funiWidget as T;
  }

  @override
  funi.MaterialLocalizations get materialLocalizations =>
      FlutterMaterialLocalizations(m.MaterialLocalizations.of(element));

  @override
  Future<DateTime?> showDatePicker(DatePickerRequest request) =>
      m.showDatePicker(
        context: element,
        initialDate: request.initialDate,
        firstDate: request.firstDate,
        lastDate: request.lastDate,
        currentDate: request.currentDate,
        initialEntryMode: m.DatePickerEntryMode.values.byName(
          request.initialEntryMode.name,
        ),
        selectableDayPredicate: request.selectableDayPredicate,
        helpText: request.helpText,
        cancelText: request.cancelText,
        confirmText: request.confirmText,
        barrierDismissible: request.barrierDismissible,
        initialDatePickerMode: m.DatePickerMode.values.byName(
          request.initialDatePickerMode.name,
        ),
        errorFormatText: request.errorFormatText,
        errorInvalidText: request.errorInvalidText,
        fieldHintText: request.fieldHintText,
        fieldLabelText: request.fieldLabelText,
      );

  @override
  Future<funi.TimeOfDay?> showTimePicker(TimePickerRequest request) async {
    final time = await m.showTimePicker(
      context: element,
      initialTime: flutterTimeOfDay(request.initialTime),
      initialEntryMode: m.TimePickerEntryMode.values.byName(
        request.initialEntryMode.name,
      ),
      helpText: request.helpText,
      cancelText: request.cancelText,
      confirmText: request.confirmText,
      errorInvalidText: request.errorInvalidText,
      hourLabelText: request.hourLabelText,
      minuteLabelText: request.minuteLabelText,
      barrierDismissible: request.barrierDismissible,
    );
    return time == null ? null : funiTimeOfDay(time);
  }
}

/// Names a host after its funi widget in the widget inspector.
mixin _FuniHostDiagnostics on m.Widget {
  funi.Widget get funiWidget;

  @override
  String toStringShort() => funiWidget.toString();

  @override
  void debugFillProperties(f.DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(f.DiagnosticsProperty<funi.Widget>('funi', funiWidget));
  }
}

class _FuniStatelessHost extends m.StatelessWidget with _FuniHostDiagnostics {
  _FuniStatelessHost(this.funiWidget) : super(key: _key(funiWidget.key));

  @override
  final funi.StatelessWidget funiWidget;

  @override
  m.Widget build(m.BuildContext context) => _toFlutter(
    funiWidget.funiBuild(_FuniBuildContext(context, () => funiWidget)),
  );
}

class _FuniStatefulHost extends m.StatefulWidget with _FuniHostDiagnostics {
  _FuniStatefulHost(this.funiWidget) : super(key: _key(funiWidget.key));

  @override
  final funi.StatefulWidget funiWidget;

  @override
  m.State<_FuniStatefulHost> createState() => _FuniStatefulHostState();
}

/// Keeps the funi state as long as the native element lives (rebuilds of
/// the parent, hot reload).
class _FuniStatefulHostState extends m.State<_FuniStatefulHost>
    implements FuniStateHost {
  late funi.State<funi.StatefulWidget> _state;

  @override
  late final funi.BuildContext funiContext = _FuniBuildContext(
    context,
    () => widget.funiWidget,
  );

  void _mount() {
    final funiWidget = widget.funiWidget;
    _state = funiWidget.funiCreateState();
    _state.funiMount(funiWidget, this);
  }

  @override
  void initState() {
    super.initState();
    _mount();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state.funiDidChangeDependencies();
  }

  @override
  void didUpdateWidget(_FuniStatefulHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newFuniWidget = widget.funiWidget;
    if (funi.Widget.canUpdate(oldWidget.funiWidget, newFuniWidget)) {
      _state.funiUpdate(newFuniWidget);
    } else {
      // Another funi widget type at the same place: a new state, as Flutter
      // would create a new element.
      _state.funiUnmount();
      _mount();
      _state.funiDidChangeDependencies();
    }
  }

  @override
  void markNeedsBuild() => setState(() {});

  @override
  void reassemble() {
    super.reassemble();
    _state.funiReassemble();
  }

  @override
  void dispose() {
    _state.funiUnmount();
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) => _toFlutter(_state.funiBuild());
}

class _FuniInheritedHost extends m.InheritedWidget with _FuniHostDiagnostics {
  _FuniInheritedHost(this.funiWidget)
    : super(key: _key(funiWidget.key), child: _toFlutter(funiWidget.child));

  @override
  final funi.InheritedWidget funiWidget;

  @override
  bool updateShouldNotify(_FuniInheritedHost oldWidget) =>
      oldWidget.funiWidget.runtimeType != funiWidget.runtimeType ||
      funiWidget.funiUpdateShouldNotify(oldWidget.funiWidget);
}

m.GestureDragStartCallback? _flutterPanStart(
  funi.GestureDragStartCallback? callback,
) => callback == null
    ? null
    : (details) => callback(
        funi.DragStartDetails(
          globalPosition: _funiOffset(details.globalPosition),
          localPosition: _funiOffset(details.localPosition),
        ),
      );

m.GestureDragUpdateCallback? _flutterPanUpdate(
  funi.GestureDragUpdateCallback? callback,
) => callback == null
    ? null
    : (details) => callback(
        funi.DragUpdateDetails(
          delta: _funiOffset(details.delta),
          globalPosition: _funiOffset(details.globalPosition),
          localPosition: _funiOffset(details.localPosition),
        ),
      );

m.GestureDragEndCallback? _flutterPanEnd(
  funi.GestureDragEndCallback? callback,
) => callback == null
    ? null
    : (details) => callback(
        funi.DragEndDetails(
          velocity: funi.Velocity(
            pixelsPerSecond: _funiOffset(details.velocity.pixelsPerSecond),
          ),
          globalPosition: _funiOffset(details.globalPosition),
          localPosition: _funiOffset(details.localPosition),
        ),
      );

void Function(dd.DropEventDetails details)? _flutterDropEvent(
  void Function(funi.DropEventDetails details)? callback,
) => callback == null
    ? null
    : (details) => callback(
        funi.DropEventDetails(
          localPosition: _funiOffset(details.localPosition),
          globalPosition: _funiOffset(details.globalPosition),
        ),
      );
