import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:funi_ui/desktop_drop.dart' as funi;
import 'package:funi_ui/file_selector.dart' as funi;
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui/funi_ui_web.dart' as funi;
import 'package:funi_ui/link.dart' as funi;
import 'package:funi_ui/responsive.dart' as funi;
import 'package:funi_ui/services.dart' as funi;
import 'package:funi_ui/vector_shape.dart' as funi;
import 'package:jaspr/dom.dart' as d;
import 'package:jaspr/jaspr.dart' as j;
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'css.dart';
import 'material_localizations.dart';
import 'memory_image.dart';
import 'mouse_position.dart';

/// The services of funi in the browser (the clipboard, the urls), set by
/// [FuniUiJaspr.runApp]; a component on the VM (tests, server rendering)
/// keeps the clipboard in memory.
class _BrowserPlatformServices implements FuniPlatformServices {
  /// As url_launcher on the web: a new tab without access to the page
  /// (`noopener`), the page itself for the schemes that open an app.
  @override
  Future<bool> launchUrl(Uri url, {String? webOnlyWindowName}) async {
    if (url.scheme.toLowerCase() == 'javascript') {
      return false;
    }
    final target =
        webOnlyWindowName ??
        (const {'mailto', 'tel', 'sms'}.contains(url.scheme.toLowerCase())
            ? '_top'
            : '_blank');
    web.window.open(url.toString(), target, 'noopener,noreferrer');
    return true;
  }

  @override
  Future<void> setClipboardText(String text) async {
    try {
      await web.window.navigator.clipboard.writeText(text).toDart;
      return;
    } catch (_) {
      // Not allowed (an insecure page, an old browser): the copy command
      // on a selected text below.
    }
    final area =
        web.document.createElement('textarea') as web.HTMLTextAreaElement
          ..value = text
          ..readOnly = true;
    area.style
      ..position = 'fixed'
      ..top = '0'
      ..opacity = '0';
    web.document.body!.append(area);
    area.select();
    final copied = web.document.execCommand('copy');
    area.remove();
    if (!copied) {
      throw UnsupportedError('The browser refused the copy');
    }
  }

  @override
  Future<String?> getClipboardText() async {
    try {
      return (await web.window.navigator.clipboard.readText().toDart).toDart;
    } catch (_) {
      return null;
    }
  }

  /// The file input of the browser, clicked at once (not after an await:
  /// the browser opens it from a user action only).
  @override
  Future<funi.XFile?> openFile({
    List<funi.XTypeGroup> acceptedTypeGroups = const [],
    String? initialDirectory,
    String? confirmButtonText,
  }) {
    final completer = Completer<funi.XFile?>();
    final input = web.document.createElement('input') as web.HTMLInputElement
      ..type = 'file';
    final accept = _acceptOfTypeGroups(acceptedTypeGroups);
    if (accept.isNotEmpty) {
      input.accept = accept;
    }
    input.style.display = 'none';
    void done(funi.XFile? file) {
      input.remove();
      if (!completer.isCompleted) {
        completer.complete(file);
      }
    }

    input
      ..addEventListener(
        'change',
        ((web.Event _) {
          final files = input.files;
          done(
            files == null || files.length == 0
                ? null
                : _BrowserXFile(files.item(0)!),
          );
        }).toJS,
      )
      ..addEventListener('cancel', ((web.Event _) => done(null)).toJS);
    web.document.body!.append(input);
    input.click();
    return completer.future;
  }

  /// A download, named as [file].
  @override
  Future<bool> saveFile(
    funi.XFile file, {
    List<funi.XTypeGroup> acceptedTypeGroups = const [],
    String? confirmButtonText,
  }) async {
    final bytes = await file.readAsBytes();
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: file.mimeType ?? 'application/octet-stream'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = file.name;
    anchor.style.display = 'none';
    web.document.body!.append(anchor);
    anchor.click();
    anchor.remove();
    // Once the browser read it.
    Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
    return true;
  }
}

/// The `accept` of a file input: the extensions (`.png`), the types and
/// the wild cards; empty when a group takes any file.
String _acceptOfTypeGroups(List<funi.XTypeGroup> groups) {
  if (groups.isEmpty || groups.any((group) => group.allowsAny)) {
    return '';
  }
  return [
    for (final group in groups) ...[
      for (final extension in group.extensions ?? const <String>[])
        if (extension.startsWith('.')) extension else '.$extension',
      ...?group.mimeTypes,
      ...?group.webWildCards,
    ],
  ].join(',');
}

/// A file of the browser (an input or a drop).
class _BrowserXFile extends funi.XFile {
  _BrowserXFile(this._file) : super.platform();

  final web.File _file;

  @override
  String get name => _file.name;

  @override
  String? get mimeType => _file.type.isEmpty ? null : _file.type;

  @override
  Future<int> length() async => _file.size;

  @override
  Future<Uint8List> readAsBytes() async =>
      (await _file.arrayBuffer().toDart).toDart.asUint8List();
}

/// The jaspr platform of funi.
class FuniUiJaspr implements funi.FuniUi {
  /// The jaspr platform of funi, see [funiUiJaspr].
  const FuniUiJaspr();

  @override
  String get name => 'jaspr';

  /// Runs [app] in the `<body>` of the page (jaspr client mode); a router
  /// app writes its route in the url as [urlStrategy] says (unless the page
  /// enforces one: `?url-strategy=`, `<meta name="url-strategy">`).
  @override
  void runApp(
    funi.Widget app, {
    FuniUrlStrategy urlStrategy = FuniUrlStrategy.hash,
  }) {
    funiPlatformServices = _BrowserPlatformServices();
    funiWidgetsBinding = _widgetsBinding;
    j.runApp(component(app, urlStrategy: urlStrategy));
  }

  /// The jaspr component of a funi [widget], to embed it in a jaspr site
  /// (client or server rendered).
  ///
  /// [location] is where a router app (`MaterialApp.router`) starts when
  /// there is no browser (server rendering, tests on the VM): `/` by
  /// default. In the browser, the url says, as [urlStrategy] (the hash or
  /// the path) unless the page enforces one; the links of the app follow
  /// it, on the VM too. [basePath] is the folder of the app on the server
  /// without a browser (`/site/`, the `<base href>` of the page rendered):
  /// the start of its links in the path strategy. In the browser, the
  /// `<base href>` of the page says.
  j.Component component(
    funi.Widget widget, {
    Uri? location,
    FuniUrlStrategy urlStrategy = FuniUrlStrategy.hash,
    String basePath = '/',
  }) => _FuniRouteScope(
    location: location,
    urlStrategy: urlStrategy,
    fieldIds: _FuniFieldIds(),
    basePath: basePath.endsWith('/') ? basePath : '$basePath/',
    child: _FuniLazyHost(widget),
  );
}

/// The jaspr platform of funi: `funiUiJaspr.runApp(const MyApp())`.
const funiUiJaspr = FuniUiJaspr();

/// The native key of a funi key.
j.Key? _key(funi.Key? key) => key == null ? null : j.ValueKey<funi.Key>(key);

/// Converts a funi widget into a jaspr component, in the funi [context] of
/// the nearest host (the primitives read the theme from it).
///
/// The funi widgets with a build (stateless, stateful) become hosts that
/// call it in their own native build. The children of an inherited widget
/// are converted below it (lazy host), so they see it in their context.
j.Component _toJaspr(funi.Widget widget, funi.BuildContext context) =>
    switch (widget) {
      funi.PrimitiveWidget() => _primitive(widget, context),
      // A box around the group (a build as any other below): its role, the
      // arrow keys between its radios.
      funi.RadioGroup() => _element(
        'div',
        key: _key(widget.key),
        classes: 'funi-box funi-pass-w',
        attributes: const {'role': 'radiogroup'},
        events: const {'keydown': _radioGroupKeyDown},
        children: [_FuniStatelessHost(widget)],
      ),
      funi.StatelessWidget() => _FuniStatelessHost(widget),
      funi.StatefulWidget() => _FuniStatefulHost(widget),
      funi.InheritedWidget() => _FuniInheritedHost(widget),
      _ => throw UnsupportedError(
        'funi_ui_jaspr: ${widget.runtimeType} is not a funi widget '
        '(extend StatelessWidget, StatefulWidget or InheritedWidget)',
      ),
    };

j.Component? _toJasprOrNull(funi.Widget? widget, funi.BuildContext context) =>
    widget == null ? null : _toJaspr(widget, context);

List<j.Component> _toJasprList(
  List<funi.Widget> widgets,
  funi.BuildContext context,
) => [for (final widget in widgets) _toJaspr(widget, context)];

j.Component _element(
  String tag, {
  j.Key? key,
  String? classes,
  Map<String, String>? styles,
  Map<String, String>? attributes,
  Map<String, j.EventCallback>? events,
  List<j.Component?> children = const [],
}) => j.Component.element(
  tag: tag,
  key: key,
  classes: classes,
  styles: styles == null || styles.isEmpty ? null : d.Styles(raw: styles),
  attributes: attributes,
  events: events,
  children: children.nonNulls.toList(),
);

/// A `div` box (a flex column) around an optional child.
j.Component _box(
  funi.Widget? child,
  funi.BuildContext context, {
  j.Key? key,
  String tag = 'div',
  String classes = 'funi-box',
  Map<String, String>? styles,
  Map<String, String>? attributes,
  Map<String, j.EventCallback>? events,
}) => _element(
  tag,
  key: key,
  classes: classes,
  styles: styles,
  attributes: attributes,
  events: events,
  children: [_toJasprOrNull(child, context)],
);

/// Whether [widget] takes the whole width its parent allows, as in
/// Flutter: a column stretching its children (its width is the largest
/// allowed), a row as wide as allowed (`MainAxisSize.max`, the default),
/// a container without a width or a padding around one. A css
/// flex item takes the width of its content instead in a center or an
/// align (`max-width` content in a `Center`): these get `funi-fill-w`, they
/// grow there. An infinite width (`double.infinity`, Flutter's "as wide as
/// allowed") is one too.
bool _fillsWidth(funi.Widget? widget) => switch (widget) {
  funi.Flex(
    direction: funi.Axis.vertical,
    crossAxisAlignment: funi.CrossAxisAlignment.stretch,
  ) =>
    true,
  funi.Flex(
    direction: funi.Axis.horizontal,
    mainAxisSize: funi.MainAxisSize.max,
  ) =>
    true,
  funi.SizedBox(width: double.infinity) => true,
  funi.Container(width: double.infinity) => true,
  // Measured: as wide as allowed (but in a row, see _FuniLayoutBuilder).
  funi.LayoutBuilder() => true,
  funi.Container(
    width: null,
    constraints: funi.BoxConstraints(minWidth: double.infinity),
  ) =>
    true,
  funi.Container(width: null, :final child?) => _fillsWidth(child),
  funi.Padding(:final child) => _fillsWidth(child),
  // The effects take the width of their child.
  funi.Opacity(:final child) => _fillsWidth(child),
  funi.AnimatedOpacity(:final child) => _fillsWidth(child),
  funi.Transform(:final child) => _fillsWidth(child),
  funi.IgnorePointer(:final child) => _fillsWidth(child),
  funi.AnimatedScale(:final child) => _fillsWidth(child),
  funi.AnimatedSlide(:final child) => _fillsWidth(child),
  funi.DefaultTextStyle(:final child) => _fillsWidth(child),
  funi.Semantics(:final child) => _fillsWidth(child),
  funi.ExcludeSemantics(:final child) => _fillsWidth(child),
  funi.CallbackShortcuts(:final child) => _fillsWidth(child),
  funi.ExcludeFocus(:final child) => _fillsWidth(child),
  _ => false,
};

/// Whether the width of [widget] is that of a widget built later (a
/// stateless or stateful widget, the child of an inherited one), below a
/// container without a width or a padding: [_fillsWidth] cannot tell here
/// whether it fills, its build has not run. Such a box gets `funi-pass-w`
/// and the page decides (css `:has()`): it fills when what was built does.
bool _passesWidth(funi.Widget? widget) => switch (widget) {
  null => false,
  funi.Container(width: null, :final child?) => _passesWidth(child),
  funi.Padding(:final child) => _passesWidth(child),
  funi.Opacity(:final child) => _passesWidth(child),
  funi.AnimatedOpacity(:final child) => _passesWidth(child),
  funi.Transform(:final child) => _passesWidth(child),
  funi.IgnorePointer(:final child) => _passesWidth(child),
  funi.AnimatedScale(:final child) => _passesWidth(child),
  funi.AnimatedSlide(:final child) => _passesWidth(child),
  funi.DefaultTextStyle(:final child) => _passesWidth(child),
  funi.Semantics(:final child) => _passesWidth(child),
  funi.ExcludeSemantics(:final child) => _passesWidth(child),
  funi.CallbackShortcuts(:final child) => _passesWidth(child),
  funi.ExcludeFocus(:final child) => _passesWidth(child),
  funi.PrimitiveWidget() => false,
  _ => true,
};

/// The class of a box around [widget] for the width it takes: it fills
/// (`funi-fill-w`), what is built below it says (`funi-pass-w`), or neither
/// (null).
String? _widthClass(funi.Widget? widget) => _fillsWidth(widget)
    ? 'funi-fill-w'
    : (_passesWidth(widget) ? 'funi-pass-w' : null);

/// A size of a box given in pixels: neither null (the size of its child)
/// nor infinite (the room allowed, a fill).
bool _isFixed(double? size) => size != null && size.isFinite;

/// The classes of a box of a given size: it does not shrink. An infinite
/// size is not one: the box fills that way (`funi-fill-w`, `funi-fill-h`).
String _sizedClasses(double? width, double? height) => [
  'funi-box',
  if (_isFixed(width) || _isFixed(height)) 'funi-sized',
  // Its child as wide as it (Flutter's tight width).
  if (_isFixed(width)) 'funi-sized-w',
  if (width == double.infinity) 'funi-fill-w',
  if (height == double.infinity) 'funi-fill-h',
].join(' ');

/// The default text of a Material surface (Flutter's `Material` sets it).
Map<String, String> _materialTextCss(funi.BuildContext context) {
  final theme = funi.Theme.of(context);
  return {
    ...textStyleCss(theme.textTheme.bodyMedium),
    'color': colorCss(theme.colorScheme.onSurface),
  };
}

/// Converts a primitive: no default case, a new primitive does not compile
/// until it is mapped here.
j.Component _primitive(funi.PrimitiveWidget widget, funi.BuildContext context) {
  final key = _key(widget.key);
  switch (widget) {
    case funi.Text():
      final span = widget.textSpan;
      return _element(
        'span',
        key: key,
        classes: 'funi-text',
        styles: {
          ...textStyleCss(widget.style, lineHeight: false),
          ...textLayoutCss(widget.textAlign, widget.maxLines, widget.overflow),
        },
        children: [
          // Its glyphs, half a letter spacing to the right (funi-glyphs).
          _element(
            'span',
            classes: 'funi-glyphs',
            children: [
              if (span != null)
                _inlineSpan(span)
              else
                j.Component.text(widget.data ?? ''),
            ],
          ),
        ],
      );
    case funi.Icon():
      return _icon(widget, key);
    case funi.VectorShape():
      return _vectorShape(widget, key);
    case funi.Image():
      final width = widget.width;
      final height = widget.height;
      return _element(
        'img',
        key: key,
        classes: [
          'funi-image',
          if (width == double.infinity) 'funi-fill-w',
          if (height == double.infinity) 'funi-fill-h',
        ].join(' '),
        styles: {
          if (_isFixed(width)) 'width': pxCss(width!),
          if (_isFixed(height)) 'height': pxCss(height!),
          'object-fit': boxFitCss(widget.fit),
        },
        attributes: {
          // An asset at its key: `jaspr build` writes the lib/ folder of
          // each package in packages/<package>/.
          'src': switch (widget.image) {
            funi.NetworkImage(:final url) => url,
            final funi.AssetImage asset => asset.keyName,
            final funi.MemoryImage memory => funiMemoryImageDataUrl(memory),
          },
          'alt': widget.semanticLabel ?? '',
          'decoding': 'async',
        },
      );
    case funi.Center():
      return _box(widget.child, context, key: key, classes: 'funi-center');
    case funi.Flex():
      final row = widget.direction == funi.Axis.horizontal;
      return _element(
        'div',
        key: key,
        classes: [
          'funi-flex',
          if (row) 'funi-row' else 'funi-column',
          if (row && widget.mainAxisSize == funi.MainAxisSize.max)
            'funi-row-max',
          if (!row &&
              widget.crossAxisAlignment == funi.CrossAxisAlignment.stretch)
            'funi-column-stretch',
          if (_fillsWidth(widget)) 'funi-fill-w',
        ].join(' '),
        styles: {
          'justify-content': mainAxisAlignmentCss(widget.mainAxisAlignment),
          'align-items': crossAxisAlignmentCss(widget.crossAxisAlignment),
        },
        children: [
          for (final child in widget.children)
            // A row gives a child an infinite width (Flutter), a
            // LayoutBuilder too when not in an Expanded.
            if (row && child is funi.LayoutBuilder)
              _FuniLayoutBuilder(
                child,
                key: _key(child.key),
                unboundedWidth: true,
              )
            else
              _toJaspr(child, context),
        ],
      );
    case funi.Flexible():
      // Tight (expanded): a share of the free space; loose: its own size,
      // shrinking to fit.
      final tight = widget.fit == funi.FlexFit.tight;
      return _box(
        widget.child,
        context,
        key: key,
        classes: tight ? 'funi-expanded' : 'funi-flexible',
        styles: {
          'flex': tight ? '${widget.flex} 1 0px' : '0 ${widget.flex} auto',
        },
      );
    case funi.SizedBox():
      final width = widget.width;
      final height = widget.height;
      return _box(
        widget.child,
        context,
        key: key,
        classes: _sizedClasses(width, height),
        styles: {
          if (_isFixed(width)) ...fixedWidthCss(width!),
          if (_isFixed(height)) 'height': pxCss(height!),
        },
      );
    case funi.Padding():
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box', ?_widthClass(widget)].join(' '),
        styles: {'padding': edgeInsetsCss(widget.padding)},
      );
    case funi.Container():
      return _container(widget, key, context);
    case funi.ClipRRect():
      return _box(
        widget.child,
        context,
        key: key,
        classes: 'funi-box funi-clip',
        styles: {'border-radius': borderRadiusCss(widget.borderRadius)},
      );
    case funi.IntrinsicHeight():
      // A css row stretches its children to the tallest by itself.
      return j.Component.fragment(key: key, [
        ?_toJasprOrNull(widget.child, context),
      ]);
    case funi.Wrap():
      return _element(
        'div',
        key: key,
        classes: 'funi-wrap',
        styles: {
          'justify-content': wrapAlignmentCss(widget.alignment),
          'align-items': wrapCrossAlignmentCss(widget.crossAxisAlignment),
          if (widget.spacing > 0) 'column-gap': pxCss(widget.spacing),
          if (widget.runSpacing > 0) 'row-gap': pxCss(widget.runSpacing),
        },
        children: _toJasprList(widget.children, context),
      );
    case funi.Align():
      return _align(widget.child, widget.alignment, context, key: key);
    case funi.Stack():
      return _stack(widget, key, context);
    case funi.Positioned():
      return _box(
        widget.child,
        context,
        key: key,
        classes: 'funi-box funi-positioned',
        styles: _positionedCss(
          left: widget.left,
          top: widget.top,
          right: widget.right,
          bottom: widget.bottom,
          width: widget.width,
          height: widget.height,
        ),
      );
    case funi.AnimatedPositioned():
      // The same element at each build: the css transition runs between
      // the two values of a property (none on the first build, none from
      // or to `auto`, as Flutter's from or to null).
      return _box(
        widget.child,
        context,
        key: key,
        classes: 'funi-box funi-positioned funi-implicit',
        styles: {
          ..._positionedCss(
            left: widget.left,
            top: widget.top,
            right: widget.right,
            bottom: widget.bottom,
            width: widget.width,
            height: widget.height,
          ),
          'transition': transitionCss(
            const ['left', 'top', 'right', 'bottom', 'width', 'height'],
            widget.duration,
            widget.curve,
          ),
        },
      );
    case funi.Opacity():
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box', ?_widthClass(widget)].join(' '),
        styles: {'opacity': numberCss(widget.opacity)},
      );
    case funi.AnimatedOpacity():
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box funi-implicit', ?_widthClass(widget)].join(' '),
        styles: {
          'opacity': numberCss(widget.opacity),
          'transition': transitionCss(
            const ['opacity'],
            widget.duration,
            widget.curve,
          ),
        },
      );
    case funi.Transform():
      final offset = widget.offset;
      final alignment = widget.alignment;
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box', ?_widthClass(widget)].join(' '),
        styles: {
          if (offset != null)
            'transform': 'translate(${pxCss(offset.dx)}, ${pxCss(offset.dy)})'
          else ...{
            'transform':
                'scale(${numberCss(widget.scaleX ?? 1)}, '
                '${numberCss(widget.scaleY ?? 1)})',
            'transform-origin': transformOriginCss(alignment),
          },
        },
      );
    case funi.AnimatedScale():
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box funi-implicit', ?_widthClass(widget)].join(' '),
        styles: {
          'transform': 'scale(${numberCss(widget.scale)})',
          'transform-origin': transformOriginCss(widget.alignment),
          'transition': transitionCss(
            const ['transform'],
            widget.duration,
            widget.curve,
          ),
        },
      );
    case funi.AnimatedSlide():
      // A css percentage of a translation is of the element's own box, as
      // the offset of Flutter's slide is of the child's size.
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box funi-implicit', ?_widthClass(widget)].join(' '),
        styles: {
          'transform':
              'translate(${numberCss(widget.offset.dx * 100)}%, '
              '${numberCss(widget.offset.dy * 100)}%)',
          'transition': transitionCss(
            const ['transform'],
            widget.duration,
            widget.curve,
          ),
        },
      );
    case funi.DefaultTextStyle():
      // Inherited by the texts below, field by field. A background is not
      // inherited in css and would paint the whole box: left out.
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box', ?_widthClass(widget)].join(' '),
        styles: {...textStyleCss(widget.style)}..remove('background-color'),
      );
    case funi.IgnorePointer():
      return _box(
        widget.child,
        context,
        key: key,
        classes: [
          'funi-box',
          if (widget.ignoring) 'funi-ignore',
          ?_widthClass(widget),
        ].join(' '),
      );
    case funi.GestureDetector():
      return _FuniPressable(
        key: key,
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        onLongPress: widget.onLongPress,
        onPanStart: widget.onPanStart,
        onPanUpdate: widget.onPanUpdate,
        onPanEnd: widget.onPanEnd,
        onPanCancel: widget.onPanCancel,
        pan: widget.hasPan,
        builder: (events) => _box(
          widget.child,
          context,
          classes: [
            'funi-box',
            if (widget.onLongPress != null) 'funi-long-press',
            if (widget.onDoubleTap != null) 'funi-double-tap',
            if (widget.hasPan) 'funi-pan',
          ].join(' '),
          events: events,
        ),
      );
    case funi.MouseRegion():
      final cursor = _cursorCss(widget.cursor);
      return _box(widget.child, context, key: key, styles: {'cursor': ?cursor});
    case funi.DropTarget():
      return _FuniDropTarget(
        widget,
        key: key,
        builder: (events) => _box(
          widget.child,
          context,
          classes: 'funi-box funi-drop-target',
          events: events,
        ),
      );
    case funi.LayoutBuilder():
      return _FuniLayoutBuilder(widget, key: key);
    case funi.ResponsiveGrid():
      return _element(
        'div',
        key: key,
        classes: 'funi-grid',
        styles: {
          'grid-template-columns': responsiveGridColumnsCss(
            widget.minItemWidth,
          ),
          if (widget.spacing > 0) 'column-gap': pxCss(widget.spacing),
          if (widget.runSpacing > 0) 'row-gap': pxCss(widget.runSpacing),
        },
        children: [
          // A box: its item fills it, as tall as the row.
          for (final child in widget.children)
            _box(child, context, classes: 'funi-box funi-grid-cell'),
        ],
      );
    case funi.ResponsiveRow():
      return _element(
        'div',
        key: key,
        classes: 'funi-responsive-row',
        styles: {
          if (widget.spacing > 0) 'column-gap': pxCss(widget.spacing),
          if (widget.runSpacing > 0) 'row-gap': pxCss(widget.runSpacing),
        },
        children: [
          // A box: its child fills its width; its basis its minimum, its
          // share of the width left its flex.
          for (final child in widget.children)
            _box(
              child.child,
              context,
              classes: 'funi-box funi-responsive-row-cell',
              styles: {'flex': responsiveRowChildFlexCss(child)},
            ),
        ],
      );
    case funi.SingleChildScrollView():
      final padding = widget.padding;
      return _box(
        widget.child,
        context,
        key: key,
        classes: widget.scrollDirection == funi.Axis.horizontal
            ? 'funi-scroll funi-scroll-x'
            : 'funi-scroll',
        styles: {if (padding != null) 'padding': edgeInsetsCss(padding)},
      );
    case funi.ListView(itemBuilder: _?):
      return _FuniLazyList(widget, key: key);
    case funi.ListView():
      final padding = widget.padding;
      return _element(
        'div',
        key: key,
        classes: 'funi-list',
        styles: {if (padding != null) 'padding': edgeInsetsCss(padding)},
        children: _toJasprList(widget.children, context),
      );
    case funi.MaterialApp():
      return _FuniMaterialApp(widget, key: key);
    case funi.Scaffold():
      return _scaffold(widget, key, context);
    case funi.AppBar():
      return _appBar(widget, key, context);
    case funi.FloatingActionButton():
      final theme = funi.Theme.of(context);
      final scheme = theme.colorScheme;
      final fabTheme = theme.floatingActionButtonTheme;
      final onPressed = widget.onPressed;
      final tooltip = widget.tooltip;
      final elevation = fabTheme.elevation;
      final shape = fabTheme.shape;
      return _element(
        'button',
        key: key,
        classes: 'funi-fab',
        styles: {
          'background-color': colorCss(
            widget.backgroundColor ??
                fabTheme.backgroundColor ??
                scheme.primaryContainer,
          ),
          'color': colorCss(
            widget.foregroundColor ??
                fabTheme.foregroundColor ??
                scheme.onPrimaryContainer,
          ),
          if (elevation != null) 'box-shadow': elevationCss(elevation),
          if (shape != null) ...shapeCss(shape),
          // Its icon: its color, 24px (Flutter's IconTheme of the button).
          '--funi-icon-color': 'currentColor',
          '--funi-icon-size': '24px',
        },
        attributes: {
          'type': 'button',
          'title': ?tooltip,
          'aria-label': ?tooltip,
          if (onPressed == null) 'disabled': '',
        },
        events: onPressed == null ? null : d.events(onClick: onPressed),
        children: [_toJasprOrNull(widget.child, context)],
      );
    case funi.Material():
      final borderRadius = widget.borderRadius;
      return _box(
        widget.child,
        context,
        key: key,
        styles: {
          ..._materialTextCss(context),
          'background-color': colorCss(
            widget.color ?? funi.Theme.of(context).canvasColor,
          ),
          if (borderRadius != null)
            'border-radius': borderRadiusCss(borderRadius),
          if (widget.elevation > 0)
            'box-shadow': elevationCss(widget.elevation),
        },
      );
    case funi.InkWell():
      return _inkWell(widget, key, context);
    case funi.ButtonStyleButton():
      return _button(widget, key, context);
    case funi.IconButton():
      return _iconButton(widget, key, context);
    case funi.TextField():
      return _FuniTextField(widget, context, key: key);
    case funi.Checkbox():
      return _checkbox(widget, key, context);
    case funi.Switch():
      return _switch(widget, key, context);
    case funi.AutofillGroup():
      return _FuniAutofillGroup(widget, context, key: key);
    case funi.Radio():
      final state = _radioState(
        context,
        widget.value,
        toggleable: widget.toggleable,
        enabled: widget.enabled,
      );
      return _radio(
        context,
        key: key,
        checked: state.checked,
        onTap: state.onTap,
        activeColor: widget.activeColor,
        fillColor: widget.fillColor,
        tabStop: state.tabStop,
        autofocus: widget.autofocus,
      );
    case funi.ToggleListTile():
      return _toggleListTile(widget, key, context);
    case funi.SelectableChip():
      return _chip(widget, key, context);
    case RawDropdownField():
      return _FuniDropdownField(widget, context, key: key);
    case RawDropdownMenu():
      return _FuniDropdownMenu(widget, context, key: key);
    case funi.Semantics():
      final level = widget.effectiveHeadingLevel;
      final label = widget.label;
      return _box(
        widget.child,
        context,
        key: key,
        tag: level == null ? 'div' : 'h$level',
        classes: level == null ? 'funi-box' : 'funi-box funi-heading',
        attributes: {
          // A link to #<id> scrolls to it, without a script.
          'id': ?widget.identifier,
          'aria-label': ?label,
          // One thing for a screen reader, named by its label: what is
          // inside a role img is not read.
          if (widget.image == true) 'role': 'img',
          // Said again when it changes, whole, after what is being said.
          if (widget.liveRegion == true) ...{
            'aria-live': 'polite',
            'aria-atomic': 'true',
          },
        },
      );
    case funi.ExcludeSemantics():
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box', ?_widthClass(widget)].join(' '),
        attributes: {if (widget.excluding) 'aria-hidden': 'true'},
      );
    case funi.ExcludeFocus():
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box', ?_widthClass(widget)].join(' '),
        // The one tool of html: the pointer and the screen readers go
        // with the focus.
        attributes: {if (widget.excluding) 'inert': ''},
      );
    case funi.CallbackShortcuts():
      final bindings = widget.bindings;
      return _box(
        widget.child,
        context,
        key: key,
        classes: ['funi-box', ?_widthClass(widget)].join(' '),
        events: {
          // The key of the focused element below bubbles here: the first
          // binding that matches is called, and the key stops (no default
          // of the element, nothing for a box above).
          'keydown': (event) {
            final key = event as web.KeyboardEvent;
            if (key.isComposing) {
              return;
            }
            for (final MapEntry(key: activator, value: callback)
                in bindings.entries) {
              if (_activates(activator, key)) {
                key.preventDefault();
                key.stopPropagation();
                callback();
                return;
              }
            }
          },
          // A browser may press a focused button when the space bar goes
          // up, whatever was done of its going down: not for a key bound.
          'keyup': (event) {
            final key = event as web.KeyboardEvent;
            if (bindings.keys.any(
              (activator) => _activates(activator, key, released: true),
            )) {
              key.preventDefault();
            }
          },
        },
      );
    case funi.DocumentHead():
      // The <title> of the page (index.html) comes first and the browser
      // shows the first one: its text follows the title of the app too.
      final title = widget.title;
      if (j.kIsWeb && title != null) {
        scheduleMicrotask(() => web.document.title = title);
      }
      return j.Component.fragment(key: key, [
        j.Document.head(
          title: widget.title,
          meta: {
            'description': ?widget.description,
            'robots': ?widget.robots,
            ...widget.meta,
          },
          children: [
            if (widget.canonical case final canonical?)
              _element(
                'link',
                attributes: {'rel': 'canonical', 'href': '$canonical'},
              ),
            for (final MapEntry(key: language, value: url)
                in widget.alternates.entries)
              _element(
                'link',
                attributes: {
                  'rel': 'alternate',
                  'hreflang': language,
                  'href': '$url',
                },
              ),
            for (final MapEntry(key: property, value: content)
                in widget.properties.entries)
              _element(
                'meta',
                attributes: {'property': property, 'content': content},
              ),
            for (final data in widget.jsonLd)
              _element(
                'script',
                attributes: {'type': 'application/ld+json'},
                children: [d.RawText(jsonLdText(data))],
              ),
          ],
        ),
        _toJaspr(widget.child, context),
      ]);
    case funi.Link():
      // The browser follows the link: no followLink (an InkWell inside is
      // not a button of its own).
      final uri = widget.uri;
      final child = widget.builder(context, null);
      if (uri == null) {
        return _box(child, context, key: key);
      }
      // A route of the router app around (a path, no host): its url in the
      // strategy of the app, followed without loading the page again (a
      // click with a modifier key opens it as the browser does).
      final router =
          !uri.hasScheme &&
              !uri.hasAuthority &&
              uri.path.startsWith('/') &&
              context is _FuniBuildContext
          ? context.element.findAncestorStateOfType<_FuniRouterHostState>()
          : null;
      return _box(
        child,
        context,
        key: key,
        tag: 'a',
        classes: 'funi-box funi-anchor',
        events: router == null || widget.target == funi.LinkTarget.blank
            ? null
            : {
                'click': (event) {
                  if (j.kIsWeb) {
                    final mouse = event as web.MouseEvent;
                    if (mouse.button != 0 ||
                        mouse.ctrlKey ||
                        mouse.metaKey ||
                        mouse.shiftKey ||
                        mouse.altKey) {
                      return;
                    }
                    event.preventDefault();
                  }
                  router.navigate(uri);
                },
              },
        attributes: {
          'href': router == null ? uri.toString() : router.urlOf(uri),
          if (widget.target == funi.LinkTarget.blank) ...{
            'target': '_blank',
            'rel': 'noopener',
          },
        },
      );
    case funi.Card():
      return _card(widget, key, context);
    case funi.ListTile():
      return _listTile(widget, key, context);
    case funi.CircularProgressIndicator():
      return _circularProgress(widget, key, context);
    case funi.Divider():
      final theme = funi.Theme.of(context);
      final dividerTheme = theme.dividerTheme;
      final height = widget.height ?? dividerTheme.space ?? 16;
      final thickness = widget.thickness ?? dividerTheme.thickness ?? 1;
      final color =
          widget.color ??
          dividerTheme.color ??
          theme.colorScheme.outlineVariant;
      return _element(
        'div',
        key: key,
        classes: 'funi-divider',
        styles: {'height': pxCss(height)},
        attributes: {'role': 'separator'},
        children: [
          _element(
            'div',
            styles: {
              'height': pxCss(thickness),
              'background-color': colorCss(color),
              if ((widget.indent ?? 0) > 0)
                'margin-left': pxCss(widget.indent!),
              if ((widget.endIndent ?? 0) > 0)
                'margin-right': pxCss(widget.endIndent!),
            },
          ),
        ],
      );
  }
}

j.Component _container(
  funi.Container container,
  j.Key? key,
  funi.BuildContext context,
) {
  final width = container.width;
  final height = container.height;
  final padding = container.padding;
  final margin = container.margin;
  final color = container.color;
  final decoration = container.decoration;
  final constraints = container.constraints;
  // Flutter's childless Container fills the room its parent gives (the
  // width of a column, the height of a row, a center), none where it is
  // unbounded: a line, a bar, a swatch.
  final fill = container.child == null && constraints == null;
  return _box(
    container.child,
    context,
    key: key,
    classes: [
      _sizedClasses(width, height),
      if (width == null)
        if (fill) 'funi-fill-w' else ?_widthClass(container),
      if (height == null && (fill || constraints?.minHeight == double.infinity))
        'funi-fill-h',
    ].join(' '),
    styles: {
      if (_isFixed(width)) ...fixedWidthCss(width!, constraints),
      if (_isFixed(height)) 'height': pxCss(height!),
      if (constraints != null)
        ...boxConstraintsCss(constraints, widths: !_isFixed(width)),
      if (padding != null) 'padding': edgeInsetsCss(padding),
      if (margin != null) 'margin': edgeInsetsCss(margin),
      if (color != null) 'background-color': colorCss(color),
      if (decoration != null) ...boxDecorationCss(decoration),
    },
  );
}

/// The css of a positioned child of a stack: the distances and sizes
/// given, in pixels.
Map<String, String> _positionedCss({
  double? left,
  double? top,
  double? right,
  double? bottom,
  double? width,
  double? height,
}) => {
  if (left != null) 'left': pxCss(left),
  if (top != null) 'top': pxCss(top),
  if (right != null) 'right': pxCss(right),
  if (bottom != null) 'bottom': pxCss(bottom),
  if (width != null) 'width': pxCss(width),
  if (height != null) 'height': pxCss(height),
};

/// The css keyword of an alignment coordinate (-1, 0 or 1), null for a
/// value between.
String? _alignKeyword(double value) => switch (value) {
  -1.0 => 'start',
  0.0 => 'center',
  1.0 => 'end',
  _ => null,
};

/// The share of the free space before the child of an alignment
/// coordinate: 0 (start) to 1 (end), as Flutter's `Alignment`.
String _alignShare(double value) {
  final share = ((value + 1) / 2).clamp(0.0, 1.0);
  return share == share.roundToDouble()
      ? '${share.round()}'
      : share.toStringAsFixed(4);
}

/// A box filling its parent, its child at [alignment] (Flutter's `Align`):
/// a column then a row whose spacers (`::before`, `::after`) share the
/// free space as the alignment says, any value between -1 and 1.
j.Component _align(
  funi.Widget? child,
  funi.Alignment alignment,
  funi.BuildContext context, {
  j.Key? key,
  String classes = 'funi-align',
}) => _element(
  'div',
  key: key,
  classes: classes,
  styles: {
    '--funi-align-x': _alignShare(alignment.x),
    '--funi-align-y': _alignShare(alignment.y),
  },
  children: [
    _element(
      'div',
      // A child filling the width takes it all (no room to share).
      classes: _fillsWidth(child)
          ? 'funi-align-row funi-align-row-fill'
          : 'funi-align-row',
      children: [_toJasprOrNull(child, context)],
    ),
  ],
);

/// A stack: a css grid of one cell holding the children that are not
/// positioned (aligned by the grid, or each in an [_align] box for an
/// alignment between the edges and the center), the positioned ones
/// `position: absolute`. Every child is positioned (relative or absolute)
/// so they all paint in their order.
j.Component _stack(funi.Stack stack, j.Key? key, funi.BuildContext context) {
  final alignment = stack.alignment;
  final expand = stack.fit == funi.StackFit.expand;
  final x = _alignKeyword(alignment.x);
  final y = _alignKeyword(alignment.y);
  final byGrid = expand || (x != null && y != null);
  return _element(
    'div',
    key: key,
    classes: stack.clipBehavior == funi.Clip.none
        ? 'funi-stack'
        : 'funi-stack funi-stack-clip',
    styles: {
      if (!expand && x != null && y != null) ...{
        'justify-items': x,
        'align-items': y,
      },
    },
    children: [
      for (final child in stack.children)
        if (byGrid ||
            child is funi.Positioned ||
            child is funi.AnimatedPositioned)
          _toJaspr(child, context)
        else
          _align(child, alignment, context),
    ],
  );
}

/// Taps, double taps and long presses on the element of [builder], as
/// Flutter's gesture recognizers: a double tap waits for the second tap, a
/// long press is the main pointer held 500ms without moving away.
class _FuniPressable extends j.StatefulComponent {
  const _FuniPressable({
    super.key,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.onPanStart,
    this.onPanUpdate,
    this.onPanEnd,
    this.onPanCancel,
    this.pan = false,
    required this.builder,
  });

  final funi.VoidCallback? onTap;
  final funi.VoidCallback? onDoubleTap;
  final funi.VoidCallback? onLongPress;
  final funi.GestureDragStartCallback? onPanStart;
  final funi.GestureDragUpdateCallback? onPanUpdate;
  final funi.GestureDragEndCallback? onPanEnd;
  final funi.GestureDragCancelCallback? onPanCancel;

  /// Whether it follows drags.
  final bool pan;

  /// Builds the element, given its events.
  final j.Component Function(Map<String, j.EventCallback> events) builder;

  @override
  j.State<_FuniPressable> createState() => _FuniPressableState();
}

class _FuniPressableState extends j.State<_FuniPressable> {
  /// Flutter's `kDoubleTapTimeout`.
  static const _doubleTapTimeout = Duration(milliseconds: 300);

  /// Flutter's `kLongPressTimeout`.
  static const _longPressTimeout = Duration(milliseconds: 500);

  /// Flutter's `kTouchSlop`: a pointer moving further is not a long press.
  static const _touchSlop = 18.0;

  /// The first tap, waiting for a second one.
  Timer? _tapTimer;

  /// The pointer held, before it is a long press.
  Timer? _longPressTimer;
  var _downX = 0.0;
  var _downY = 0.0;

  /// A long press happened: the click that ends it is not a tap.
  var _longPressed = false;

  /// Flutter's `kPrecisePointerPanSlop` (a mouse) and `kPanSlop` (a
  /// finger, a pen).
  static const _mousePanSlop = 2.0;
  static const _touchPanSlop = 36.0;

  /// The pointer of a drag (down, maybe not yet past the slop).
  int? _panPointer;

  /// The pointer went past the slop: a drag, reported.
  var _panning = false;

  /// A drag happened: the click that ends it is not a tap.
  var _panned = false;

  web.Element? _panElement;
  var _panDownX = 0.0;
  var _panDownY = 0.0;
  var _panLastX = 0.0;
  var _panLastY = 0.0;

  funi.Offset _local(double clientX, double clientY) {
    final rect = _panElement?.getBoundingClientRect();
    return rect == null
        ? funi.Offset(clientX, clientY)
        : funi.Offset(clientX - rect.left, clientY - rect.top);
  }

  void _panDown(web.PointerEvent pointer) {
    _panned = false;
    if (pointer.button != 0 || _panPointer != null) {
      return;
    }
    final element = pointer.currentTarget as web.Element?;
    _panPointer = pointer.pointerId;
    _panning = false;
    _panElement = element;
    _panDownX = _panLastX = mouseClientX(pointer);
    _panDownY = _panLastY = mouseClientY(pointer);
    // The moves outside of the box are its own until the pointer is up.
    try {
      element?.setPointerCapture(pointer.pointerId);
    } catch (_) {
      // The pointer is gone already.
    }
  }

  void _panMove(web.PointerEvent pointer) {
    if (pointer.pointerId != _panPointer) {
      return;
    }
    final x = mouseClientX(pointer);
    final y = mouseClientY(pointer);
    if (!_panning) {
      final slop = pointer.pointerType == 'mouse'
          ? _mousePanSlop
          : _touchPanSlop;
      final dx = x - _panDownX;
      final dy = y - _panDownY;
      if (dx * dx + dy * dy <= slop * slop) {
        return;
      }
      _panning = true;
      _panned = true;
      // Neither a long press nor a tap any more.
      _longPressTimer?.cancel();
      _longPressTimer = null;
      _tapTimer?.cancel();
      _tapTimer = null;
      // Started where the pointer went down: the moves add up to the drag.
      component.onPanStart?.call(
        funi.DragStartDetails(
          globalPosition: funi.Offset(_panDownX, _panDownY),
          localPosition: _local(_panDownX, _panDownY),
        ),
      );
    }
    final delta = funi.Offset(x - _panLastX, y - _panLastY);
    _panLastX = x;
    _panLastY = y;
    if (delta != funi.Offset.zero) {
      component.onPanUpdate?.call(
        funi.DragUpdateDetails(
          delta: delta,
          globalPosition: funi.Offset(x, y),
          localPosition: _local(x, y),
        ),
      );
    }
  }

  void _panUp(web.PointerEvent pointer, {required bool cancelled}) {
    if (pointer.pointerId != _panPointer) {
      return;
    }
    final panning = _panning;
    final x = mouseClientX(pointer);
    final y = mouseClientY(pointer);
    final local = _local(x, y);
    _panPointer = null;
    _panning = false;
    _panElement = null;
    if (!panning) {
      return;
    }
    if (cancelled) {
      component.onPanCancel?.call();
    } else {
      component.onPanEnd?.call(
        funi.DragEndDetails(
          globalPosition: funi.Offset(x, y),
          localPosition: local,
        ),
      );
    }
  }

  @override
  void dispose() {
    _tapTimer?.cancel();
    _longPressTimer?.cancel();
    super.dispose();
  }

  void _click() {
    if (_longPressed) {
      _longPressed = false;
      return;
    }
    if (_panned) {
      _panned = false;
      return;
    }
    final onDoubleTap = component.onDoubleTap;
    if (onDoubleTap == null) {
      component.onTap?.call();
      return;
    }
    final first = _tapTimer;
    if (first != null && first.isActive) {
      first.cancel();
      _tapTimer = null;
      onDoubleTap();
      return;
    }
    _tapTimer = Timer(_doubleTapTimeout, () {
      _tapTimer = null;
      if (mounted) {
        component.onTap?.call();
      }
    });
  }

  void _pointerDown(web.Event event) {
    final pointer = event as web.PointerEvent;
    _longPressed = false;
    if (pointer.button != 0) {
      return;
    }
    _downX = mouseClientX(pointer);
    _downY = mouseClientY(pointer);
    _longPressTimer?.cancel();
    _longPressTimer = Timer(_longPressTimeout, () {
      _longPressTimer = null;
      if (mounted) {
        _longPressed = true;
        // No tap after it, nor a first tap waiting.
        _tapTimer?.cancel();
        _tapTimer = null;
        component.onLongPress?.call();
      }
    });
  }

  void _pointerMove(web.Event event) {
    final timer = _longPressTimer;
    if (timer == null) {
      return;
    }
    final pointer = event as web.PointerEvent;
    final dx = mouseClientX(pointer) - _downX;
    final dy = mouseClientY(pointer) - _downY;
    if (dx * dx + dy * dy > _touchSlop * _touchSlop) {
      timer.cancel();
      _longPressTimer = null;
    }
  }

  void _pointerEnd(web.Event event) {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  @override
  j.Component build(j.BuildContext context) {
    final tap = component.onTap != null || component.onDoubleTap != null;
    final longPress = component.onLongPress != null;
    final pan = component.pan;
    return component.builder({
      if (tap || longPress) 'click': (_) => _click(),
      if (longPress || pan) ...{
        'pointerdown': (event) {
          if (longPress) {
            _pointerDown(event);
          }
          if (pan) {
            _panDown(event as web.PointerEvent);
          }
        },
        'pointermove': (event) {
          if (longPress) {
            _pointerMove(event);
          }
          if (pan) {
            _panMove(event as web.PointerEvent);
          }
        },
        'pointerup': (event) {
          if (longPress) {
            _pointerEnd(event);
          }
          if (pan) {
            _panUp(event as web.PointerEvent, cancelled: false);
          }
        },
        'pointercancel': (event) {
          if (longPress) {
            _pointerEnd(event);
          }
          if (pan) {
            _panUp(event as web.PointerEvent, cancelled: true);
          }
        },
        // Captured during a drag: a leave ends a long press only.
        if (longPress) 'pointerleave': _pointerEnd,
      },
      if (pan) ...{
        // No drag of the browser's own (an image, a selection).
        'dragstart': (event) => event.preventDefault(),
        'lostpointercapture': (event) =>
            _panUp(event as web.PointerEvent, cancelled: true),
      },
      // The menu of a long press on a touch screen.
      if (longPress)
        'contextmenu': (event) {
          if (_longPressTimer != null || _longPressed) {
            event.preventDefault();
          }
        },
    });
  }
}

/// The css cursor of [cursor], null for `defer`.
String? _cursorCss(funi.MouseCursor cursor) => switch (cursor.kind) {
  'basic' => 'default',
  'click' => 'pointer',
  'text' => 'text',
  'forbidden' => 'not-allowed',
  'move' => 'move',
  'grab' => 'grab',
  'grabbing' => 'grabbing',
  'precise' => 'crosshair',
  'resizeLeftRight' => 'ew-resize',
  'resizeUpDown' => 'ns-resize',
  'resizeUpLeftDownRight' => 'nwse-resize',
  'resizeUpRightDownLeft' => 'nesw-resize',
  _ => null,
};

/// A [funi.DropTarget]: the drag and drop events of its box, files only
/// (a drag of a text or a link of the page is not one).
class _FuniDropTarget extends j.StatefulComponent {
  const _FuniDropTarget(this.widget, {super.key, required this.builder});

  final funi.DropTarget widget;

  /// Builds the element, given its events.
  final j.Component Function(Map<String, j.EventCallback>? events) builder;

  @override
  j.State<_FuniDropTarget> createState() => _FuniDropTargetState();
}

class _FuniDropTargetState extends j.State<_FuniDropTarget> {
  /// The enter events not yet left (each child entered sends its own).
  var _depth = 0;

  final _pageSubscriptions = <StreamSubscription<web.Event>>[];

  @override
  void initState() {
    super.initState();
    if (j.kIsWeb) {
      // A file dropped next to the target is not opened by the browser
      // (the page replaced by the file).
      void keepPage(web.Event event) {
        if (_hasFiles(event)) {
          event.preventDefault();
        }
      }

      _pageSubscriptions
        ..add(
          web.EventStreamProviders.dragOverEvent
              .forTarget(web.window)
              .listen(keepPage),
        )
        ..add(
          web.EventStreamProviders.dropEvent
              .forTarget(web.window)
              .listen(keepPage),
        );
    }
  }

  @override
  void dispose() {
    for (final subscription in _pageSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  static bool _hasFiles(web.Event event) {
    final types = (event as web.DragEvent).dataTransfer?.types.toDart;
    return types?.any((type) => type.toDart == 'Files') ?? false;
  }

  funi.DropEventDetails _details(web.Event event) {
    final drag = event as web.DragEvent;
    final x = mouseClientX(drag);
    final y = mouseClientY(drag);
    final rect = (drag.currentTarget as web.Element?)?.getBoundingClientRect();
    return funi.DropEventDetails(
      localPosition: rect == null
          ? funi.Offset(x, y)
          : funi.Offset(x - rect.left, y - rect.top),
      globalPosition: funi.Offset(x, y),
    );
  }

  void _exit(web.Event event) {
    if (_depth > 0) {
      _depth = 0;
      component.widget.onDragExited?.call(_details(event));
    }
  }

  @override
  j.Component build(j.BuildContext context) {
    final widget = component.widget;
    return component.builder(
      !widget.enable
          ? null
          : {
              'dragenter': (event) {
                if (!_hasFiles(event)) {
                  return;
                }
                event.preventDefault();
                if (_depth++ == 0) {
                  widget.onDragEntered?.call(_details(event));
                }
              },
              'dragover': (event) {
                if (!_hasFiles(event)) {
                  return;
                }
                event.preventDefault();
                (event as web.DragEvent).dataTransfer?.dropEffect = 'copy';
                widget.onDragUpdated?.call(_details(event));
              },
              'dragleave': (event) {
                if (!_hasFiles(event) || _depth == 0) {
                  return;
                }
                if (--_depth == 0) {
                  widget.onDragExited?.call(_details(event));
                }
              },
              'drop': (event) {
                if (!_hasFiles(event)) {
                  return;
                }
                event.preventDefault();
                _exit(event);
                final list = (event as web.DragEvent).dataTransfer?.files;
                final files = <funi.XFile>[
                  if (list != null)
                    for (var i = 0; i < list.length; i++)
                      _BrowserXFile(list.item(i)!),
                ];
                final position = _details(event);
                widget.onDragDone?.call(
                  funi.DropDoneDetails(
                    files: files,
                    localPosition: position.localPosition,
                    globalPosition: position.globalPosition,
                  ),
                );
              },
            },
    );
  }
}

/// The interactive states a css rule gives a button, by the suffix of
/// their variables: `:hover`, `:focus-visible`, `:active`.
const _buttonStates = {
  'hover': funi.WidgetState.hovered,
  'focus': funi.WidgetState.focused,
  'press': funi.WidgetState.pressed,
};

/// A Material button as a `<button>`: its style resolved field by field
/// ([styles]: its own, the theme's, the Material 3 default, as Flutter's
/// `ButtonStyleButton`) for its rest state (disabled or not), then for
/// each state css gives (hovered, focused, pressed) as css variables
/// (`--funi-bg-hover`, `--funi-overlay-press`...) the base css applies.
/// Its tap target is 48px (Flutter's padded tap target): a margin around a
/// smaller button.
j.Component _styledButton(
  funi.BuildContext context, {
  required j.Key? key,
  required List<funi.ButtonStyle?> styles,
  required funi.VoidCallback? onPressed,
  funi.VoidCallback? onLongPress,
  funi.FocusNode? focusNode,
  String? tooltip,
  required List<j.Component?> children,
  String classes = 'funi-button',
}) {
  final enabled = onPressed != null || onLongPress != null;
  T? resolve<T>(
    funi.WidgetStateProperty<T?>? Function(funi.ButtonStyle style) field,
    Set<funi.WidgetState> states,
  ) {
    for (final style in styles) {
      if (style == null) {
        continue;
      }
      final value = field(style)?.resolve(states);
      if (value != null) {
        return value;
      }
    }
    return null;
  }

  // Flutter's: the icon color of the button or of the theme, then their
  // foreground, then the default icon color and foreground.
  funi.Color? iconColor(Set<funi.WidgetState> states) {
    final [widgetStyle, themeStyle, defaultStyle] = styles;
    return widgetStyle?.iconColor?.resolve(states) ??
        themeStyle?.iconColor?.resolve(states) ??
        widgetStyle?.foregroundColor?.resolve(states) ??
        themeStyle?.foregroundColor?.resolve(states) ??
        defaultStyle?.iconColor?.resolve(states) ??
        defaultStyle?.foregroundColor?.resolve(states);
  }

  String? colorOrNull(funi.Color? color) =>
      color == null ? null : colorCss(color);
  String sideColor(funi.BorderSide? side) =>
      side == null || side.width <= 0 ? 'transparent' : colorCss(side.color);

  final rest = enabled
      ? const <funi.WidgetState>{}
      : const {funi.WidgetState.disabled};
  final background = colorOrNull(resolve((s) => s.backgroundColor, rest));
  final foreground = colorOrNull(resolve((s) => s.foregroundColor, rest));
  final icon = colorOrNull(iconColor(rest));
  final shadow = elevationCss(resolve((s) => s.elevation, rest) ?? 0);
  final side = resolve((s) => s.side, rest);
  final padding = resolve((s) => s.padding, rest);
  final minimumSize = resolve((s) => s.minimumSize, rest);
  final iconSize = resolve((s) => s.iconSize, rest);
  final shape = resolve((s) => s.shape, rest) ?? const funi.StadiumBorder();
  // A side in any state: a border of the width of the rest one (or 1).
  final sideWidth =
      side?.width ??
      (enabled
          ? _buttonStates.values
                .map((state) => resolve((s) => s.side, {state})?.width)
                .nonNulls
                .firstOrNull
          : null);
  final styleCss = <String, String>{
    // The label's font, not its color: the foreground is (Flutter's
    // `ButtonStyle.textStyle`). A theme whose labelLarge has a color (the
    // festenao themes) would paint every label in it, inline over the
    // `color: var(--funi-fg)` of the stylesheet.
    ..._colorless(textStyleCss(resolve((s) => s.textStyle, rest))),
    '--funi-bg': ?background,
    '--funi-fg': ?foreground,
    '--funi-icon': ?icon,
    if (iconSize != null) '--funi-icon-size': pxCss(iconSize),
    if (shadow != 'none') '--funi-shadow': shadow,
    // Drawn over the edge of the button, as Flutter paints the side of
    // its shape: no room taken (a border would make an outlined icon
    // button 42 high, an outlined button 2 wider).
    if (sideWidth != null && sideWidth > 0) ...{
      '--funi-side-width': pxCss(sideWidth),
      '--funi-side': sideColor(side),
    },
    'border-radius': shapeCss(shape)['border-radius']!,
    if (padding != null) 'padding': edgeInsetsCss(padding),
    if (minimumSize != null) ...{
      'min-width': pxCss(minimumSize.width),
      'min-height': pxCss(minimumSize.height),
      if (minimumSize.width < 48 || minimumSize.height < 48)
        'margin':
            '${pxCss(math.max(0, (48 - minimumSize.height) / 2))} '
            '${pxCss(math.max(0, (48 - minimumSize.width) / 2))}',
    } else
      'margin': '4px 0',
  };
  if (enabled) {
    for (final MapEntry(key: suffix, value: state) in _buttonStates.entries) {
      final states = {state};
      final overlay = resolve((s) => s.overlayColor, states);
      if (overlay != null) {
        styleCss['--funi-overlay-$suffix'] = colorCss(overlay);
      }
      void ifChanged(String name, String? value, String? restValue) {
        if (value != null && value != restValue) {
          styleCss['--funi-$name-$suffix'] = value;
        }
      }

      ifChanged(
        'bg',
        colorOrNull(resolve((s) => s.backgroundColor, states)),
        background,
      );
      ifChanged(
        'fg',
        colorOrNull(resolve((s) => s.foregroundColor, states)),
        foreground,
      );
      ifChanged('icon', colorOrNull(iconColor(states)), icon);
      ifChanged(
        'shadow',
        elevationCss(resolve((s) => s.elevation, states) ?? 0),
        shadow,
      );
      if (sideWidth != null && sideWidth > 0) {
        ifChanged(
          'side',
          sideColor(resolve((s) => s.side, states)),
          sideColor(side),
        );
      }
    }
  }
  j.Component element(Map<String, j.EventCallback>? events) => _element(
    'button',
    classes: classes,
    styles: styleCss,
    attributes: {
      'type': 'button',
      'title': ?tooltip,
      'aria-label': ?tooltip,
      if (!enabled) 'disabled': '',
    },
    events: events,
    children: children,
  );
  if (focusNode != null) {
    // The same button, its element given to the node.
    return _FuniFocusable(
      key: key,
      node: focusNode,
      builder: (focus) => onLongPress == null
          ? element({
              if (onPressed != null) ...d.events(onClick: onPressed),
              ...focus,
            })
          : _FuniPressable(
              onTap: onPressed,
              onLongPress: onLongPress,
              builder: (events) => element({...events, ...focus}),
            ),
    );
  }
  if (onLongPress == null) {
    return j.Component.fragment(key: key, [
      element(onPressed == null ? null : d.events(onClick: onPressed)),
    ]);
  }
  return _FuniPressable(
    key: key,
    onTap: onPressed,
    onLongPress: onLongPress,
    builder: element,
  );
}

/// The first element of the page at [element] or below it: a fragment (a
/// button is in one) has none of its own, nor has a bare text; what is
/// in the `<head>` (a DocumentHead's) is passed over.
web.Element? _firstDomElement(j.Element element) {
  web.Element? node;
  void visit(j.Element element) {
    if (node != null) {
      return;
    }
    if (element is j.RenderObjectElement) {
      final below = element.renderObject.node;
      if (below != null && below.isA<web.Element>()) {
        final found = below as web.Element;
        // What a DocumentHead writes goes to the <head> (its <title>, its
        // meta): not in the page, nor anything below it. Flutter gives the
        // box of its child, next.
        if (web.document.head?.contains(found) ?? false) {
          return;
        }
        node = found;
        return;
      }
    }
    element.visitChildren(visit);
  }

  visit(element);
  return node;
}

/// A control with a [funi.FocusNode]: the node is given the element of
/// the control ([builder] builds it with the `focus` and `blur` listeners
/// it is handed), nothing is added to the page.
class _FuniFocusable extends j.StatefulComponent {
  const _FuniFocusable({super.key, required this.node, required this.builder});

  final funi.FocusNode node;

  /// Builds the control, given the events that follow its focus.
  final j.Component Function(Map<String, j.EventCallback> events) builder;

  @override
  j.State<_FuniFocusable> createState() => _FuniFocusableState();
}

class _FuniFocusableState extends j.State<_FuniFocusable>
    implements FuniFocusAttachment {
  /// Asked for the focus before its element is in the page.
  var _wanted = false;

  @override
  void initState() {
    super.initState();
    funiAttachFocusNode(component.node, this);
  }

  @override
  void didUpdateComponent(_FuniFocusable oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.node != component.node) {
      funiDetachFocusNode(oldComponent.node, this);
      funiAttachFocusNode(component.node, this);
    }
  }

  @override
  void dispose() {
    funiDetachFocusNode(component.node, this);
    super.dispose();
  }

  /// The element of the control, null on a server and before it is in the
  /// page.
  web.HTMLElement? get _element {
    if (!j.kIsWeb || !mounted) {
      return null;
    }
    final node = _firstDomElement(context as j.Element);
    return node != null && node.isA<web.HTMLElement>()
        ? node as web.HTMLElement
        : null;
  }

  @override
  bool get hasFocus {
    final element = _element;
    final active = element == null ? null : web.document.activeElement;
    return active != null && element!.contains(active);
  }

  @override
  bool get hasPrimaryFocus {
    final element = _element;
    return element != null && element == web.document.activeElement;
  }

  @override
  void requestFocus() {
    if (!j.kIsWeb) {
      return;
    }
    final element = _element;
    if (element != null) {
      // Nothing for a button turned off, or a box without a tabindex.
      element.focus();
      return;
    }
    // Not in the page yet: once it is.
    if (!_wanted) {
      _wanted = true;
      context.binding.addPostFrameCallback(() {
        if (_wanted && mounted) {
          _wanted = false;
          _element?.focus();
        }
      });
    }
  }

  @override
  void unfocus() {
    _wanted = false;
    if (hasFocus) {
      final active = web.document.activeElement;
      if (active != null && active.isA<web.HTMLElement>()) {
        (active as web.HTMLElement).blur();
      }
    }
  }

  /// The node is disposed: nothing was made for it.
  @override
  void nodeDisposed() {}

  void _changed(web.Event event) => funiFocusNodeChanged(component.node);

  @override
  j.Component build(j.BuildContext context) =>
      component.builder({'focus': _changed, 'blur': _changed});
}

/// A text, elevated, filled or outlined button: its label, or its icon and
/// its label 8px apart.
j.Component _button(
  funi.ButtonStyleButton button,
  j.Key? key,
  funi.BuildContext context,
) {
  final widgetStyle = button.style;
  final themeStyle = button.themeStyleOf(context);
  final icon = button.icon;
  final label = _toJasprOrNull(button.child, context);
  final end =
      (button.iconAlignment ??
          widgetStyle?.iconAlignment ??
          themeStyle?.iconAlignment) ==
      funi.IconAlignment.end;
  return _styledButton(
    context,
    key: key,
    styles: [widgetStyle, themeStyle, button.defaultStyleOf(context)],
    onPressed: button.onPressed,
    onLongPress: button.onLongPress,
    focusNode: button.focusNode,
    classes: icon == null ? 'funi-button' : 'funi-button funi-button-icon',
    children: [
      if (icon != null && !end) _toJaspr(icon, context),
      label,
      if (icon != null && end) _toJaspr(icon, context),
    ],
  );
}

/// An icon button: its icon, its tooltip; its color, icon size and padding
/// under its own style (Flutter's `IconButton.styleFrom` of them).
j.Component _iconButton(
  funi.IconButton button,
  j.Key? key,
  funi.BuildContext context,
) {
  final adjusted =
      button.color == null && button.iconSize == null && button.padding == null
      ? null
      : funi.IconButton.styleFrom(
          foregroundColor: button.color,
          iconSize: button.iconSize,
          padding: button.padding,
        );
  final style = button.style?.merge(adjusted) ?? adjusted;
  return _styledButton(
    context,
    key: key,
    styles: [
      style,
      button.themeStyleOf(context),
      button.defaultStyleOf(context),
    ],
    onPressed: button.onPressed,
    focusNode: button.focusNode,
    tooltip: button.tooltip,
    classes: 'funi-button funi-icon-button',
    children: [_toJaspr(button.icon, context)],
  );
}

/// [css] without its color (a css variable gives it).
Map<String, String> _colorless(Map<String, String> css) =>
    {...css}..remove('color');

/// The ids of the inputs of the text fields (their `<label for>`), in build
/// order: the same on the server and in the browser, counted per app (a
/// server renders many pages, a browser hydrates one).
class _FuniFieldIds {
  var _next = 0;

  String next() => 'funi-field-${_next++}';
}

/// The ids of the fields of an app without a route scope.
final _fallbackFieldIds = _FuniFieldIds();

/// The next field id of the app of [context].
String _nextFieldId(j.BuildContext context) {
  final element = context
      .getElementForInheritedComponentOfExactType<_FuniRouteScope>();
  final scope = element?.component as _FuniRouteScope?;
  return (scope?.fieldIds ?? _fallbackFieldIds).next();
}

/// The `type` and `inputmode` of an input of a keyboard type.
(String type, String? inputMode) _inputType(
  funi.TextInputType type, {
  required bool obscureText,
}) {
  if (obscureText) {
    return ('password', null);
  }
  return switch (funi.TextInputType.values[type.index]) {
    funi.TextInputType.number => (
      'text',
      type.decimal ?? false ? 'decimal' : 'numeric',
    ),
    funi.TextInputType.phone => ('tel', 'tel'),
    funi.TextInputType.emailAddress => ('email', 'email'),
    funi.TextInputType.url => ('url', 'url'),
    funi.TextInputType.none => ('text', 'none'),
    funi.TextInputType.webSearch => ('search', 'search'),
    _ => ('text', null),
  };
}

/// The `enterkeyhint` of a keyboard action.
String? _enterKeyHint(funi.TextInputAction? action) => switch (action) {
  funi.TextInputAction.done => 'done',
  funi.TextInputAction.go => 'go',
  funi.TextInputAction.next => 'next',
  funi.TextInputAction.previous => 'previous',
  funi.TextInputAction.search => 'search',
  funi.TextInputAction.send => 'send',
  funi.TextInputAction.newline => 'enter',
  _ => null,
};

/// A Material text field: an `<input>` (a `<textarea>` for several lines)
/// in its decoration (floating label, hint, helper, error, icons, border),
/// laid out as Flutter's `InputDecorator`, its text kept in step with its
/// controller both ways.
class _FuniTextField extends j.StatefulComponent {
  const _FuniTextField(this.field, this.funiContext, {super.key});

  final funi.TextField field;

  /// The context of the field, for its icons and its theme.
  final funi.BuildContext funiContext;

  @override
  j.State<_FuniTextField> createState() => _FuniTextFieldState();
}

class _FuniTextFieldState extends j.State<_FuniTextField> {
  late final _id = _nextFieldId(context);
  final _inputKey = j.GlobalNodeKey<web.HTMLElement>();
  funi.TextEditingController? _own;
  funi.TextEditingController? _listened;

  /// Set while the element changes the controller: no echo.
  var _syncing = false;

  funi.TextEditingController get _controller =>
      component.field.controller ?? (_own ??= funi.TextEditingController());

  @override
  void initState() {
    super.initState();
    _listen();
    if (j.kIsWeb && component.field.autofocus) {
      Timer.run(() => _inputKey.currentNode?.focus());
    }
  }

  void _listen() {
    final controller = _controller;
    if (identical(controller, _listened)) {
      return;
    }
    _listened?.removeListener(_changed);
    _listened = controller;
    controller.addListener(_changed);
  }

  @override
  void didUpdateComponent(_FuniTextField oldComponent) {
    super.didUpdateComponent(oldComponent);
    _listen();
  }

  @override
  void dispose() {
    _listened?.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    // On the VM (a server, a test) there is no element: the markup of
    // the next build says the text.
    if (!_syncing && j.kIsWeb) {
      // A change by code: the element follows.
      final node = _inputKey.currentNode;
      final text = _controller.text;
      if (node.isA<web.HTMLInputElement>()) {
        final input = node as web.HTMLInputElement;
        if (input.value != text) {
          input.value = text;
        }
      } else if (node.isA<web.HTMLTextAreaElement>()) {
        final input = node as web.HTMLTextAreaElement;
        if (input.value != text) {
          input.value = text;
        }
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _input(web.Event event) {
    final target = event.target;
    final String value;
    final int start;
    final int end;
    if (target.isA<web.HTMLTextAreaElement>()) {
      final input = target as web.HTMLTextAreaElement;
      value = input.value;
      start = input.selectionStart;
      end = input.selectionEnd;
    } else {
      final input = target as web.HTMLInputElement;
      value = input.value;
      start = input.selectionStart ?? value.length;
      end = input.selectionEnd ?? value.length;
    }
    _syncing = true;
    try {
      _controller.value = funi.TextEditingValue(
        text: value,
        selection: funi.TextSelection(baseOffset: start, extentOffset: end),
      );
    } finally {
      _syncing = false;
    }
    component.field.onChanged?.call(value);
  }

  void _keyDown(web.Event event) {
    final key = event as web.KeyboardEvent;
    if (key.key != 'Enter' || key.isComposing) {
      return;
    }
    final field = component.field;
    final action = field.textInputAction;
    if (field.maxLines != 1) {
      if (action == null || action == funi.TextInputAction.newline) {
        return;
      }
      event.preventDefault();
    }
    final onEditingComplete = field.onEditingComplete;
    if (onEditingComplete != null) {
      onEditingComplete();
    } else {
      switch (action) {
        case funi.TextInputAction.next:
          _moveFocus(1);
        case funi.TextInputAction.previous:
          _moveFocus(-1);
        case funi.TextInputAction.none:
          break;
        default:
          _inputKey.currentNode?.blur();
      }
    }
    field.onSubmitted?.call(_controller.text);
  }

  /// Flutter's `nextFocus`/`previousFocus`: the next focusable element of
  /// the page.
  void _moveFocus(int delta) {
    final node = _inputKey.currentNode;
    if (node == null) {
      return;
    }
    final all = web.document.querySelectorAll(
      'input:not([disabled]), textarea:not([disabled]), '
      'button:not([disabled]), a[href], [tabindex]:not([tabindex="-1"])',
    );
    for (var i = 0; i < all.length; i++) {
      if (all.item(i) == node) {
        final next = i + delta;
        if (next >= 0 && next < all.length) {
          (all.item(next)! as web.HTMLElement).focus();
        }
        return;
      }
    }
  }

  /// A press in the box, out of the input: the input takes the focus (as
  /// Flutter's field, the whole box is its target). A press on one of its
  /// buttons (a suffix icon) leaves the focus where it is: they are in the
  /// field's tap region on Flutter, a focused field stays focused.
  void _boxPointerDown(web.Event event) {
    final target = event.target;
    final node = _inputKey.currentNode;
    if (node == null || target == node || !target.isA<web.Element>()) {
      return;
    }
    event.preventDefault();
    if ((target as web.Element).closest('button, a, [role=button]') != null) {
      return;
    }
    node.focus();
  }

  @override
  j.Component build(j.BuildContext context) {
    final field = component.field;
    final funiContext = component.funiContext;
    final theme = funi.Theme.of(funiContext);
    final enabled = field.isEnabled;
    final text = _controller.text;
    final raw = field.decoration;
    final decoration =
        (raw ?? const funi.InputDecoration(border: funi.InputBorder.none))
            .applyDefaults(theme.inputDecorationTheme);
    final error = raw != null && decoration.errorText != null;
    final resolved = _resolveFieldDecoration(
      theme,
      decoration,
      enabled: enabled,
      error: error,
      style: field.style,
    );
    final rest = resolved.rest;

    // The text.
    final inputStyle = rest.inputStyle;
    final fontSize = inputStyle.fontSize ?? 16;
    // Each line in whole pixels, as Flutter lays a text out (14 at
    // 1.43: 20, not 20.02).
    final lineHeight = (fontSize * (inputStyle.height ?? 1.2)).roundToDouble();
    final maxLines = field.maxLines;
    final minLines = field.minLines;
    final multiline = maxLines != 1;
    final fixedLines = minLines == null ? maxLines : null;
    final lines = fixedLines ?? minLines ?? 1;
    final (type, inputMode) = _inputType(
      field.effectiveKeyboardType,
      obscureText: field.obscureText,
    );
    // The first hint, as Flutter on the web: several tokens are not a list
    // of choices in html (a browser ignores `email username`).
    final autocomplete = field.autofillHints.isEmpty
        ? null
        : funi.autofillHintHtmlToken(field.autofillHints.first);
    final input = _element(
      multiline ? 'textarea' : 'input',
      key: _inputKey,
      classes: 'funi-field-input',
      styles: {
        ..._colorless(textStyleCss(inputStyle)),
        'line-height': pxCss(lineHeight),
        if (fixedLines != null)
          'height': pxCss(lineHeight * fixedLines)
        else ...{
          'min-height': pxCss(lineHeight * lines),
          if (maxLines != null) 'max-height': pxCss(lineHeight * maxLines),
        },
        if (field.textAlign != funi.TextAlign.start)
          'text-align': field.textAlign.name,
      },
      attributes: {
        'id': _id,
        if (!multiline) ...{'type': type, 'value': text},
        if (multiline && fixedLines != null) 'rows': '$fixedLines',
        'inputmode': ?inputMode,
        'enterkeyhint': ?_enterKeyHint(field.textInputAction),
        'placeholder': ?decoration.hintText,
        // Its name too: what a browser reads when it saves a form.
        if (autocomplete != null) ...{
          'autocomplete': autocomplete,
          'name': autocomplete,
        },
        if (!field.autocorrect) ...{
          'autocorrect': 'off',
          'spellcheck': 'false',
        },
        'autocapitalize': switch (field.textCapitalization) {
          funi.TextCapitalization.words => 'words',
          funi.TextCapitalization.sentences => 'sentences',
          funi.TextCapitalization.characters => 'characters',
          funi.TextCapitalization.none => 'off',
        },
        if (field.maxLength != null) 'maxlength': '${field.maxLength}',
        if (field.autofocus) 'autofocus': '',
        if (field.readOnly) 'readonly': '',
        if (!enabled) 'disabled': '',
        if (error) 'aria-invalid': 'true',
        if (decoration.errorText != null || decoration.helperText != null)
          'aria-describedby': '$_id-support',
      },
      events: enabled ? {'input': _input, 'keydown': _keyDown} : null,
      children: [if (multiline) j.Component.text(text)],
    );

    final maxLength = field.maxLength;
    return _decoratedField(
      funiContext: funiContext,
      decoration: decoration,
      rest: rest,
      hover: resolved.hover,
      focus: resolved.focus,
      id: _id,
      input: input,
      inputHeight: lineHeight * lines,
      hasValue: text.isNotEmpty,
      enabled: enabled,
      error: error,
      counterText:
          decoration.counterText ??
          (maxLength == null ? null : '${text.runes.length}/$maxLength'),
      boxEvents: enabled ? {'mousedown': _boxPointerDown} : null,
    );
  }
}

/// The decoration of a field at rest, hovered and focused (the last two
/// null for a disabled field).
({
  ResolvedInputDecoration rest,
  ResolvedInputDecoration? hover,
  ResolvedInputDecoration? focus,
})
_resolveFieldDecoration(
  funi.ThemeData theme,
  funi.InputDecoration decoration, {
  required bool enabled,
  required bool error,
  funi.TextStyle? style,
}) {
  final base = {
    if (!enabled) funi.WidgetState.disabled,
    if (error) funi.WidgetState.error,
  };
  ResolvedInputDecoration resolve(Set<funi.WidgetState> states) =>
      ResolvedInputDecoration.resolve(theme, decoration, {
        ...base,
        ...states,
      }, style: style);
  return (
    rest: resolve(const {}),
    hover: enabled ? resolve({funi.WidgetState.hovered}) : null,
    focus: enabled ? resolve({funi.WidgetState.focused}) : null,
  );
}

/// A field in its decoration, laid out as Flutter's `InputDecorator`:
/// [input] (an `<input>`, a `<textarea>`, the value of a dropdown),
/// [inputHeight] high, in the box of the field, with the floating label,
/// the icons, the border and the supporting line (the error or the helper,
/// [counterText]) of [decoration]. [hasValue]: the field is not empty (its
/// label floats). [trailing] is a control at the end of the box,
/// [trailingWidth] wide (the arrow of a dropdown); [overlay] comes last in
/// the box, over the rest (the `<select>` of a dropdown), then [menu] (the
/// open menu of a dropdown, a popover).
j.Component _decoratedField({
  required funi.BuildContext funiContext,
  required funi.InputDecoration decoration,
  required ResolvedInputDecoration rest,
  required ResolvedInputDecoration? hover,
  required ResolvedInputDecoration? focus,
  required String id,
  required j.Component input,
  required double inputHeight,
  required bool hasValue,
  required bool enabled,
  required bool error,
  String? counterText,
  double trailingWidth = 0,
  j.Component? trailing,
  j.Component? overlay,
  j.Component? menu,
  String? extraClasses,
  Map<String, j.EventCallback>? boxEvents,
  double suffixIconWidth = InputDecoratorLayout.iconBoxSize,
  j.Component? sizer,
}) {
  // The layout of Flutter's InputDecorator.
  final border = rest.border;
  final borderWidth = border.borderSide.width;
  final labelText = decoration.labelText;
  final layout = InputDecoratorLayout.of(
    decoration,
    inputHeight: inputHeight,
    labelFontSize: rest.labelStyle.fontSize ?? 16,
    labelHeight: rest.floatingLabelStyle.fontSize ?? 16,
    borderWidth: borderWidth,
    trailingWidth: trailingWidth,
    suffixIconWidth: suffixIconWidth,
  );
  final behavior =
      decoration.floatingLabelBehavior ?? funi.FloatingLabelBehavior.auto;
  final float =
      behavior == funi.FloatingLabelBehavior.always ||
      (behavior == funi.FloatingLabelBehavior.auto && hasValue);
  final filled = decoration.filled ?? false;
  final kind = switch (border) {
    funi.OutlineInputBorder() => 'outline',
    funi.UnderlineInputBorder() => 'underline',
    funi.NoInputBorder() => 'none',
  };
  final radius = switch (border) {
    funi.OutlineInputBorder(:final borderRadius) => borderRadiusCss(
      borderRadius,
    ),
    funi.UnderlineInputBorder(:final borderRadius) when filled =>
      borderRadiusCss(borderRadius),
    _ => null,
  };
  final classes = [
    'funi-field',
    'funi-field-$kind',
    ?extraClasses,
    if (filled) 'funi-field-filled',
    if (labelText != null) 'funi-field-labeled',
    if (float) 'funi-field-float',
    if (behavior == funi.FloatingLabelBehavior.auto) 'funi-field-auto',
    if (behavior == funi.FloatingLabelBehavior.never && hasValue)
      'funi-field-label-hidden',
    if (error) 'funi-field-error',
    if (!enabled) 'funi-field-disabled',
  ].join(' ');
  String color(funi.Color value) => colorCss(value);
  final floating = rest.floatingLabelStyle;
  final vars = <String, String>{
    if (filled) '--funi-field-fill': color(rest.fillColor),
    if (filled && hover != null)
      '--funi-field-fill-hover': color(
        funi.Color.alphaBlend(hover.hoverColor, hover.fillColor),
      ),
    '--funi-field-bw': pxCss(borderWidth),
    '--funi-field-bc': color(border.borderSide.color),
    if (hover != null) ...{
      '--funi-field-bw-hover': pxCss(hover.border.borderSide.width),
      '--funi-field-bc-hover': color(hover.border.borderSide.color),
    },
    if (focus != null) ...{
      '--funi-field-bw-focus': pxCss(focus.border.borderSide.width),
      '--funi-field-bc-focus': color(focus.border.borderSide.color),
    },
    '--funi-label-color': color(rest.labelStyle.color!),
    '--funi-flabel-color': color(floating.color!),
    if (hover != null)
      '--funi-flabel-color-hover': color(hover.floatingLabelStyle.color!),
    if (focus != null)
      '--funi-flabel-color-focus': color(focus.floatingLabelStyle.color!),
    if (floating.fontSize != null)
      '--funi-flabel-fs': pxCss(floating.fontSize!),
    if (floating.fontWeight != null)
      '--funi-flabel-fw': '${floating.fontWeight!.value}',
    if (floating.letterSpacing != null)
      '--funi-flabel-ls': pxCss(floating.letterSpacing!),
    if (floating.fontFamily != null)
      '--funi-flabel-ff': fontFamilyCss(floating.fontFamily!),
    '--funi-flabel-left': pxCss(layout.floatingLabelStart),
    '--funi-flabel-top': border.isOutline
        ? 'calc(${pxCss(layout.floatingLabelTop - borderWidth / 2)} + '
              'var(--funi-bw-now) / 2)'
        : pxCss(layout.floatingLabelTop),
    '--funi-hint-color': color(rest.hintStyle.color!),
    'color': color(rest.inputStyle.color!),
    '--funi-caret': color(rest.cursorColor),
  };

  // The supporting line: the error or the helper, the counter.
  final supporting = decoration.errorText ?? decoration.helperText;
  final support = supporting == null && (counterText ?? '').isEmpty
      ? null
      : _element(
          'div',
          classes: 'funi-field-support',
          styles: {
            'padding':
                '${pxCss(InputDecoratorLayout.supportingTop)} '
                '${pxCss(layout.supportingEnd)} 0 '
                '${pxCss(layout.supportingStart)}',
          },
          children: [
            _element(
              'div',
              classes: 'funi-field-helper',
              styles: textStyleCss(error ? rest.errorStyle : rest.helperStyle),
              attributes: {'id': '$id-support', if (error) 'role': 'alert'},
              children: [if (supporting != null) j.Component.text(supporting)],
            ),
            if ((counterText ?? '').isNotEmpty)
              _element(
                'div',
                classes: 'funi-field-counter',
                styles: textStyleCss(rest.helperStyle),
                children: [j.Component.text(counterText!)],
              ),
          ],
        );

  final prefixIcon = decoration.prefixIcon;
  final suffixIcon = decoration.suffixIcon;
  return _element(
    'div',
    classes: classes,
    styles: vars,
    children: [
      _element(
        'div',
        classes: 'funi-field-box',
        styles: {
          'min-height': pxCss(layout.containerHeight),
          'padding':
              '${pxCss(layout.inputTop)} ${pxCss(layout.inputEnd)} '
              '${pxCss(layout.containerHeight - layout.inputTop - inputHeight)} '
              '${pxCss(layout.inputStart)}',
          'border-radius': ?radius,
        },
        events: boxEvents,
        children: [
          if (kind == 'outline')
            _element(
              'fieldset',
              classes: 'funi-field-notch',
              styles: {
                'padding-left':
                    'calc(${pxCss(layout.floatingLabelStart - (border as funi.OutlineInputBorder).gapPadding)} - '
                    'var(--funi-bw-now))',
                'border-radius': ?radius,
              },
              attributes: {'aria-hidden': 'true'},
              children: [
                if (labelText != null)
                  _element(
                    'legend',
                    children: [
                      _element(
                        'span',
                        styles: {
                          ..._colorless(
                            textStyleCss(
                              floating.copyWith(
                                fontSize:
                                    (floating.fontSize ?? 16) *
                                    InputDecoratorLayout.floatingLabelScale,
                                letterSpacing: floating.letterSpacing == null
                                    ? null
                                    : floating.letterSpacing! *
                                          InputDecoratorLayout
                                              .floatingLabelScale,
                              ),
                            ),
                          ),
                          'padding': '0 ${pxCss(border.gapPadding)}',
                        },
                        children: [j.Component.text(labelText)],
                      ),
                    ],
                  ),
              ],
            ),
          if (prefixIcon != null)
            _element(
              'div',
              classes: 'funi-field-icon funi-field-prefix',
              styles: {'--funi-icon-color': color(rest.prefixIconColor)},
              children: [_toJaspr(prefixIcon, funiContext)],
            ),
          if (labelText != null)
            _element(
              'label',
              classes: 'funi-field-label',
              styles: {
                ..._colorless(textStyleCss(rest.labelStyle)),
                'left': pxCss(layout.labelStart),
                'max-width':
                    'calc(100% - ${pxCss(layout.labelStart + layout.inputEnd)})',
              },
              attributes: {'for': id},
              children: [j.Component.text(labelText)],
            ),
          input,
          if (suffixIcon != null)
            _element(
              'div',
              classes: 'funi-field-icon funi-field-suffix',
              styles: {
                '--funi-icon-color': color(rest.suffixIconColor),
                if (suffixIconWidth != InputDecoratorLayout.iconBoxSize) ...{
                  'width': pxCss(suffixIconWidth),
                  'height': pxCss(suffixIconWidth),
                },
              },
              children: [_toJaspr(suffixIcon, funiContext)],
            ),
          if (trailing != null)
            _element(
              'div',
              classes: 'funi-field-trailing',
              styles: {
                'right': pxCss(layout.trailingEnd),
                'width': pxCss(trailingWidth),
              },
              children: [trailing],
            ),
          ?overlay,
          ?menu,
        ],
      ),
      support,
      ?sizer,
    ],
  );
}

/// The interactive states of a toggle (checkbox, switch), by the suffix of
/// their css variables.
const _toggleStates = {
  'hover': funi.WidgetState.hovered,
  'focus': funi.WidgetState.focused,
  'press': funi.WidgetState.pressed,
};

/// A Material checkbox: a `role=checkbox` button, 48x48, its 18x18 box in
/// the middle, its check mark (a dash for null) an svg.
///
/// [presentational]: the box of a list tile, which is the control: only the
/// look, 40x40.
j.Component _checkbox(
  funi.Checkbox checkbox,
  j.Key? key,
  funi.BuildContext context, {
  bool presentational = false,
}) {
  final theme = funi.Theme.of(context);
  final enabled = checkbox.enabled;
  final value = checkbox.value;
  final base = {
    if (value ?? true) funi.WidgetState.selected,
    if (!enabled) funi.WidgetState.disabled,
  };
  final rest = resolveCheckboxColors(checkbox, theme, base);
  final radius =
      checkbox.shape?.borderRadius ??
      theme.checkboxTheme.shape?.borderRadius ??
      const funi.BorderRadius.all(funi.Radius.circular(2));
  final styles = <String, String>{
    '--funi-cb-fill': colorCss(rest.fill),
    '--funi-cb-check': colorCss(rest.check),
    '--funi-cb-side': colorCss(rest.side.color),
    '--funi-cb-bw': pxCss(rest.side.width),
    '--funi-cb-radius': borderRadiusCss(radius),
  };
  if (enabled) {
    for (final MapEntry(key: suffix, value: state) in _toggleStates.entries) {
      final colors = resolveCheckboxColors(checkbox, theme, {...base, state});
      final overlay = colors.overlay;
      if (overlay != null) {
        styles['--funi-overlay-$suffix'] = colorCss(overlay);
      }
      if (colors.fill != rest.fill) {
        styles['--funi-cb-fill-$suffix'] = colorCss(colors.fill);
      }
      if (colors.side != rest.side) {
        styles['--funi-cb-side-$suffix'] = colorCss(colors.side.color);
        styles['--funi-cb-bw-$suffix'] = pxCss(colors.side.width);
      }
    }
  }
  final onChanged = checkbox.onChanged;
  return _element(
    presentational ? 'span' : 'button',
    key: key,
    classes: presentational
        ? 'funi-toggle funi-checkbox funi-toggle-tile'
        : 'funi-toggle funi-checkbox',
    styles: styles,
    attributes: presentational
        ? const {'aria-hidden': 'true'}
        : {
            'type': 'button',
            'role': 'checkbox',
            'aria-label': ?checkbox.semanticLabel,
            'aria-checked': switch (value) {
              true => 'true',
              false => 'false',
              null => 'mixed',
            },
            if (!enabled) 'disabled': '',
          },
    events: presentational || onChanged == null
        ? null
        : d.events(onClick: () => onChanged(checkbox.nextValue)),
    children: [
      _element(
        'span',
        classes: 'funi-checkbox-box',
        children: [
          if (value != false)
            _element(
              'svg',
              attributes: {
                'viewBox': '0 0 18 18',
                'width': '18',
                'height': '18',
                'aria-hidden': 'true',
              },
              children: [
                _element(
                  'path',
                  attributes: {
                    // Flutter's check (0.15,0.45 0.4,0.7 0.85,0.25) and dash
                    // (0.2,0.5 0.8,0.5) of an 18 box.
                    'd': value == true
                        ? 'M2.7 8.1 L7.2 12.6 L15.3 4.5'
                        : 'M3.6 9 L14.4 9',
                    'fill': 'none',
                    'stroke': 'var(--funi-cb-check)',
                    'stroke-width': '2',
                  },
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

/// A Material switch: a `role=switch` button, 60x48, its 52x32 track and
/// its thumb (16 off, 24 on, 28 pressed).
///
/// [presentational]: the switch of a list tile, which is the control: only
/// the look, 60x40.
j.Component _switch(
  funi.Switch widget,
  j.Key? key,
  funi.BuildContext context, {
  bool presentational = false,
}) {
  final theme = funi.Theme.of(context);
  final enabled = widget.enabled;
  final base = {
    if (widget.value) funi.WidgetState.selected,
    if (!enabled) funi.WidgetState.disabled,
  };
  final rest = resolveSwitchColors(widget, theme, base);
  final styles = <String, String>{
    '--funi-sw-thumb': colorCss(rest.thumb),
    '--funi-sw-track': colorCss(rest.track),
    '--funi-sw-outline': colorCss(rest.trackOutline),
  };
  if (enabled) {
    for (final MapEntry(key: suffix, value: state) in _toggleStates.entries) {
      final colors = resolveSwitchColors(widget, theme, {...base, state});
      final overlay = colors.overlay;
      if (overlay != null) {
        styles['--funi-overlay-$suffix'] = colorCss(overlay);
      }
      if (colors.thumb != rest.thumb) {
        styles['--funi-sw-thumb-$suffix'] = colorCss(colors.thumb);
      }
      if (colors.track != rest.track) {
        styles['--funi-sw-track-$suffix'] = colorCss(colors.track);
      }
    }
  }
  final onChanged = widget.onChanged;
  return _element(
    presentational ? 'span' : 'button',
    key: key,
    classes: [
      'funi-toggle',
      'funi-switch',
      if (widget.value) 'funi-switch-on',
      if (presentational) 'funi-toggle-tile',
    ].join(' '),
    styles: styles,
    attributes: presentational
        ? const {'aria-hidden': 'true'}
        : {
            'type': 'button',
            'role': 'switch',
            'aria-checked': '${widget.value}',
            if (!enabled) 'disabled': '',
          },
    events: presentational || onChanged == null
        ? null
        : d.events(onClick: () => onChanged(!widget.value)),
    children: [
      _element('span', classes: 'funi-switch-track'),
      _element('span', classes: 'funi-switch-overlay'),
      _element('span', classes: 'funi-switch-thumb'),
    ],
  );
}

// ---------------------------------------------------------------------------
// The controls of a form, text fields apart.

/// An autofill group: the `<form>` of its fields, what a browser needs to
/// propose a saved name, email and address for all of them at once (each
/// `<input>` says what it is with its `autocomplete`). Never submitted:
/// the app reads its controllers. A group in a group is a plain box (html
/// forms do not nest).
class _FuniAutofillGroup extends j.StatelessComponent {
  const _FuniAutofillGroup(this.group, this.funiContext, {super.key});

  final funi.AutofillGroup group;

  /// The context of the group, for its child.
  final funi.BuildContext funiContext;

  @override
  j.Component build(j.BuildContext context) {
    final nested =
        context.dependOnInheritedComponentOfExactType<_FuniAutofillScope>() !=
        null;
    return _element(
      nested ? 'div' : 'form',
      classes: 'funi-box',
      attributes: nested
          ? null
          // Before the page is live too (server rendered): Enter in a field
          // must not load the page again.
          : const {'novalidate': '', 'onsubmit': 'return false'},
      events: nested ? null : {'submit': (event) => event.preventDefault()},
      children: [_FuniAutofillScope(_toJaspr(group.child, funiContext))],
    );
  }
}

/// Tells an autofill group it is in another one.
class _FuniAutofillScope extends j.InheritedComponent {
  const _FuniAutofillScope(j.Component child) : super(child: child);

  @override
  bool updateShouldNotify(_FuniAutofillScope oldComponent) => false;
}

/// The arrow keys in a radio group: the next (or the previous) radio takes
/// the focus and is picked, around the group (the html radio group
/// pattern, Flutter's `RadioGroup` too).
void _radioGroupKeyDown(web.Event event) {
  final delta = switch ((event as web.KeyboardEvent).key) {
    'ArrowDown' || 'ArrowRight' => 1,
    'ArrowUp' || 'ArrowLeft' => -1,
    _ => 0,
  };
  final target = event.target;
  final group = event.currentTarget;
  if (delta == 0 || !target.isA<web.Element>() || !group.isA<web.Element>()) {
    return;
  }
  const radioSelector = '[role=radio]';
  final current = (target as web.Element).closest(radioSelector);
  if (current == null) {
    return;
  }
  final all = (group as web.Element).querySelectorAll(radioSelector);
  final radios = <web.HTMLElement>[];
  for (var i = 0; i < all.length; i++) {
    final radio = all.item(i)! as web.HTMLElement;
    // Those of this group (not of a group in it), enabled.
    if (radio.closest('[role=radiogroup]') == group &&
        !radio.hasAttribute('disabled') &&
        radio.getAttribute('aria-disabled') != 'true') {
      radios.add(radio);
    }
  }
  final index = radios.indexOf(current as web.HTMLElement);
  if (index < 0 || radios.length < 2) {
    return;
  }
  event.preventDefault();
  final next = radios[(index + delta) % radios.length];
  next.focus();
  next.click();
}

/// What a radio of [value] is in the group around [context]: selected or
/// not, what a tap does (null: nothing), and whether Tab stops on it (on
/// the selected radio of a group only, the arrow keys reach the others).
({bool checked, funi.VoidCallback? onTap, bool tabStop}) _radioState(
  funi.BuildContext context,
  Object? value, {
  required bool toggleable,
  required bool? enabled,
}) {
  final scope = RadioGroupScope.maybeOf(context);
  final checked = scope != null && scope.groupValue == value;
  final onChanged = scope?.onChanged;
  return (
    checked: checked,
    onTap: onChanged == null || !(enabled ?? true)
        ? null
        : () {
            if (!checked) {
              onChanged(value);
            } else if (toggleable) {
              onChanged(null);
            }
          },
    tabStop: checked || scope?.groupValue == null,
  );
}

/// A Material radio button: a `role=radio` button, 48x48, its 18px circle
/// (a 2px ring) and its 9px dot in the middle. [presentational]: the radio
/// of a list tile, which is the control: only the look, 40x40.
j.Component _radio(
  funi.BuildContext context, {
  j.Key? key,
  required bool checked,
  required funi.VoidCallback? onTap,
  required funi.Color? activeColor,
  required funi.WidgetStateProperty<funi.Color?>? fillColor,
  bool tabStop = true,
  bool autofocus = false,
  bool presentational = false,
}) {
  final theme = funi.Theme.of(context);
  final enabled = onTap != null;
  final base = {
    if (checked) funi.WidgetState.selected,
    if (!enabled) funi.WidgetState.disabled,
  };
  final rest = resolveRadioColors(activeColor, fillColor, theme, base);
  final styles = <String, String>{'--funi-radio-fill': colorCss(rest.fill)};
  if (enabled && !presentational) {
    for (final MapEntry(key: suffix, value: state) in _toggleStates.entries) {
      final colors = resolveRadioColors(activeColor, fillColor, theme, {
        ...base,
        state,
      });
      final overlay = colors.overlay;
      if (overlay != null) {
        styles['--funi-overlay-$suffix'] = colorCss(overlay);
      }
      if (colors.fill != rest.fill) {
        styles['--funi-radio-fill-$suffix'] = colorCss(colors.fill);
      }
    }
  }
  return _element(
    presentational ? 'span' : 'button',
    key: key,
    classes: [
      'funi-toggle',
      'funi-radio',
      if (checked) 'funi-radio-on',
      if (presentational) 'funi-toggle-tile',
    ].join(' '),
    styles: styles,
    attributes: presentational
        ? const {'aria-hidden': 'true'}
        : {
            'type': 'button',
            'role': 'radio',
            'aria-checked': '$checked',
            if (enabled) 'tabindex': tabStop ? '0' : '-1' else 'disabled': '',
            if (autofocus) 'autofocus': '',
          },
    events: presentational || onTap == null ? null : d.events(onClick: onTap),
    children: [
      _element(
        'span',
        classes: 'funi-radio-ring',
        children: [_element('span', classes: 'funi-radio-dot')],
      ),
    ],
  );
}

/// A list tile with a control (Flutter's `CheckboxListTile`,
/// `SwitchListTile`, `RadioListTile`): the tile is the control (its role,
/// its state; a tap, Enter or Space toggles it), the box, the switch or the
/// radio in it only shows the state, shrunk as Flutter's (40 high).
j.Component _toggleListTile(
  funi.ToggleListTile tile,
  j.Key? key,
  funi.BuildContext context,
) {
  final j.Component control;
  final String role;
  final String checked;
  final funi.VoidCallback? onTap;
  var tabStop = true;
  switch (tile) {
    case funi.CheckboxListTile():
      final checkbox = tile.checkbox;
      final onChanged = checkbox.onChanged;
      control = _checkbox(checkbox, null, context, presentational: true);
      role = 'checkbox';
      checked = switch (tile.value) {
        true => 'true',
        false => 'false',
        null => 'mixed',
      };
      onTap = onChanged == null ? null : () => onChanged(checkbox.nextValue);
    case funi.SwitchListTile():
      final onChanged = tile.onChanged;
      control = _switch(tile.switchWidget, null, context, presentational: true);
      role = 'switch';
      checked = '${tile.value}';
      onTap = onChanged == null ? null : () => onChanged(!tile.value);
    case funi.RadioListTile():
      final state = _radioState(
        context,
        tile.value,
        toggleable: tile.toggleable,
        enabled: tile.enabled,
      );
      control = _radio(
        context,
        checked: state.checked,
        onTap: state.onTap,
        activeColor: tile.activeColor,
        fillColor: tile.fillColor,
        presentational: true,
      );
      role = 'radio';
      checked = '${state.checked}';
      onTap = state.onTap;
      tabStop = state.tabStop;
  }
  final controlLeading = tile.controlLeading;
  return _listTile(
    funi.ListTile(
      leading: controlLeading ? null : tile.secondary,
      title: tile.title,
      subtitle: tile.subtitle,
      trailing: controlLeading ? tile.secondary : null,
      isThreeLine: tile.isThreeLine,
      dense: tile.dense,
      shape: tile.shape,
      // Flutter: the texts and the icon of a selected tile take the color
      // of the control.
      selectedColor:
          tile.activeColor ?? funi.Theme.of(context).colorScheme.primary,
      contentPadding: tile.contentPadding,
      enabled: onTap != null,
      onTap: onTap,
      selected: tile.selected,
      tileColor: tile.tileColor,
      selectedTileColor: tile.selectedTileColor,
    ),
    key,
    context,
    control: control,
    controlLeading: controlLeading,
    role: role,
    checked: checked,
    tabStop: tabStop,
  );
}

/// A Material selectable chip (filter, choice): a toggle button 48 high,
/// its visible box (38 high, 8 rounded corners, a 1px border) in the
/// middle, a check mark before its label when selected.
j.Component _chip(
  funi.SelectableChip chip,
  j.Key? key,
  funi.BuildContext context,
) {
  final style = resolveChipStyle(chip, funi.Theme.of(context));
  final selected = chip.selected;
  final onSelected = chip.onSelected;
  final background = style.background;
  final side = style.side;
  return _element(
    'button',
    key: key,
    classes: selected ? 'funi-chip funi-chip-on' : 'funi-chip',
    attributes: {
      'type': 'button',
      'aria-pressed': '$selected',
      if (onSelected == null) 'disabled': '',
    },
    events: onSelected == null
        ? null
        : d.events(onClick: () => onSelected(!selected)),
    children: [
      _element(
        'span',
        classes: 'funi-chip-box',
        styles: {
          'border-radius': ?shapeCss(style.shape)['border-radius'],
          'border': '${pxCss(side.width)} solid ${colorCss(side.color)}',
          if (background != null) 'background-color': colorCss(background),
        },
        children: [
          if (selected && style.showCheckmark)
            _element(
              'span',
              classes: 'funi-chip-check',
              styles: {'color': colorCss(style.checkmarkColor)},
              children: [
                _element(
                  'svg',
                  attributes: {
                    'viewBox': '0 0 20 20',
                    'width': '20',
                    'height': '20',
                    'aria-hidden': 'true',
                  },
                  children: [
                    _element(
                      'path',
                      attributes: {
                        // Flutter's check (0.15,0.45 0.4,0.7 0.85,0.25) of
                        // a 15 box, 2.5 in its 20 slot.
                        'd': 'M4.75 9.25 L8.5 13 L15.25 6.25',
                        'fill': 'none',
                        'stroke': 'currentColor',
                        'stroke-width': '2',
                      },
                    ),
                  ],
                ),
              ],
            ),
          _element(
            'span',
            classes: 'funi-chip-label',
            styles: textStyleCss(style.labelStyle),
            children: [_toJaspr(chip.label, context)],
          ),
        ],
      ),
    ],
  );
}

/// The text of an item of a dropdown in the list of the browser: that of
/// its [funi.Text], its value otherwise.
String _dropdownItemText(funi.DropdownMenuItem<Object?> item) {
  final child = item.child;
  if (child is funi.Text) {
    return child.data ?? child.textSpan?.toPlainText() ?? '';
  }
  return '${item.value ?? ''}';
}

/// Whether the menu of a dropdown is funi's own ([_DropdownMenuState]):
/// not on a phone or a tablet (a coarse pointer, the list of the browser is
/// its picker there), nor in a browser without popovers.
bool get _ownDropdownMenu =>
    j.kIsWeb &&
    _popoverSupported &&
    !web.window.matchMedia('(pointer: coarse)').matches;

/// Whether the browser has popovers (it knows `:popover-open`).
final bool _popoverSupported = () {
  try {
    web.document.createElement('div').matches(':popover-open');
    return true;
  } catch (_) {
    return false;
  }
}();

/// Where the menu of a dropdown is in the window.
typedef _MenuPlacement = ({
  double left,
  double top,
  double width,
  double maxHeight,
});

/// The overlays of the rows of a menu (Flutter's): hovered (8%) and
/// highlighted (12%: the selected row at first, then the one of the keys)
/// in the onSurface color, a disabled row at 38%.
Map<String, String> _menuStateColors(funi.ColorScheme scheme) => {
  '--funi-menu-hover': colorCss(scheme.onSurface.withValues(alpha: 0.08)),
  '--funi-menu-highlight': colorCss(scheme.onSurface.withValues(alpha: 0.12)),
  '--funi-menu-disabled': colorCss(scheme.onSurface.withValues(alpha: 0.38)),
};

/// The menu of a dropdown, as Flutter's: its rows on a surface under the
/// field (above it when there is more room there), in a popover (the top
/// layer: no parent clips it, nothing covers it). The `<select>` of the
/// field keeps the focus, the value and the label: a press on it opens the
/// menu instead of the list of the browser, its keys move the highlight
/// (the arrows, Home, End, letters), Enter or Space picks, Escape closes;
/// a click elsewhere, a scroll of the page or a resize close it too. Where
/// it is not used ([_ownDropdownMenu]) the list of the browser opens.
mixin _DropdownMenuState<C extends j.StatefulComponent> on j.State<C> {
  /// The control of the field keeping the focus: its `<select>`, or the
  /// `<input>` of an editable DropdownMenu.
  j.GlobalNodeKey<web.HTMLElement> get controlKey;

  /// The id of the `<select>`, the start of the ids of the menu.
  String get fieldId;

  /// The rows of the menu.
  int get rowCount;

  /// Whether the user can pick row [index].
  bool rowEnabled(int index);

  /// The text of row [index], for the letters typed.
  String rowText(int index);

  /// The row of the value of the field, -1 for none.
  int get selectedRow;

  /// Picks row [index], as the `<select>` would.
  void pickRow(int index);

  /// Whether the menu is as wide as the field (a `DropdownMenu`); at least
  /// as wide otherwise (a `DropdownButton`: its widest item).
  bool get menuOfFieldWidth;

  /// The highest the menu may be; the room in the window by default.
  double? get menuMaxHeight => null;

  /// Called before the menu opens: a filtered DropdownMenu shows all its
  /// entries again.
  void willOpenMenu() {}

  final _menuKey = j.GlobalNodeKey<web.HTMLElement>();

  /// Whether the menu is open.
  var menuOpen = false;

  /// The highlighted row, -1 for none.
  var _highlighted = -1;

  /// Where the menu is: null until measured (hidden meanwhile).
  _MenuPlacement? _placement;

  /// The size of the menu before its placement.
  var _naturalWidth = 0.0;
  var _naturalHeight = 0.0;

  StreamSubscription<web.Event>? _menuResize;
  StreamSubscription<web.Event>? _menuScroll;

  /// The letters typed lately, and when.
  var _typed = '';
  var _typedAt = DateTime(0);

  String get _menuId => '$fieldId-menu';

  String _rowId(int index) => '$_menuId-$index';

  /// The attributes of the `<select>` while the menu is open.
  Map<String, String> get menuSelectAttributes => {
    if (menuOpen) ...{
      'aria-expanded': 'true',
      'aria-controls': _menuId,
      if (_highlighted != -1) 'aria-activedescendant': _rowId(_highlighted),
    },
  };

  /// The events of the `<select>` opening and driving the menu.
  Map<String, j.EventCallback> get menuSelectEvents => {
    'mousedown': _selectMouseDown,
    'keydown': _selectKeyDown,
    'blur': (_) => closeMenu(),
  };

  void _selectMouseDown(web.Event event) {
    if (!_ownDropdownMenu || (event as web.MouseEvent).button != 0) {
      return;
    }
    // Not the list of the browser.
    event.preventDefault();
    if (menuOpen) {
      closeMenu();
    } else {
      controlKey.currentNode?.focus(web.FocusOptions(preventScroll: true));
      openMenu();
    }
  }

  void _selectKeyDown(web.Event event) {
    final keyEvent = event as web.KeyboardEvent;
    if (!_ownDropdownMenu || keyEvent.ctrlKey || keyEvent.metaKey) {
      return;
    }
    final key = keyEvent.key;
    if (!menuOpen) {
      // Flutter's: Space, Enter and the arrows open it; a letter, Home or
      // End still pick in the `<select>` itself.
      if (key == ' ' ||
          key == 'Enter' ||
          key == 'ArrowDown' ||
          key == 'ArrowUp' ||
          key == 'F4') {
        event.preventDefault();
        openMenu();
      }
      return;
    }
    switch (key) {
      case 'Tab':
        // The focus moves on.
        closeMenu();
        return;
      case 'Escape':
        // Not a dialog around it.
        event.stopPropagation();
        closeMenu();
      case 'ArrowDown':
        _highlight(_nextEnabled(_highlighted, 1));
      case 'ArrowUp':
        _highlight(_nextEnabled(_highlighted == -1 ? 0 : _highlighted, -1));
      case 'Home':
        _highlight(_nextEnabled(-1, 1));
      case 'End':
        _highlight(_nextEnabled(0, -1));
      case 'Enter' || ' ':
        final index = _highlighted;
        if (index != -1 && rowEnabled(index)) {
          pickRow(index);
        }
        closeMenu();
      default:
        if (key.length == 1) {
          _typeAhead(key);
        }
    }
    event.preventDefault();
  }

  /// The first enabled row after [from] by [step] (round the end), -1 for
  /// none.
  int _nextEnabled(int from, int step) {
    final count = rowCount;
    for (var k = 1; k <= count; k++) {
      final index = (from + step * k) % count;
      if (rowEnabled(index)) {
        return index;
      }
    }
    return -1;
  }

  /// [letter] typed: the next row starting with the letters typed lately
  /// (a second letter within a second goes on with the first).
  void _typeAhead(String letter) {
    final now = DateTime.now();
    if (now.difference(_typedAt) > const Duration(seconds: 1)) {
      _typed = '';
    }
    _typedAt = now;
    _typed += letter.toLowerCase();
    // A new search starts after the highlight, a longer one at it.
    final from = _highlighted == -1
        ? -1
        : _typed.length == 1
        ? _highlighted
        : _highlighted - 1;
    final count = rowCount;
    for (var k = 1; k <= count; k++) {
      final index = (from + k) % count;
      if (rowEnabled(index) &&
          rowText(index).toLowerCase().startsWith(_typed)) {
        _highlight(index);
        return;
      }
    }
  }

  void _highlight(int index) {
    if (index == -1 || index == _highlighted) {
      return;
    }
    setState(() => _highlighted = index);
    context.binding.addPostFrameCallback(_revealHighlighted);
  }

  /// Highlights row [index], none for -1 (a text typed found in none).
  void highlightRow(int index) {
    if (index == _highlighted) {
      return;
    }
    setState(() => _highlighted = index);
    if (index != -1) {
      context.binding.addPostFrameCallback(_revealHighlighted);
    }
  }

  /// The rows changed while the menu is open (filtered by the text typed):
  /// the menu shown again (there is none without a row), measured, placed.
  void menuRowsChanged() {
    if (menuOpen) {
      context.binding.addPostFrameCallback(_remeasureMenu);
    }
  }

  void _remeasureMenu() {
    final menu = _menuKey.currentNode;
    if (!mounted || !menuOpen || menu == null) {
      return;
    }
    if (!menu.matches(':popover-open')) {
      menu.showPopover();
    }
    // All its rows, whatever its max-height.
    _naturalHeight = menu.scrollHeight.toDouble();
    _placeMenu();
  }

  /// Opens the menu, the selected row highlighted.
  void openMenu() {
    if (menuOpen) {
      return;
    }
    willOpenMenu();
    if (rowCount == 0) {
      return;
    }
    final selected = selectedRow;
    setState(() {
      menuOpen = true;
      _placement = null;
      _highlighted = selected != -1 && rowEnabled(selected) ? selected : -1;
    });
    _menuResize = web.EventStreamProviders.resizeEvent
        .forTarget(web.window)
        .listen((_) => closeMenu());
    // Captured: the scroll of any scrollable of the page.
    _menuScroll = web.EventStreamProviders.scrollEvent
        .forTarget(web.document, useCapture: true)
        .listen(_pageScrolled);
    context.binding.addPostFrameCallback(_showMenu);
  }

  /// Closes the menu.
  void closeMenu() {
    _menuResize?.cancel();
    _menuScroll?.cancel();
    _menuResize = null;
    _menuScroll = null;
    if (menuOpen && mounted) {
      setState(() {
        menuOpen = false;
        _placement = null;
        _highlighted = -1;
      });
    }
  }

  void _pageScrolled(web.Event event) {
    final menu = _menuKey.currentNode;
    final target = event.target;
    // Its own rows scrolling.
    if (menu != null && target != null && menu.contains(target as web.Node)) {
      return;
    }
    closeMenu();
  }

  /// The menu in the top layer, measured, then placed.
  void _showMenu() {
    final menu = _menuKey.currentNode;
    if (!mounted || !menuOpen || menu == null) {
      return;
    }
    if (!menu.matches(':popover-open')) {
      menu.showPopover();
    }
    final size = menu.getBoundingClientRect();
    _naturalWidth = size.width;
    _naturalHeight = size.height;
    _placeMenu();
  }

  /// Places the menu under the box of the field (not its helper line), or
  /// above it, 8 from the edges of the window.
  void _placeMenu() {
    final control = controlKey.currentNode;
    if (!mounted || !menuOpen || control == null) {
      return;
    }
    final field = (control.closest('.funi-field-box') ?? control)
        .getBoundingClientRect();
    const margin = 8.0;
    final windowWidth = web.window.innerWidth.toDouble();
    final windowHeight = web.window.innerHeight.toDouble();
    final below = windowHeight - field.bottom - margin;
    final above = field.top - margin;
    final up = _naturalHeight > below && above > below;
    var maxHeight = math.max(0.0, up ? above : below);
    final limit = menuMaxHeight;
    if (limit != null) {
      maxHeight = math.min(maxHeight, limit);
    }
    final height = math.min(_naturalHeight, maxHeight);
    final width = math.min(
      menuOfFieldWidth ? field.width : math.max(field.width, _naturalWidth),
      windowWidth - 2 * margin,
    );
    final left = math.max(
      margin,
      math.min(field.left, windowWidth - margin - width),
    );
    setState(
      () => _placement = (
        left: left,
        top: up ? field.top - height : field.bottom,
        width: width,
        maxHeight: maxHeight,
      ),
    );
    context.binding.addPostFrameCallback(_revealHighlighted);
  }

  /// The highlighted row scrolled into the menu, with the padding of the
  /// menu at its ends.
  void _revealHighlighted() {
    final menu = _menuKey.currentNode;
    final index = _highlighted;
    if (!mounted || menu == null || index == -1) {
      return;
    }
    final row = menu.querySelector('#${_rowId(index)}') as web.HTMLElement?;
    if (row == null) {
      return;
    }
    final top = row.offsetTop - 8;
    final bottom = row.offsetTop + row.offsetHeight + 8;
    if (top < menu.scrollTop) {
      menu.scrollTop = top;
    } else if (bottom > menu.scrollTop + menu.clientHeight) {
      menu.scrollTop = bottom - menu.clientHeight;
    }
  }

  /// The menu (a `role=listbox`, the focus kept in the `<select>`) in
  /// [style] (its surface, shadow and shape, its text, the overlays of its
  /// rows), row [index] showing [row].
  j.Component buildMenu({
    required Map<String, String> style,
    required j.Component Function(int index) row,
    String? label,
  }) {
    final placement = _placement;
    final selected = selectedRow;
    return _element(
      'div',
      key: _menuKey,
      classes: placement == null ? 'funi-menu' : 'funi-menu funi-menu-placed',
      attributes: {
        'id': _menuId,
        'popover': 'manual',
        'role': 'listbox',
        'tabindex': '-1',
        'aria-label': ?label,
      },
      styles: {
        ...style,
        if (placement == null)
          'visibility': 'hidden'
        else ...{
          'left': pxCss(placement.left),
          'top': pxCss(placement.top),
          'width': pxCss(placement.width),
          'max-height': pxCss(placement.maxHeight),
        },
      },
      // The focus stays in the `<select>`.
      events: {'mousedown': (event) => event.preventDefault()},
      children: [
        for (var index = 0; index < rowCount; index++)
          _element(
            'div',
            classes: index == _highlighted
                ? 'funi-menu-item funi-menu-item-highlighted'
                : 'funi-menu-item',
            attributes: {
              'id': _rowId(index),
              'role': 'option',
              'aria-selected': '${index == selected}',
              if (!rowEnabled(index)) 'aria-disabled': 'true',
            },
            events: rowEnabled(index)
                ? {
                    'click': (_) {
                      pickRow(index);
                      closeMenu();
                    },
                  }
                : null,
            children: [row(index)],
          ),
      ],
    );
  }

  @override
  void dispose() {
    _menuResize?.cancel();
    _menuScroll?.cancel();
    super.dispose();
  }
}

/// A Material dropdown field: the selected item (or the hint) in the
/// decoration of a field, its arrow, and over them a transparent native
/// `<select>` (the focus, the value, the keys): a press opens Flutter's
/// menu ([_DropdownMenuState]: the canvas color, elevation 8, the items in
/// the style of the field, 48 high), a phone the list of the browser (its
/// picker).
class _FuniDropdownField extends j.StatefulComponent {
  const _FuniDropdownField(this.field, this.funiContext, {super.key});

  final RawDropdownField field;

  /// The context of the field, for its items and its theme.
  final funi.BuildContext funiContext;

  @override
  j.State<_FuniDropdownField> createState() => _FuniDropdownFieldState();
}

class _FuniDropdownFieldState extends j.State<_FuniDropdownField>
    with _DropdownMenuState<_FuniDropdownField> {
  late final _id = _nextFieldId(context);
  final _selectKey = j.GlobalNodeKey<web.HTMLSelectElement>();

  List<funi.DropdownMenuItem<Object?>> get _items =>
      component.field.items ?? const <funi.DropdownMenuItem<Object?>>[];

  @override
  j.GlobalNodeKey<web.HTMLElement> get controlKey => _selectKey;

  @override
  String get fieldId => _id;

  @override
  int get rowCount => _items.length;

  @override
  bool rowEnabled(int index) => _items[index].enabled;

  @override
  String rowText(int index) => _dropdownItemText(_items[index]);

  @override
  int get selectedRow {
    final items = _items;
    for (var i = 0; i < items.length; i++) {
      if (items[i].value == component.field.value) {
        return i;
      }
    }
    return -1;
  }

  @override
  void pickRow(int index) => _pick(index);

  @override
  bool get menuOfFieldWidth => false;

  /// The value of the `<select>`: the index of the selected item, empty
  /// for none.
  String get _selectValue {
    final index = selectedRow;
    return index == -1 ? '' : '$index';
  }

  @override
  void initState() {
    super.initState();
    if (j.kIsWeb && component.field.autofocus) {
      Timer.run(() => _selectKey.currentNode?.focus());
    }
  }

  @override
  void didUpdateComponent(_FuniDropdownField oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (j.kIsWeb) {
      Timer.run(_sync);
    }
  }

  /// The `<select>` on the item of the field: its options may have come
  /// after its value, and the app may not take the pick of the user.
  void _sync() {
    final node = _selectKey.currentNode;
    if (!mounted || node == null) {
      return;
    }
    final value = _selectValue;
    if (node.value != value) {
      node.value = value;
    }
  }

  void _change(web.Event event) =>
      _pick(int.tryParse((event.target as web.HTMLSelectElement).value));

  /// Picks item [index] (in the `<select>` or the menu): told to the app,
  /// then the `<select>` on the item of the field.
  void _pick(int? index) {
    final field = component.field;
    final items = _items;
    if (index != null && index >= 0 && index < items.length) {
      final item = items[index];
      if (item.enabled) {
        item.onTap?.call();
        field.onChanged?.call(item.value);
      }
    }
    Timer.run(_sync);
  }

  @override
  j.Component build(j.BuildContext context) {
    final field = component.field;
    final funiContext = component.funiContext;
    final theme = funi.Theme.of(funiContext);
    final scheme = theme.colorScheme;
    final dark = scheme.brightness == funi.Brightness.dark;
    final enabled = field.isEnabled;
    final decoration = field.decoration.applyDefaults(
      theme.inputDecorationTheme,
    );
    final error = decoration.errorText != null;
    final resolved = _resolveFieldDecoration(
      theme,
      decoration,
      enabled: enabled,
      error: error,
    );
    final items = field.items ?? const <funi.DropdownMenuItem<Object?>>[];
    final selectValue = _selectValue;
    final selected = field.selectedItem;
    final shown = selected?.child ?? field.effectiveHint;

    // Flutter's DropdownButton: the theme's titleMedium; a hint in the hint
    // color of the theme, the item of a disabled field in its disabled
    // color (black or white, at 60% and 38%).
    final style = field.style ?? theme.textTheme.titleMedium;
    final textStyle = style.copyWith(
      color: selected == null
          ? (dark ? const funi.Color(0x99FFFFFF) : const funi.Color(0x99000000))
          : enabled
          ? style.color ?? scheme.onSurface
          : _disabledColor(scheme),
    );
    // Its dense button: the line of the text, at least its icon.
    final rowHeight = math.max(
      (style.fontSize ?? 16) * (style.height ?? 1),
      math.max(field.iconSize, 24.0),
    );
    final iconColor = enabled
        ? field.iconEnabledColor ??
              (dark
                  ? const funi.Color(0xB3FFFFFF)
                  : const funi.Color(0xFF616161))
        : field.iconDisabledColor ??
              (dark
                  ? const funi.Color(0x1AFFFFFF)
                  : const funi.Color(0xFFBDBDBD));

    return _decoratedField(
      funiContext: funiContext,
      decoration: decoration,
      rest: resolved.rest,
      hover: resolved.hover,
      focus: resolved.focus,
      id: _id,
      input: _element(
        'div',
        classes: 'funi-dropdown-value',
        styles: {...textStyleCss(textStyle), 'height': pxCss(rowHeight)},
        // The `<select>` says the value.
        attributes: const {'aria-hidden': 'true'},
        children: [if (shown != null) _toJaspr(shown, funiContext)],
      ),
      inputHeight: rowHeight,
      hasValue: shown != null,
      enabled: enabled,
      error: error,
      trailingWidth: field.iconSize,
      trailing: _element(
        'span',
        classes: 'funi-dropdown-icon',
        styles: {
          '--funi-icon-color': colorCss(iconColor),
          '--funi-icon-size': pxCss(field.iconSize),
        },
        children: [
          _toJaspr(
            field.icon ?? const funi.Icon(funi.Icons.arrow_drop_down),
            funiContext,
          ),
        ],
      ),
      overlay: _element(
        'select',
        key: _selectKey,
        classes: 'funi-dropdown-select',
        attributes: {
          'id': _id,
          // A property in the browser; the options say it in the html.
          'value': selectValue,
          if (field.autofocus) 'autofocus': '',
          if (!enabled) 'disabled': '',
          if (error) 'aria-invalid': 'true',
          if (decoration.errorText != null || decoration.helperText != null)
            'aria-describedby': '$_id-support',
          ...menuSelectAttributes,
        },
        events: enabled ? {'change': _change, ...menuSelectEvents} : null,
        children: [
          // No item selected: an option the list does not show.
          _element(
            'option',
            attributes: {
              'value': '',
              'hidden': '',
              'disabled': '',
              if (selectValue.isEmpty) 'selected': '',
            },
          ),
          for (final (index, item) in items.indexed)
            _element(
              'option',
              attributes: {
                'value': '$index',
                if (!item.enabled) 'disabled': '',
                if ('$index' == selectValue) 'selected': '',
              },
              children: [j.Component.text(_dropdownItemText(item))],
            ),
        ],
      ),
      // Flutter's DropdownButton menu: the canvas, elevation 8, a 2 radius,
      // the items in the style of the field, 16 on their sides.
      menu: menuOpen
          ? buildMenu(
              label: decoration.labelText,
              style: {
                ...textStyleCss(
                  style.copyWith(color: style.color ?? scheme.onSurface),
                ),
                'background-color': colorCss(theme.canvasColor),
                'box-shadow': elevationCss(8),
                'border-radius': '2px',
                '--funi-menu-item-padding': '16px',
                ..._menuStateColors(scheme),
              },
              row: (index) => _element(
                'span',
                classes: 'funi-menu-label',
                children: [_toJaspr(items[index].child, funiContext)],
              ),
            )
          : null,
      extraClasses: 'funi-dropdown',
    );
  }
}

/// A Material 3 dropdown menu (Flutter's `DropdownMenu`): the label of the
/// picked entry in an outlined field, the arrow of its button (a 48 box in
/// a 4 padding, an up arrow while open), and over them a transparent native
/// `<select>` of the entries (the focus, the value, the keys): a press
/// opens Material 3's menu ([_DropdownMenuState]: surfaceContainer,
/// elevation 3, a 4 radius, the rows in labelLarge with their icons), a
/// phone the list of the browser. Sized as Flutter's: the widest entry
/// of its menu (labelLarge, 16 before, 12 after, 64 at least) or label,
/// the arrow, the start (16, 40 with a leading icon), 112 at least; hidden
/// rows of the entries say it to the browser.
class _FuniDropdownMenu extends j.StatefulComponent {
  const _FuniDropdownMenu(this.menu, this.funiContext, {super.key});

  final RawDropdownMenu menu;

  /// The context of the menu, for its widgets and its theme.
  final funi.BuildContext funiContext;

  @override
  j.State<_FuniDropdownMenu> createState() => _FuniDropdownMenuState();
}

class _FuniDropdownMenuState extends j.State<_FuniDropdownMenu>
    with _DropdownMenuState<_FuniDropdownMenu> {
  late final _id = _nextFieldId(context);
  final _selectKey = j.GlobalNodeKey<web.HTMLSelectElement>();
  final _inputKey = j.GlobalNodeKey<web.HTMLInputElement>();

  /// Whether the text of the field is typed (Flutter's `requestFocusOnTap`,
  /// true on a desktop): an `<input>`, where funi shows its own menu (a
  /// fine pointer, popovers); a `<select>` otherwise.
  bool get _editable {
    final menu = component.menu;
    return !menu.selectOnly &&
        (menu.requestFocusOnTap ?? true) &&
        _ownDropdownMenu;
  }

  @override
  j.GlobalNodeKey<web.HTMLElement> get controlKey {
    if (_editable) {
      return _inputKey;
    }
    return _selectKey;
  }

  @override
  String get fieldId => _id;

  /// The text filtering the menu (typed, with
  /// [RawDropdownMenu.enableFilter]), null for all its entries.
  String? _filter;
  List<int>? _rowsCache;

  /// The entries in the menu, by their index: those whose label contains
  /// [_filter] (case ignored).
  List<int> get _rows => _rowsCache ??= _filtered();

  List<int> _filtered() {
    final entries = component.menu.entries;
    final filter = _filter?.toLowerCase();
    return [
      for (var i = 0; i < entries.length; i++)
        if (filter == null || entries[i].label.toLowerCase().contains(filter))
          i,
    ];
  }

  @override
  int get rowCount => _rows.length;

  @override
  bool rowEnabled(int index) => component.menu.entries[_rows[index]].enabled;

  @override
  String rowText(int index) => component.menu.entries[_rows[index]].label;

  @override
  int get selectedRow => _rows.indexOf(component.menu.indexOfLabel(_fieldText));

  @override
  void pickRow(int index) => _pick(_rows[index]);

  @override
  void willOpenMenu() {
    _filter = null;
    _rowsCache = null;
  }

  @override
  bool get menuOfFieldWidth => true;

  @override
  double? get menuMaxHeight => component.menu.menuHeight;

  /// The text of the field without a controller.
  var _text = '';
  funi.TextEditingController? _controller;

  String get _fieldText => component.menu.controller?.text ?? _text;

  /// Shows [text] in the field: in the controller, if any.
  void _show(String text) {
    final controller = component.menu.controller;
    if (controller != null) {
      controller.text = text;
    } else {
      _text = text;
    }
  }

  @override
  void initState() {
    super.initState();
    final menu = component.menu;
    final index = menu.initialIndex;
    if (index != -1) {
      _show(menu.entries[index].label);
    }
    _attach(menu.controller);
  }

  void _attach(funi.TextEditingController? controller) {
    _controller?.removeListener(_controllerChanged);
    _controller = controller;
    controller?.addListener(_controllerChanged);
  }

  void _controllerChanged() {
    if (mounted) {
      setState(() {});
      if (j.kIsWeb) {
        Timer.run(_sync);
      }
    }
  }

  @override
  void didUpdateComponent(_FuniDropdownMenu oldComponent) {
    super.didUpdateComponent(oldComponent);
    // Its entries may have changed.
    _rowsCache = null;
    final menu = component.menu;
    if (menu.controller != oldComponent.menu.controller) {
      _attach(menu.controller);
    }
    if (menu.initialSelection != oldComponent.menu.initialSelection) {
      final index = menu.initialIndex;
      if (index != -1) {
        _show(menu.entries[index].label);
      }
    }
    if (j.kIsWeb) {
      Timer.run(_sync);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_controllerChanged);
    super.dispose();
  }

  /// The value of the `<select>`: the index of the entry of the text of
  /// the field, empty for none.
  String get _selectValue {
    final index = component.menu.indexOfLabel(_fieldText);
    return index == -1 ? '' : '$index';
  }

  /// The `<input>` on the text of the field (changed by the app), the
  /// `<select>` on its entry (the browser keeps the pick of the user, the
  /// text may say otherwise).
  void _sync() {
    if (!mounted) {
      return;
    }
    final input = _inputKey.currentNode;
    if (input != null) {
      final text = _fieldText;
      if (input.value != text) {
        input.value = text;
      }
      return;
    }
    final node = _selectKey.currentNode;
    if (node == null) {
      return;
    }
    final value = _selectValue;
    if (node.value != value) {
      node.value = value;
    }
  }

  void _change(web.Event event) =>
      _pick(int.tryParse((event.target as web.HTMLSelectElement).value));

  /// Picks entry [index] (in the `<select>` or the menu): its label in the
  /// field, told to the app.
  void _pick(int? index) {
    final menu = component.menu;
    if (index != null && index >= 0 && index < menu.entries.length) {
      final entry = menu.entries[index];
      if (entry.enabled) {
        setState(() {
          _show(entry.label);
          // All the entries again (Flutter's).
          _filter = null;
          _rowsCache = null;
        });
        menu.onSelected?.call(entry.value);
      }
    }
    Timer.run(_sync);
  }

  /// Text typed in the field (Flutter's `onChanged`): the menu opened, its
  /// entries filtered ([RawDropdownMenu.enableFilter]), the first one
  /// containing the text highlighted ([RawDropdownMenu.enableSearch]).
  void _textTyped(web.Event event) {
    final input = event.target as web.HTMLInputElement;
    final text = input.value;
    final controller = component.menu.controller;
    if (controller != null) {
      controller.value = funi.TextEditingValue(
        text: text,
        selection: funi.TextSelection(
          baseOffset: input.selectionStart ?? text.length,
          extentOffset: input.selectionEnd ?? text.length,
        ),
      );
    } else {
      _text = text;
    }
    openMenu();
    final row = _highlighted;
    final highlighted = row == -1 || row >= rowCount ? -1 : _rows[row];
    setState(() {
      if (component.menu.enableFilter) {
        _filter = text;
        _rowsCache = null;
      }
    });
    highlightRow(_searchRow(text, highlighted));
    menuRowsChanged();
  }

  /// The row to highlight for [text] typed: none without
  /// [RawDropdownMenu.enableSearch] or without text; the entry highlighted
  /// ([entry], its index) while it contains the text, else the first one
  /// containing it (Flutter's search; not a disabled one).
  int _searchRow(String text, int entry) {
    final search = text.toLowerCase();
    if (!component.menu.enableSearch || search.isEmpty) {
      return -1;
    }
    final kept = _rows.indexOf(entry);
    if (kept != -1 && rowText(kept).toLowerCase().contains(search)) {
      return kept;
    }
    for (var i = 0; i < rowCount; i++) {
      if (rowEnabled(i) && rowText(i).toLowerCase().contains(search)) {
        return i;
      }
    }
    return -1;
  }

  /// The keys of the text, Flutter's: the arrows open the menu then move
  /// in it (the label of the row in the field, the rows kept), Enter picks
  /// the highlighted entry (none: null told, the text kept), Escape
  /// closes. The others edit the text.
  void _inputKeyDown(web.Event event) {
    final keyEvent = event as web.KeyboardEvent;
    if (keyEvent.isComposing || keyEvent.ctrlKey || keyEvent.metaKey) {
      return;
    }
    switch (keyEvent.key) {
      case 'ArrowDown' || 'ArrowUp':
        event.preventDefault();
        if (!menuOpen) {
          openMenu();
          return;
        }
        final row = _highlighted;
        final index = keyEvent.key == 'ArrowDown'
            ? _nextEnabled(row, 1)
            : _nextEnabled(row == -1 ? 0 : row, -1);
        if (index != -1) {
          highlightRow(index);
          setState(() => _show(rowText(index)));
          Timer.run(_sync);
        }
      case 'Enter':
        if (!menuOpen) {
          return;
        }
        event.preventDefault();
        final index = _highlighted;
        if (index != -1 && index < rowCount && rowEnabled(index)) {
          pickRow(index);
        } else {
          component.menu.onSelected?.call(null);
        }
        closeMenu();
      case 'Escape':
        if (!menuOpen) {
          return;
        }
        // Not a dialog around it.
        event.preventDefault();
        event.stopPropagation();
        closeMenu();
      case 'Tab':
        closeMenu();
    }
  }

  /// A press on the field (Flutter's tap): the menu opened or closed, the
  /// focus in the text (the caret where the press is, in the text).
  void _boxMouseDown(web.Event event) {
    final mouse = event as web.MouseEvent;
    final input = _inputKey.currentNode;
    final target = event.target;
    if (mouse.button != 0 || input == null || !target.isA<web.Element>()) {
      return;
    }
    final element = target as web.Element;
    // The rows of the menu (a popover in the box), a button of an icon:
    // their own.
    final menuNode = _menuKey.currentNode;
    if ((menuNode != null && menuNode.contains(element)) ||
        element.closest('button, a, [role=button]') != null) {
      return;
    }
    if (element != input) {
      event.preventDefault();
      input.focus(web.FocusOptions(preventScroll: true));
    }
    // A double press selects a word.
    if (mouse.detail > 1) {
      return;
    }
    if (menuOpen) {
      closeMenu();
    } else {
      openMenu();
    }
  }

  /// The text of an editable field: an `<input>` (Flutter's TextField),
  /// the combobox of the menu, in [style], [height] high.
  j.Component _textInput({
    required funi.TextStyle style,
    required double height,
    required bool enabled,
    required bool error,
  }) {
    final menu = component.menu;
    return _element(
      'input',
      key: _inputKey,
      classes: 'funi-field-input funi-dropdown-input',
      styles: {
        ...textStyleCss(style),
        'height': pxCss(height),
        'line-height': pxCss(height),
      },
      attributes: {
        'id': _id,
        'type': 'text',
        'value': _fieldText,
        'role': 'combobox',
        'aria-autocomplete': menu.enableFilter ? 'list' : 'none',
        'aria-expanded': 'false',
        'autocomplete': 'off',
        'autocorrect': 'off',
        'autocapitalize': 'off',
        'spellcheck': 'false',
        'placeholder': ?menu.hintText,
        if (!enabled) 'disabled': '',
        if (error) 'aria-invalid': 'true',
        if (menu.errorText != null || menu.helperText != null)
          'aria-describedby': '$_id-support',
        ...menuSelectAttributes,
      },
      events: enabled
          ? {
              'input': _textTyped,
              'keydown': _inputKeyDown,
              'blur': (_) => closeMenu(),
            }
          : null,
    );
  }

  @override
  j.Component build(j.BuildContext context) {
    final menu = component.menu;
    final funiContext = component.funiContext;
    final theme = funi.Theme.of(funiContext);
    final scheme = theme.colorScheme;
    final enabled = menu.enabled;
    final error = menu.errorText != null;
    final label = menu.label;
    final labelText = label is funi.Text
        ? label.data ?? label.textSpan?.toPlainText()
        : null;
    final disabledColor = scheme.onSurface.withValues(alpha: 0.38);
    final arrowColor =
        theme.iconButtonTheme.style?.foregroundColor?.resolve({
          if (!enabled) funi.WidgetState.disabled,
        }) ??
        (enabled ? scheme.onSurfaceVariant : disabledColor);
    final decoration =
        funi.InputDecoration(
          labelText: labelText,
          helperText: menu.helperText,
          errorText: menu.errorText,
          prefixIcon: menu.leadingIcon,
          suffixIcon: menu.showTrailingIcon
              ? funi.Padding(
                  padding: const funi.EdgeInsets.all(4),
                  child: funi.SizedBox(
                    width: 48,
                    height: 48,
                    child: funi.Center(
                      child: menuOpen
                          ? menu.selectedTrailingIcon ??
                                const funi.Icon(funi.Icons.arrow_drop_up)
                          : menu.trailingIcon ??
                                const funi.Icon(funi.Icons.arrow_drop_down),
                    ),
                  ),
                )
              : null,
          suffixIconColor: arrowColor,
        ).applyDefaults(
          menu.inputDecorationTheme ??
              const funi.InputDecorationThemeData(
                border: funi.OutlineInputBorder(),
              ),
        );
    final resolved = _resolveFieldDecoration(
      theme,
      decoration,
      enabled: enabled,
      error: error,
      style: menu.textStyle,
    );
    final baseStyle = menu.textStyle ?? theme.textTheme.bodyLarge;
    final textStyle = baseStyle.copyWith(
      color: enabled ? baseStyle.color ?? scheme.onSurface : disabledColor,
    );
    // Its line in whole pixels, as the text field of Flutter's menu.
    final inputHeight = ((textStyle.fontSize ?? 16) * (textStyle.height ?? 1.2))
        .roundToDouble();
    final text = _fieldText;
    final hint = menu.hintText;
    final selectValue = _selectValue;
    final editable = _editable;

    // The width of Flutter: its widest row, the arrow and the start after.
    final fit = menu.width == null && menu.expandedInsets == null;
    final extras =
        (menu.showTrailingIcon ? 56.0 : 0.0) +
        (menu.leadingIcon != null ? 40.0 : 16.0);
    final entryStyle = _colorless(textStyleCss(theme.textTheme.labelLarge));
    final sizer = fit
        ? _element(
            'div',
            classes: 'funi-dropdown-menu-sizer',
            attributes: const {'aria-hidden': 'true'},
            children: [
              for (final entry in menu.entries)
                _element(
                  'div',
                  styles: {'padding-right': pxCss(extras)},
                  children: [
                    _element(
                      'span',
                      classes: 'funi-dropdown-menu-entry',
                      styles: {
                        ...entryStyle,
                        'padding-left': pxCss(
                          entry.leadingIcon == null ? 16 : 52,
                        ),
                        'padding-right': pxCss(
                          entry.trailingIcon == null ? 12 : 48,
                        ),
                      },
                      children: [j.Component.text(entry.label)],
                    ),
                  ],
                ),
              if (labelText != null)
                _element(
                  'div',
                  styles: {'padding-right': pxCss(extras)},
                  children: [
                    _element(
                      'span',
                      styles: {
                        ..._colorless(textStyleCss(textStyle)),
                        'padding': '0 4px',
                      },
                      children: [j.Component.text(labelText)],
                    ),
                  ],
                ),
            ],
          )
        : null;

    final insets = menu.expandedInsets;
    return _element(
      'div',
      classes: [
        'funi-dropdown-menu',
        if (fit) 'funi-dropdown-menu-fit' else 'funi-dropdown-menu-sized',
        if (insets != null) 'funi-dropdown-menu-expanded',
      ].join(' '),
      styles: {
        if (menu.width case final width?) 'width': pxCss(width),
        if (insets != null)
          'padding': '0 ${pxCss(insets.right)} 0 ${pxCss(insets.left)}',
      },
      children: [
        _decoratedField(
          funiContext: funiContext,
          decoration: decoration,
          rest: resolved.rest,
          hover: resolved.hover,
          focus: resolved.focus,
          id: _id,
          input: editable
              ? _textInput(
                  style: textStyle,
                  height: inputHeight,
                  enabled: enabled,
                  error: error,
                )
              : _element(
                  'div',
                  classes: 'funi-dropdown-value',
                  styles: {
                    ...textStyleCss(textStyle),
                    'height': pxCss(inputHeight),
                  },
                  // The `<select>` says the value.
                  attributes: const {'aria-hidden': 'true'},
                  children: [
                    if (text.isNotEmpty)
                      _element(
                        'span',
                        classes: 'funi-dropdown-text',
                        children: [j.Component.text(text)],
                      )
                    else if (hint != null)
                      _element(
                        'span',
                        classes: 'funi-dropdown-text funi-field-hint',
                        styles: _colorless(
                          textStyleCss(resolved.rest.hintStyle),
                        ),
                        children: [j.Component.text(hint)],
                      ),
                  ],
                ),
          inputHeight: inputHeight,
          hasValue: text.isNotEmpty,
          enabled: enabled,
          error: error,
          suffixIconWidth: 56,
          overlay: editable
              ? null
              : _element(
                  'select',
                  key: _selectKey,
                  classes: 'funi-dropdown-select',
                  attributes: {
                    'id': _id,
                    // A property in the browser; the options say it in the html.
                    'value': selectValue,
                    if (!enabled) 'disabled': '',
                    if (error) 'aria-invalid': 'true',
                    if (menu.errorText != null || menu.helperText != null)
                      'aria-describedby': '$_id-support',
                    ...menuSelectAttributes,
                  },
                  events: enabled
                      ? {'change': _change, ...menuSelectEvents}
                      : null,
                  children: [
                    // No entry picked: an option the list does not show.
                    _element(
                      'option',
                      attributes: {
                        'value': '',
                        'hidden': '',
                        'disabled': '',
                        if (selectValue.isEmpty) 'selected': '',
                      },
                    ),
                    for (final (index, entry) in menu.entries.indexed)
                      _element(
                        'option',
                        attributes: {
                          'value': '$index',
                          if (!entry.enabled) 'disabled': '',
                          if ('$index' == selectValue) 'selected': '',
                        },
                        children: [j.Component.text(entry.label)],
                      ),
                  ],
                ),
          // Material 3's menu: surfaceContainer, elevation 3, a 4 radius,
          // its rows in labelLarge, 12 on their sides, the icons in
          // onSurfaceVariant.
          // None while the text typed is in no entry.
          menu: menuOpen && rowCount > 0
              ? buildMenu(
                  label: labelText,
                  style: {
                    ..._colorless(textStyleCss(theme.textTheme.labelLarge)),
                    'color': colorCss(scheme.onSurface),
                    'background-color': colorCss(scheme.surfaceContainer),
                    'box-shadow': elevationCss(3),
                    'border-radius': '4px',
                    '--funi-icon-color': colorCss(scheme.onSurfaceVariant),
                    ..._menuStateColors(scheme),
                  },
                  row: (index) {
                    final entry = menu.entries[_rows[index]];
                    final labelWidget = entry.labelWidget;
                    return j.Component.fragment([
                      if (entry.leadingIcon case final icon?)
                        _element(
                          'span',
                          classes: 'funi-menu-icon',
                          children: [_toJaspr(icon, funiContext)],
                        ),
                      _element(
                        'span',
                        classes: 'funi-menu-label',
                        children: [
                          if (labelWidget != null)
                            _toJaspr(labelWidget, funiContext)
                          else
                            j.Component.text(entry.label),
                        ],
                      ),
                      if (entry.trailingIcon case final icon?)
                        _element(
                          'span',
                          classes: 'funi-menu-icon',
                          children: [_toJaspr(icon, funiContext)],
                        ),
                    ]);
                  },
                )
              : null,
          extraClasses: editable
              ? 'funi-dropdown funi-dropdown-editable'
              : 'funi-dropdown',
          boxEvents: editable && enabled ? {'mousedown': _boxMouseDown} : null,
          sizer: sizer,
        ),
      ],
    );
  }
}

/// The events of a `role=button` element: a click, Enter and Space.
Map<String, j.EventCallback> _buttonEvents(funi.VoidCallback onTap) => {
  ...d.events(onClick: onTap),
  'keydown': (event) {
    final key = (event as web.KeyboardEvent).key;
    if (key == 'Enter' || key == ' ') {
      event.preventDefault();
      onTap();
    }
  },
};

j.Component _inkWell(
  funi.InkWell inkWell,
  j.Key? key,
  funi.BuildContext context,
) {
  final onTap = inkWell.onTap;
  final borderRadius = inkWell.borderRadius;
  final styles = {
    if (borderRadius != null) 'border-radius': borderRadiusCss(borderRadius),
  };
  j.Component build(j.Key? key, Map<String, j.EventCallback> focus) =>
      onTap == null
      ? _box(inkWell.child, context, key: key, styles: styles)
      : _box(
          inkWell.child,
          context,
          key: key,
          classes: 'funi-box funi-ink',
          styles: styles,
          attributes: {'role': 'button', 'tabindex': '0'},
          events: {..._buttonEvents(onTap), ...focus},
        );
  final node = inkWell.focusNode;
  return node == null
      ? build(key, const {})
      : _FuniFocusable(
          key: key,
          node: node,
          builder: (focus) => build(null, focus),
        );
}

/// A span of a rich text: a `span` when it has a style, a `role=link` span
/// around its text when it has a tap recognizer.
j.Component _inlineSpan(funi.InlineSpan span) {
  switch (span) {
    case funi.TextSpan():
      final text = span.text;
      final children = <j.Component>[
        if (text != null) _recognizedText(text, span.recognizer),
        for (final child in span.children ?? const <funi.InlineSpan>[])
          _inlineSpan(child),
      ];
      final styles = textStyleCss(span.style, lineHeight: false);
      if (styles.isEmpty) {
        return children.length == 1
            ? children.single
            : j.Component.fragment(children);
      }
      return _element('span', styles: styles, children: children);
  }
}

/// The text of a span, a link when [recognizer] taps: the tap does not
/// reach an ink well around the text (in Flutter, the innermost recognizer
/// wins).
j.Component _recognizedText(String text, funi.GestureRecognizer? recognizer) {
  switch (recognizer) {
    case null:
      return j.Component.text(text);
    case funi.TapGestureRecognizer():
      if (recognizer.onTap == null) {
        return j.Component.text(text);
      }
      return _element(
        'span',
        classes: 'funi-link',
        attributes: {'role': 'link', 'tabindex': '0'},
        events: {
          'click': (event) {
            // No dom event on the VM (jaspr_test).
            if (j.kIsWeb) {
              event.stopPropagation();
            }
            recognizer.onTap?.call();
          },
          'keydown': (event) {
            if ((event as web.KeyboardEvent).key == 'Enter') {
              event.preventDefault();
              event.stopPropagation();
              recognizer.onTap?.call();
            }
          },
        },
        children: [j.Component.text(text)],
      );
  }
}

/// Flutter's `ThemeData.disabledColor`: black or white at 38%.
funi.Color _disabledColor(funi.ColorScheme scheme) =>
    scheme.brightness == funi.Brightness.dark
    ? const funi.Color(0x62FFFFFF)
    : const funi.Color(0x61000000);

/// A Material 3 list tile: Flutter's sizes and colors (`ListTile` and its
/// `_ListTileDefaultsM3`), the title and subtitle in a column vertically
/// centered (the top of a three line tile).
///
/// [control] is that of a tile with a control (a checkbox, a switch, a
/// radio), before the title when [controlLeading], after otherwise: the
/// tile then has its [role], says its state ([checked]), and Tab stops on
/// it when [tabStop].
/// Where Flutter puts the title and the subtitle of a list tile
/// (`_RenderListTile`), below its [verticalPadding]: the baseline of the
/// title on a line of the tile (32 from its top, 28 when [dense], 28 and
/// 22 with three lines), the baseline of the subtitle 20 below; moved
/// apart by the same distance where they would overlap, both at the top
/// (a top and a gap of 0) where the title would be in the padding.
///
/// Returns the space above the title (`top`) and between the title and
/// the subtitle (`gap`) of a title and a subtitle of one line (two for a
/// subtitle of three lines). The css takes them while the texts fit in the
/// tile; Flutter puts both at the top when they do not, so do its spacers
/// (`funi-list-tile-placed`). Null without a size or a height in a style:
/// the texts at the top or in the middle then, as before.
({double top, double gap})? _tileTextPlacement(
  funi.TextStyle title,
  funi.TextStyle subtitle, {
  required bool dense,
  required bool threeLine,
  required double verticalPadding,
}) {
  final titleSize = title.fontSize;
  final titleHeight = title.height;
  final subtitleSize = subtitle.fontSize;
  final subtitleHeight = subtitle.height;
  if (titleSize == null ||
      titleHeight == null ||
      subtitleSize == null ||
      subtitleHeight == null) {
    return null;
  }
  // A line in whole pixels, as Flutter's (see the funi-text css).
  final titleLine = (titleSize * titleHeight).roundToDouble();
  final subtitleLine = (subtitleSize * subtitleHeight).roundToDouble();
  // Its baseline: the space around the glyphs split evenly (the Material
  // 3 styles), the baseline (ascent - descent) / 2 below the middle: 0.35
  // of the size for Poppins, 0.34 for Roboto. css does not tell, an
  // estimate: within a tenth of a pixel for these.
  double baseline(double line, double size) => line / 2 + 0.35 * size;
  final titleY =
      (threeLine ? (dense ? 22.0 : 28.0) : (dense ? 28.0 : 32.0)) -
      baseline(titleLine, titleSize);
  final subtitleY =
      (threeLine ? (dense ? 42.0 : 48.0) : (dense ? 48.0 : 52.0)) -
      baseline(subtitleLine, subtitleSize);
  final overlap = titleY + titleLine - subtitleY;
  final top = titleY - math.max(overlap, 0) / 2;
  if (top < verticalPadding) {
    return (top: 0, gap: 0);
  }
  return (top: top - verticalPadding, gap: math.max(-overlap, 0));
}

j.Component _listTile(
  funi.ListTile tile,
  j.Key? key,
  funi.BuildContext context, {
  j.Component? control,
  bool controlLeading = false,
  String role = 'button',
  String? checked,
  bool tabStop = true,
}) {
  final theme = funi.Theme.of(context);
  final scheme = theme.colorScheme;
  final textTheme = theme.textTheme;
  final tileTheme = theme.listTileTheme;
  final enabled = tile.enabled;
  final selected = tile.selected;
  final dense = tile.dense ?? false;
  final threeLine = tile.isThreeLine ?? false;
  final leading = control != null && controlLeading
      ? control
      : _toJasprOrNull(tile.leading, context);
  final subtitle = tile.subtitle;
  final trailing = control != null && !controlLeading
      ? control
      : _toJasprOrNull(tile.trailing, context);
  final onTap = tile.onTap;

  // Flutter's resolution: the tile's colors, then the Material defaults.
  funi.Color? resolve(
    funi.Color? selectedColor,
    funi.Color? enabledColor, [
    funi.Color? disabledColor,
  ]) => !enabled ? disabledColor : (selected ? selectedColor : enabledColor);
  final disabledColor = _disabledColor(scheme);
  final textColor =
      resolve(tile.selectedColor, tile.textColor) ??
      resolve(tileTheme.selectedColor, tileTheme.textColor) ??
      resolve(scheme.primary, null, disabledColor);
  final iconColor =
      resolve(tile.selectedColor, tile.iconColor) ??
      resolve(tileTheme.selectedColor, tileTheme.iconColor) ??
      resolve(scheme.primary, scheme.onSurfaceVariant, disabledColor)!;
  final titleStyle =
      (tileTheme.titleTextStyle ??
              textTheme.bodyLarge.copyWith(color: scheme.onSurface))
          .copyWith(color: textColor, fontSize: dense ? 13 : null);
  final subtitleStyle =
      (tileTheme.subtitleTextStyle ??
              textTheme.bodyMedium.copyWith(color: scheme.onSurfaceVariant))
          .copyWith(color: textColor, fontSize: dense ? 12 : null);
  final sideStyle = textTheme.labelSmall.copyWith(
    color: textColor ?? scheme.onSurfaceVariant,
  );

  final contentPadding =
      tile.contentPadding ??
      tileTheme.contentPadding ??
      const funi.EdgeInsets.only(left: 16, right: 24);
  final verticalPadding =
      tile.minVerticalPadding ?? tileTheme.minVerticalPadding ?? 8;
  final gap = tile.horizontalTitleGap ?? 16;
  final placement = subtitle == null
      ? null
      : _tileTextPlacement(
          titleStyle,
          subtitleStyle,
          dense: dense,
          threeLine: threeLine,
          verticalPadding: verticalPadding,
        );
  final height =
      tile.minTileHeight ??
      (threeLine
          ? (dense ? 76.0 : 88.0)
          : (subtitle != null ? (dense ? 64.0 : 72.0) : (dense ? 48.0 : 56.0)));
  final background = selected
      ? tile.selectedTileColor ?? tileTheme.selectedTileColor
      : tile.tileColor ?? tileTheme.tileColor;
  final shape = tile.shape;
  final tappable = enabled && onTap != null;
  return _element(
    'div',
    key: key,
    classes: [
      'funi-list-tile',
      if (threeLine) 'funi-list-tile-three',
      if (tappable) 'funi-ink',
    ].join(' '),
    styles: {
      'min-height': pxCss(height + contentPadding.top + contentPadding.bottom),
      'padding': edgeInsetsCss(
        funi.EdgeInsets.fromLTRB(
          contentPadding.left,
          contentPadding.top + verticalPadding,
          contentPadding.right,
          contentPadding.bottom + verticalPadding,
        ),
      ),
      if (background != null) 'background-color': colorCss(background),
      if (shape != null) ...shapeCss(shape),
      '--funi-icon-color': colorCss(iconColor),
    },
    attributes: {
      if (onTap != null || checked != null) 'role': role,
      'aria-checked': ?checked,
      if (tappable) 'tabindex': tabStop ? '0' : '-1',
      if ((onTap != null || checked != null) && !tappable)
        'aria-disabled': 'true',
    },
    events: tappable ? _buttonEvents(onTap) : null,
    children: [
      if (leading != null)
        _element(
          'div',
          classes: 'funi-list-tile-leading',
          styles: {
            ...textStyleCss(sideStyle),
            'min-width': pxCss(tile.minLeadingWidth ?? 24),
            'margin-right': pxCss(gap),
          },
          children: [leading],
        ),
      _element(
        'div',
        classes: placement == null
            ? 'funi-list-tile-text'
            : 'funi-list-tile-text funi-list-tile-placed',
        styles: placement == null
            ? null
            : {
                '--funi-tile-top': pxCss(placement.top),
                '--funi-tile-gap': pxCss(placement.gap),
              },
        children: [
          _element(
            'div',
            classes: 'funi-list-tile-title',
            styles: textStyleCss(titleStyle),
            children: [_toJasprOrNull(tile.title, context)],
          ),
          if (placement != null && placement.gap > 0)
            _element('div', classes: 'funi-list-tile-gap'),
          if (subtitle != null)
            _element(
              'div',
              classes: 'funi-list-tile-subtitle',
              styles: textStyleCss(subtitleStyle),
              children: [_toJaspr(subtitle, context)],
            ),
        ],
      ),
      if (trailing != null)
        _element(
          'div',
          classes: 'funi-list-tile-trailing',
          styles: {
            ...textStyleCss(sideStyle),
            'min-width': '32px',
            'padding-left': pxCss(gap),
          },
          children: [trailing],
        ),
    ],
  );
}

j.Component _card(funi.Card card, j.Key? key, funi.BuildContext context) {
  final theme = funi.Theme.of(context);
  final scheme = theme.colorScheme;
  final cardTheme = theme.cardTheme;
  final shape =
      card.shape ??
      cardTheme.shape ??
      funi.RoundedRectangleBorder(borderRadius: funi.BorderRadius.circular(12));
  return _box(
    card.child,
    context,
    key: key,
    styles: {
      ..._materialTextCss(context),
      'margin': edgeInsetsCss(
        card.margin ?? cardTheme.margin ?? const funi.EdgeInsets.all(4),
      ),
      'background-color': colorCss(
        card.color ?? cardTheme.color ?? scheme.surfaceContainerLow,
      ),
      ...shapeCss(shape),
      'box-shadow': elevationCss(card.elevation ?? cardTheme.elevation ?? 1),
    },
  );
}

j.Component _appBar(funi.AppBar appBar, j.Key? key, funi.BuildContext context) {
  final theme = funi.Theme.of(context);
  final scheme = theme.colorScheme;
  final appBarTheme = theme.appBarTheme;
  final actions = appBar.actions;
  final leading = appBar.leading;
  final toolbarHeight = appBar.toolbarHeight ?? appBarTheme.toolbarHeight;
  final centerTitle = appBar.centerTitle ?? appBarTheme.centerTitle ?? false;
  return _element(
    'header',
    key: key,
    classes: leading == null
        ? 'funi-app-bar'
        : 'funi-app-bar funi-app-bar-with-leading',
    styles: {
      'background-color': colorCss(
        appBar.backgroundColor ?? appBarTheme.backgroundColor ?? scheme.surface,
      ),
      'color': colorCss(
        appBar.foregroundColor ??
            appBarTheme.foregroundColor ??
            scheme.onSurface,
      ),
      if (toolbarHeight != null) 'height': pxCss(toolbarHeight),
      if (appBarTheme.elevation case final elevation? when elevation > 0)
        'box-shadow': elevationCss(elevation),
      // Its icons: its color, 24px (Flutter's IconTheme of the bar).
      '--funi-icon-color': 'currentColor',
      '--funi-icon-size': '24px',
    },
    children: [
      if (leading != null)
        _element(
          'div',
          classes: 'funi-app-bar-leading',
          children: [_toJasprOrNull(leading, context)],
        ),
      _element(
        'h1',
        classes: centerTitle
            ? 'funi-app-bar-title funi-app-bar-title-center'
            : 'funi-app-bar-title',
        styles: textStyleCss(
          appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge,
        ),
        children: [_toJasprOrNull(appBar.title, context)],
      ),
      if (actions != null && actions.isNotEmpty)
        _element(
          'div',
          classes: 'funi-app-bar-actions',
          children: _toJasprList(actions, context),
        ),
    ],
  );
}

/// A `MaterialApp`: the page (title, lang, base css), its theme (light or
/// dark: [funi.MaterialApp.themeFor] the brightness of the browser,
/// `prefers-color-scheme`, followed when it changes), its locale, then its
/// home or the screen of its router.
class _FuniMaterialApp extends j.StatefulComponent {
  const _FuniMaterialApp(this.app, {super.key});

  final funi.MaterialApp app;

  @override
  j.State<_FuniMaterialApp> createState() => _FuniMaterialAppState();
}

class _FuniMaterialAppState extends j.State<_FuniMaterialApp> {
  /// The brightness of the browser (light on the VM).
  var _platformBrightness = funi.Brightness.light;
  StreamSubscription<web.Event>? _darkChange;

  /// Whether the browser asks for less motion (not on the VM).
  var _disableAnimations = false;
  StreamSubscription<web.Event>? _motionChange;

  /// The size of the window (Flutter's test view on the VM).
  var _size = const funi.Size(800, 600);
  StreamSubscription<web.Event>? _resize;

  /// The title of the app last given to the page.
  String? _pageTitle;

  late final funi.BuildContext _funiContext = _FuniBuildContext(
    context,
    () => component.app,
    () => mounted,
  );

  /// The dialogs shown over the app, the last on top.
  final _modals = <_FuniModal>[];
  var _nextModal = 0;

  /// Shows the widget of [builder] in a dialog over the app, [width] wide
  /// (less in a narrow window), in [theme]; completes with what the widget
  /// gives its `close`, null when dismissed (Escape, a tap outside when
  /// [dismissible]).
  Future<T?> showModal<T>({
    required funi.ThemeData theme,
    required double width,
    required bool dismissible,
    required funi.Widget Function(void Function(T? result) close) builder,
  }) {
    final completer = Completer<T?>();
    late final _FuniModal modal;
    void close(T? result) {
      if (_modals.remove(modal)) {
        if (j.kIsWeb) {
          // Closed before it is removed: the focus goes back where it
          // was.
          final node = modal.nodeKey.currentNode;
          if (node != null && node.open) {
            node.close();
          }
        }
        if (mounted) {
          setState(() {});
        }
        completer.complete(result);
      }
    }

    modal = _FuniModal(
      id: _nextModal++,
      theme: theme,
      width: width,
      dismissible: dismissible,
      child: builder(close),
      dismiss: () => close(null),
    );
    setState(() => _modals.add(modal));
    return completer.future;
  }

  @override
  void initState() {
    super.initState();
    if (j.kIsWeb) {
      final dark = web.window.matchMedia('(prefers-color-scheme: dark)');
      _platformBrightness = _brightnessOf(dark);
      _darkChange = web.EventStreamProviders.changeEvent
          .forTarget(dark)
          .listen(
            (_) => setState(() => _platformBrightness = _brightnessOf(dark)),
          );
      final motion = web.window.matchMedia('(prefers-reduced-motion: reduce)');
      _disableAnimations = motion.matches;
      _motionChange = web.EventStreamProviders.changeEvent
          .forTarget(motion)
          .listen((_) => setState(() => _disableAnimations = motion.matches));
      _size = _windowSize();
      _resize = web.EventStreamProviders.resizeEvent
          .forTarget(web.window)
          .listen((_) {
            final size = _windowSize();
            if (size != _size) {
              setState(() => _size = size);
            }
          });
    }
  }

  static funi.Size _windowSize() => funi.Size(
    web.window.innerWidth.toDouble(),
    web.window.innerHeight.toDouble(),
  );

  static funi.Brightness _brightnessOf(web.MediaQueryList dark) =>
      dark.matches ? funi.Brightness.dark : funi.Brightness.light;

  @override
  void dispose() {
    _darkChange?.cancel();
    _motionChange?.cancel();
    _resize?.cancel();
    super.dispose();
  }

  @override
  j.Component build(j.BuildContext context) {
    final app = component.app;
    // The <title> of the page (index.html) comes first and the browser
    // shows the first one: its text follows the title of the app, when it
    // changes only (a DocumentHead below keeps its own on a rebuild).
    if (j.kIsWeb && app.title != _pageTitle) {
      final title = _pageTitle = app.title;
      if (title.isNotEmpty) {
        scheduleMicrotask(() => web.document.title = title);
      }
    }
    final brightness = _platformBrightness;
    final theme = app.themeFor(brightness);
    final home = app.home;
    final locale = _appLocale(app);
    final delegates = [...?app.localizationsDelegates];
    funi.Widget scope(funi.Widget child) => funi.MediaQuery(
      data: funi.MediaQueryData(
        size: _size,
        platformBrightness: brightness,
        disableAnimations: _disableAnimations,
      ),
      child: funi.Theme(
        data: theme,
        child: funi.Localizations(
          locale: locale,
          delegates: delegates,
          child: child,
        ),
      ),
    );
    return j.Component.fragment([
      j.Document.head(title: app.title),
      j.Document.html(attributes: {'lang': locale.toLanguageTag()}),
      _element('style', children: [const d.RawText(funiBaseCss)]),
      if (app.fonts.isNotEmpty)
        _element('style', children: [d.RawText(fontFaceCss(app.fonts))]),
      _element(
        'div',
        classes: 'funi-app',
        styles: {
          'background-color': colorCss(theme.canvasColor),
          'color': colorCss(theme.colorScheme.onSurface),
          if (theme.textTheme.bodyMedium.fontFamily case final family?)
            'font-family': fontFamilyCss(family),
          if (theme.iconTheme.color case final color?)
            '--funi-icon-color': colorCss(color),
          if (theme.iconTheme.size case final size?)
            '--funi-icon-size': pxCss(size),
          // The browser's own parts (scroll bars, form controls).
          'color-scheme': theme.brightness == funi.Brightness.dark
              ? 'dark'
              : 'light',
        },
        children: [
          if (app.routerDelegate case final delegate?)
            _FuniRouterHost(
              delegate: delegate,
              parser: app.routeInformationParser,
              scope: scope,
            )
          else if (home != null)
            _toJaspr(scope(home), _funiContext),
          for (final modal in _modals)
            _FuniModalHost(
              key: j.ValueKey('funi-modal-${modal.id}'),
              modal: modal,
              child: _toJaspr(
                scope(funi.Theme(data: modal.theme, child: modal.child)),
                _funiContext,
              ),
            ),
        ],
      ),
    ]);
  }
}

/// A dialog over the app (a picker).
class _FuniModal {
  _FuniModal({
    required this.id,
    required this.theme,
    required this.width,
    required this.dismissible,
    required this.child,
    required this.dismiss,
  });

  final int id;

  /// The theme where it was asked.
  final funi.ThemeData theme;
  final double width;

  /// Whether a tap outside closes it.
  final bool dismissible;
  final funi.Widget child;

  /// Closes it without a result.
  final void Function() dismiss;

  /// Its `<dialog>`.
  final nodeKey = j.GlobalNodeKey<web.HTMLDialogElement>();
}

/// The `<dialog>` of a [_FuniModal], modal (`showModal`: over the page, the
/// rest inert, the focus kept inside, Escape closing it): Material 3's
/// dialog surface around the funi widget.
class _FuniModalHost extends j.StatefulComponent {
  const _FuniModalHost({super.key, required this.modal, required this.child});

  final _FuniModal modal;
  final j.Component child;

  @override
  j.State<_FuniModalHost> createState() => _FuniModalHostState();
}

class _FuniModalHostState extends j.State<_FuniModalHost> {
  j.GlobalNodeKey<web.HTMLDialogElement> get _key => component.modal.nodeKey;

  @override
  void initState() {
    super.initState();
    if (j.kIsWeb) {
      // Once its element is in the page.
      Timer.run(() {
        final node = _key.currentNode;
        if (mounted && node != null && !node.open) {
          node.showModal();
          if (node.querySelector('[autofocus]') == null) {
            node.focus();
          }
        }
      });
    }
  }

  @override
  j.Component build(j.BuildContext context) {
    final modal = component.modal;
    final scheme = modal.theme.colorScheme;
    return _element(
      'dialog',
      key: _key,
      classes: 'funi-modal',
      // On the VM (a test, a server render): shown where it is.
      attributes: {'tabindex': '-1', if (!j.kIsWeb) 'open': ''},
      styles: {
        'width': 'min(${pxCss(modal.width)}, calc(100vw - 32px))',
        'background-color': colorCss(scheme.surfaceContainerHigh),
        'color': colorCss(scheme.onSurface),
        'box-shadow': elevationCss(6),
      },
      events: {
        // Escape (the back gesture of a phone).
        'cancel': (event) {
          if (j.kIsWeb) {
            event.preventDefault();
          }
          modal.dismiss();
        },
        // The backdrop is the dialog itself, outside its content.
        'click': (event) {
          if (j.kIsWeb &&
              modal.dismissible &&
              event.target == _key.currentNode) {
            modal.dismiss();
          }
        },
      },
      children: [component.child],
    );
  }
}

/// The locale of [app]: its own, else the first of the browser's
/// (`navigator.languages`) it supports (none on the VM: its first).
funi.Locale _appLocale(funi.MaterialApp app) {
  final locale = app.locale;
  if (locale != null) {
    return locale;
  }
  final supported = app.supportedLocales.toList();
  final preferred = [
    if (j.kIsWeb)
      for (final tag in web.window.navigator.languages.toDart)
        localeOfLanguageTag(tag.toDart),
  ];
  final callback = app.localeResolutionCallback;
  return (callback == null
          ? null
          : callback(preferred.firstOrNull, supported)) ??
      funi.basicLocaleListResolution(preferred, supported);
}

j.Component _scaffold(
  funi.Scaffold scaffold,
  j.Key? key,
  funi.BuildContext context,
) {
  final theme = funi.Theme.of(context);
  final scheme = theme.colorScheme;
  final fab = scaffold.floatingActionButton;
  final bottom = scaffold.bottomNavigationBar;
  return _element(
    'div',
    key: key,
    classes: 'funi-scaffold',
    styles: {
      'background-color': colorCss(
        scaffold.backgroundColor ?? theme.scaffoldBackgroundColor,
      ),
      'color': colorCss(scheme.onSurface),
      ...textStyleCss(theme.textTheme.bodyMedium),
    },
    children: [
      _toJasprOrNull(scaffold.appBar, context),
      _element(
        'main',
        classes: 'funi-scaffold-body',
        children: [
          _toJasprOrNull(scaffold.body, context),
          if (fab != null)
            _element(
              'div',
              classes: 'funi-scaffold-fab',
              children: [_toJaspr(fab, context)],
            ),
        ],
      ),
      if (bottom != null)
        _element(
          'div',
          classes: 'funi-scaffold-bottom',
          children: [_toJaspr(bottom, context)],
        ),
    ],
  );
}

/// Flutter's circular indicator in an svg of 36 x 36 (the size of its box
/// when it gets one): its circle drawn inside the stroke, the arc a dash of
/// the circle, a quarter turning while the value is unknown.
j.Component _circularProgress(
  funi.CircularProgressIndicator widget,
  j.Key? key,
  funi.BuildContext context,
) {
  final value = widget.value;
  final stroke = widget.strokeWidth ?? 4;
  final radius = 18 - stroke / 2;
  final length = 2 * math.pi * radius;
  String n(double value) => value.toStringAsFixed(2);
  final arc = value == null
      ? length * 0.3
      : length * value.clamp(0.0, 1.0).toDouble();
  final color = widget.color ?? funi.Theme.of(context).colorScheme.primary;
  final background = widget.backgroundColor;
  return _element(
    'div',
    key: key,
    classes: value == null
        ? 'funi-progress funi-progress-spin'
        : 'funi-progress',
    attributes: {
      'role': 'progressbar',
      if (widget.semanticsLabel != null) 'aria-label': widget.semanticsLabel!,
      if (value != null) ...{
        'aria-valuemin': '0',
        'aria-valuemax': '100',
        'aria-valuenow': '${(value.clamp(0.0, 1.0) * 100).round()}',
      },
    },
    children: [
      _element(
        'svg',
        attributes: {'viewBox': '0 0 36 36', 'width': '100%', 'height': '100%'},
        children: [
          if (background != null)
            _element(
              'circle',
              attributes: {
                'cx': '18',
                'cy': '18',
                'r': n(radius),
                'fill': 'none',
                'stroke': colorCss(background),
                'stroke-width': n(stroke),
              },
            ),
          _element(
            'circle',
            attributes: {
              'cx': '18',
              'cy': '18',
              'r': n(radius),
              'fill': 'none',
              'stroke': colorCss(color),
              'stroke-width': n(stroke),
              'stroke-dasharray': '${n(arc)} ${n(length)}',
              // The arc starts at the top, as Flutter's.
              'transform': 'rotate(-90 18 18)',
            },
          ),
        ],
      ),
    ],
  );
}

j.Component _icon(funi.Icon icon, j.Key? key) {
  final iconSize = icon.size;
  final size = iconSize == null
      ? 'var(--funi-icon-size, 24px)'
      : pxCss(iconSize);
  final label = icon.semanticLabel;
  final path = iconSvgPaths[icon.icon?.name];
  return _element(
    'span',
    key: key,
    classes: path == null ? 'funi-icon material-symbols-outlined' : 'funi-icon',
    styles: {
      'width': size,
      'height': size,
      'font-size': size,
      if (icon.color != null) 'color': colorCss(icon.color!),
    },
    attributes: label == null
        ? {'aria-hidden': 'true'}
        : {'role': 'img', 'aria-label': label},
    children: [
      if (path != null)
        _element(
          'svg',
          attributes: {
            'viewBox': '0 0 24 24',
            'width': '100%',
            'height': '100%',
            'fill': 'currentColor',
          },
          children: [
            _element('path', attributes: {'d': path}),
          ],
        )
      else
        // Material Symbols ligature, when the page loads that font.
        j.Component.text(icon.icon?.name ?? ''),
    ],
  );
}

/// The `key` of a web `KeyboardEvent` for the keys of
/// [funi.LogicalKeyboardKey] that are not a character, by their id.
const _webKeys = <int, String>{
  0x00100000008: 'Backspace',
  0x00100000009: 'Tab',
  0x0010000000d: 'Enter',
  0x0010000001b: 'Escape',
  0x0010000007f: 'Delete',
  0x00100000301: 'ArrowDown',
  0x00100000302: 'ArrowLeft',
  0x00100000303: 'ArrowRight',
  0x00100000304: 'ArrowUp',
  0x00100000305: 'End',
  0x00100000306: 'Home',
  0x00100000307: 'PageDown',
  0x00100000308: 'PageUp',
};

/// The `key` of a web `KeyboardEvent` for [key]: a space, a digit, a lower
/// case letter, or a name (`ArrowLeft`); null for a key funi does not know.
String? _webKeyOf(funi.LogicalKeyboardKey key) {
  final id = key.keyId;
  if (id == 0x20 || (id >= 0x30 && id <= 0x39) || (id >= 0x61 && id <= 0x7a)) {
    return String.fromCharCode(id);
  }
  return _webKeys[id];
}

/// Whether [event] is the key of [activator] with exactly its modifiers;
/// [released] for a key going up (a repeat means nothing then).
bool _activates(
  funi.ShortcutActivator activator,
  web.KeyboardEvent event, {
  bool released = false,
}) {
  switch (activator) {
    case funi.SingleActivator():
      final key = _webKeyOf(activator.trigger);
      if (key == null) {
        return false;
      }
      // A letter is its lower case, whatever Shift or Caps Lock make it.
      final pressed = key.length == 1 ? event.key.toLowerCase() : event.key;
      return pressed == key &&
          event.ctrlKey == activator.control &&
          event.shiftKey == activator.shift &&
          event.altKey == activator.alt &&
          event.metaKey == activator.meta &&
          (released || activator.includeRepeats || !event.repeat);
  }
}

/// A [funi.VectorShape]: a box of its size holding an svg of its space
/// with its path. The svg scales the path to the box and centers it
/// (`xMidYMid meet`, its default) and clips nothing, as Flutter's paint.
j.Component _vectorShape(funi.VectorShape shape, j.Key? key) {
  final size = shape.size;
  final label = shape.semanticLabel;
  final fill = shape.color;
  final stroke = shape.strokeColor;
  final box = shape.viewBox;
  return _element(
    'span',
    key: key,
    classes: 'funi-vector-shape',
    styles: {'width': pxCss(size.width), 'height': pxCss(size.height)},
    attributes: label == null
        ? {'aria-hidden': 'true'}
        : {'role': 'img', 'aria-label': label},
    children: [
      // An empty space has nothing to scale: nothing drawn, as Flutter.
      if (box.width > 0 && box.height > 0)
        _element(
          'svg',
          attributes: {
            'viewBox': '0 0 ${numberCss(box.width)} ${numberCss(box.height)}',
            'width': '100%',
            'height': '100%',
          },
          children: [
            _element(
              'path',
              attributes: {'d': shape.pathData},
              styles: {
                'fill': fill == null ? 'none' : colorCss(fill),
                if (stroke != null && shape.strokeWidth > 0) ...{
                  'stroke': colorCss(stroke),
                  'stroke-width': numberCss(shape.strokeWidth),
                },
              },
            ),
          ],
        ),
    ],
  );
}

/// The funi context of a native element: the pickers funi draws
/// ([DatePickerDialogBody], [TimePickerDialogBody]) in a dialog of the
/// app, the formats of the browser.
/// The frames of jaspr, for `WidgetsBinding.instance`: the binding of the
/// app whose funi widgets were built last (one app in a page, but for a
/// site embedding several funi components).
class _JasprWidgetsBinding extends funi.WidgetsBinding {
  _JasprWidgetsBinding();

  j.AppBinding? _binding;

  /// Asked before any funi widget was built: kept for the first frame.
  final _waiting = <funi.FrameCallback>[];

  /// Called at each build of a host of a funi widget.
  void seen(j.AppBinding binding) {
    // A funi component in a jaspr site has no runApp of funi.
    funiWidgetsBinding = this;
    _binding = binding;
    if (_waiting.isNotEmpty) {
      final waiting = List.of(_waiting);
      _waiting.clear();
      waiting.forEach(addPostFrameCallback);
    }
  }

  @override
  void addPostFrameCallback(funi.FrameCallback callback) {
    final binding = _binding;
    if (binding == null) {
      _waiting.add(callback);
      return;
    }
    binding.addPostFrameCallback(
      () => callback(
        j.kIsWeb
            ? Duration(
                microseconds: (web.window.performance.now() * 1000).round(),
              )
            : Duration.zero,
      ),
    );
  }
}

final _widgetsBinding = _JasprWidgetsBinding();

/// How much a transform above an element scales it along one axis: its
/// size on the screen over its layout size ([layout], whole pixels). A
/// difference of the rounding only is no scale.
double _scaleOf(double screen, int layout) =>
    layout == 0 || (screen - layout).abs() <= 0.5 ? 1 : screen / layout;

/// The box of an element of the page, measured when asked.
class _DomRenderBox extends funi.RenderBox {
  const _DomRenderBox(this.node);

  final web.Element node;

  /// The rectangle on the screen, and the scale of the transforms above.
  ({web.DOMRect rect, double sx, double sy}) _measure() {
    final rect = node.getBoundingClientRect();
    if (!node.isA<web.HTMLElement>()) {
      return (rect: rect, sx: 1, sy: 1);
    }
    final html = node as web.HTMLElement;
    return (
      rect: rect,
      sx: _scaleOf(rect.width, html.offsetWidth),
      sy: _scaleOf(rect.height, html.offsetHeight),
    );
  }

  @override
  funi.Size get size {
    final box = _measure();
    return funi.Size(box.rect.width / box.sx, box.rect.height / box.sy);
  }

  @override
  funi.Offset localToGlobal(funi.Offset point, {funi.RenderObject? ancestor}) {
    final box = _measure();
    final x = box.rect.left + point.dx * box.sx;
    final y = box.rect.top + point.dy * box.sy;
    if (ancestor is! _DomRenderBox) {
      return funi.Offset(x, y);
    }
    // In the pixels of the ancestor: what scales it is taken out.
    final above = ancestor._measure();
    return funi.Offset(
      (x - above.rect.left) / above.sx,
      (y - above.rect.top) / above.sy,
    );
  }
}

class _FuniBuildContext implements PlatformBuildContext {
  _FuniBuildContext(this.element, this._widget, this._mounted);

  final j.BuildContext element;
  final funi.Widget Function() _widget;
  final bool Function() _mounted;

  @override
  funi.Widget get widget => _widget();

  @override
  bool get mounted => _mounted();

  @override
  funi.RenderObject? get renderObject {
    // No page on a server: nothing is laid out.
    if (!j.kIsWeb || !_mounted()) {
      return null;
    }
    final found = _firstDomElement(element as j.Element);
    return found == null ? null : _DomRenderBox(found);
  }

  @override
  Future<void> ensureVisible({
    required double alignment,
    required Duration duration,
    required funi.Curve curve,
  }) async {
    // No page on a server: nothing to scroll.
    if (!j.kIsWeb || !_mounted()) {
      return;
    }
    final found = _firstDomElement(element as j.Element);
    if (found == null) {
      return;
    }
    final lessMotion = web.window
        .matchMedia('(prefers-reduced-motion: reduce)')
        .matches;
    found.scrollIntoView(
      web.ScrollIntoViewOptions(
        behavior: duration == Duration.zero || lessMotion
            ? 'instant'
            : 'smooth',
        block: alignment <= 0.25
            ? 'start'
            : alignment >= 0.75
            ? 'end'
            : 'center',
      ),
    );
  }

  @override
  T? dependOnInheritedWidgetOfExactType<T extends funi.InheritedWidget>() {
    j.InheritedElement? found;
    element.visitAncestorElements((ancestor) {
      final component = ancestor.component;
      if (component is _FuniInheritedHost &&
          component.funiWidget.runtimeType == T) {
        found = ancestor as j.InheritedElement;
        return false;
      }
      return true;
    });
    final inherited = found;
    if (inherited == null) {
      return null;
    }
    element.dependOnInheritedElement(inherited);
    return (inherited.component as _FuniInheritedHost).funiWidget as T;
  }

  @override
  funi.MaterialLocalizations get materialLocalizations =>
      jasprMaterialLocalizations(
        funi.Localizations.maybeLocaleOf(this) ?? const funi.Locale('en', 'US'),
      );

  _FuniMaterialAppState _app(String call) {
    final app = element.findAncestorStateOfType<_FuniMaterialAppState>();
    if (app == null) {
      throw funi.FlutterError('$call needs a MaterialApp above $widget.');
    }
    return app;
  }

  @override
  Future<DateTime?> showDatePicker(DatePickerRequest request) =>
      _app('showDatePicker').showModal<DateTime>(
        theme: funi.Theme.of(this),
        width: DatePickerDialogBody.width,
        dismissible: request.barrierDismissible,
        builder: (close) =>
            DatePickerDialogBody(request: request, onDone: close),
      );

  @override
  Future<funi.TimeOfDay?> showTimePicker(TimePickerRequest request) =>
      _app('showTimePicker').showModal<funi.TimeOfDay>(
        theme: funi.Theme.of(this),
        width: TimePickerDialogBody.widthOf(this),
        dismissible: request.barrierDismissible,
        builder: (close) =>
            TimePickerDialogBody(request: request, onDone: close),
      );
}

bool _alwaysMounted() => true;

class _FuniStatelessHost extends j.StatelessComponent {
  _FuniStatelessHost(this.funiWidget) : super(key: _key(funiWidget.key));

  final funi.StatelessWidget funiWidget;

  @override
  j.Component build(j.BuildContext context) {
    _widgetsBinding.seen(context.binding);
    final funiContext = _FuniBuildContext(
      context,
      () => funiWidget,
      _alwaysMounted,
    );
    return _toJaspr(funiWidget.funiBuild(funiContext), funiContext);
  }
}

/// Converts a funi widget in its own context: the root of an app and the
/// child of an inherited widget.
class _FuniLazyHost extends j.StatelessComponent {
  const _FuniLazyHost(this.funiWidget);

  final funi.Widget funiWidget;

  @override
  j.Component build(j.BuildContext context) => _toJaspr(
    funiWidget,
    _FuniBuildContext(context, () => funiWidget, _alwaysMounted),
  );
}

class _FuniStatefulHost extends j.StatefulComponent {
  _FuniStatefulHost(this.funiWidget) : super(key: _key(funiWidget.key));

  final funi.StatefulWidget funiWidget;

  @override
  j.State<_FuniStatefulHost> createState() => _FuniStatefulHostState();
}

/// Keeps the funi state as long as the native element lives.
class _FuniStatefulHostState extends j.State<_FuniStatefulHost>
    implements FuniStateHost {
  late funi.State<funi.StatefulWidget> _state;

  @override
  late final funi.BuildContext funiContext = _FuniBuildContext(
    context,
    () => component.funiWidget,
    () => mounted,
  );

  void _mount() {
    _widgetsBinding.seen(context.binding);
    final funiWidget = component.funiWidget;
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
  void didUpdateComponent(_FuniStatefulHost oldComponent) {
    super.didUpdateComponent(oldComponent);
    final newFuniWidget = component.funiWidget;
    if (funi.Widget.canUpdate(oldComponent.funiWidget, newFuniWidget)) {
      _state.funiUpdate(newFuniWidget);
    } else {
      // Another funi widget type at the same place: a new state.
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
  j.Component build(j.BuildContext context) {
    _widgetsBinding.seen(context.binding);
    return _toJaspr(_state.funiBuild(), funiContext);
  }
}

class _FuniInheritedHost extends j.InheritedComponent {
  _FuniInheritedHost(this.funiWidget)
    : super(key: _key(funiWidget.key), child: _FuniLazyHost(funiWidget.child));

  final funi.InheritedWidget funiWidget;

  @override
  bool updateShouldNotify(_FuniInheritedHost oldComponent) =>
      oldComponent.funiWidget.runtimeType != funiWidget.runtimeType ||
      funiWidget.funiUpdateShouldNotify(oldComponent.funiWidget);
}

/// The url strategy of the app, the location of a router app without a
/// browser.
class _FuniRouteScope extends j.InheritedComponent {
  const _FuniRouteScope({
    required this.location,
    required this.urlStrategy,
    required this.basePath,
    required this.fieldIds,
    required super.child,
  });

  final Uri? location;
  final FuniUrlStrategy urlStrategy;
  final String basePath;

  /// The ids of the fields of the app.
  final _FuniFieldIds fieldIds;

  @override
  bool updateShouldNotify(_FuniRouteScope oldComponent) =>
      oldComponent.location != location ||
      oldComponent.urlStrategy != urlStrategy ||
      oldComponent.basePath != basePath;
}

/// The name of the query parameter and of the meta of the page enforcing a
/// url strategy (as tekartik_app_flutter_common_web_utils).
const _urlStrategyName = 'url-strategy';

FuniUrlStrategy? _urlStrategyOfName(String? name) =>
    switch (name?.toLowerCase()) {
      'hash' => FuniUrlStrategy.hash,
      'path' => FuniUrlStrategy.path,
      _ => null,
    };

/// The url strategy of the page: its `?url-strategy=`, then its `<meta
/// name="url-strategy">`, then [app].
FuniUrlStrategy _pageUrlStrategy(FuniUrlStrategy app) =>
    _urlStrategyOfName(
      Uri.parse(web.window.location.href).queryParameters[_urlStrategyName],
    ) ??
    _urlStrategyOfName(
      web.document
          .querySelector('meta[name="$_urlStrategyName"]')
          ?.getAttribute('content'),
    ) ??
    app;

/// The folder of the app on the server, `/` or `/<site>/`: that of the
/// `<base href>` of the page, `/` without one.
String _pageBasePath() {
  if (web.document.querySelector('base') == null) {
    return '/';
  }
  final path = Uri.parse(web.document.baseURI).path;
  return path.endsWith('/')
      ? path
      : path.substring(0, path.lastIndexOf('/') + 1);
}

/// Builds the screen of a funi router delegate, in a funi context.
class _FuniRouterView extends funi.StatelessWidget {
  const _FuniRouterView(this.delegate);

  final funi.RouterDelegate<Object> delegate;

  @override
  funi.Widget build(funi.BuildContext context) => delegate.build(context);
}

/// The hash of a location: none for `/`, as Flutter's hash url strategy.
String _hashOf(Uri location) {
  final text = location.toString();
  return text.isEmpty || text == '/' ? '' : '#$text';
}

/// The router of a `MaterialApp.router`: the url (the hash of the page) is
/// parsed on start and on each browser history move, the url of each new
/// configuration of the delegate is pushed in the history.
class _FuniRouterHost extends j.StatefulComponent {
  const _FuniRouterHost({
    required this.delegate,
    required this.parser,
    required this.scope,
  });

  final funi.RouterDelegate<Object> delegate;
  final funi.RouteInformationParser<Object>? parser;

  /// The theme and the localizations of the screens.
  final funi.Widget Function(funi.Widget child) scope;

  @override
  j.State<_FuniRouterHost> createState() => _FuniRouterHostState();
}

class _FuniRouterHostState extends j.State<_FuniRouterHost> {
  final _subscriptions = <StreamSubscription<web.Event>>[];

  /// The location without a browser.
  Uri _memory = Uri(path: '/');

  /// How the route is in the url, and the folder of the app (the path
  /// strategy).
  var _strategy = FuniUrlStrategy.hash;
  var _basePath = '/';

  /// The last location parsed or shown: a history move to it is ignored.
  Uri? _handled;

  var _started = false;
  var _building = false;

  late final funi.BuildContext _funiContext = _FuniBuildContext(
    context,
    () => _FuniRouterView(component.delegate),
    () => mounted,
  );

  @override
  void initState() {
    super.initState();
    component.delegate.addListener(_onDelegate);
    if (component.parser != null && j.kIsWeb) {
      // A back or forward move, a hash typed in (both may fire).
      _subscriptions
        ..add(
          web.EventStreamProviders.popStateEvent
              .forTarget(web.window)
              .listen((_) => _onLocation()),
        )
        ..add(
          web.EventStreamProviders.hashChangeEvent
              .forTarget(web.window)
              .listen((_) => _onLocation()),
        );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      final scope = context
          .dependOnInheritedComponentOfExactType<_FuniRouteScope>();
      final location = scope?.location;
      if (location != null) {
        _memory = location;
      }
      final strategy = scope?.urlStrategy ?? FuniUrlStrategy.hash;
      _strategy = j.kIsWeb ? _pageUrlStrategy(strategy) : strategy;
      _basePath = j.kIsWeb ? _pageBasePath() : scope?.basePath ?? '/';
      if (component.parser != null) {
        // A synchronous parser sets the delegate before the first build.
        _building = true;
        _parse(_location(), initial: true);
        _building = false;
      }
    }
  }

  @override
  void didUpdateComponent(_FuniRouterHost oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (!identical(oldComponent.delegate, component.delegate)) {
      oldComponent.delegate.removeListener(_onDelegate);
      component.delegate.addListener(_onDelegate);
    }
  }

  @override
  void dispose() {
    component.delegate.removeListener(_onDelegate);
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  /// The current location: the hash of the page (`/` without one), or its
  /// path in the folder of the app with its query (`?url-strategy=` out).
  Uri _location() {
    if (!j.kIsWeb) {
      return _memory;
    }
    final page = web.window.location;
    if (_strategy == FuniUrlStrategy.hash) {
      final hash = page.hash;
      return hash.length <= 1 ? Uri(path: '/') : Uri.parse(hash.substring(1));
    }
    var path = page.pathname;
    if (path.startsWith(_basePath)) {
      path = path.substring(_basePath.length);
    } else if ('$path/' == _basePath) {
      path = '';
    }
    final query = {...Uri.parse(page.href).queryParametersAll}
      ..remove(_urlStrategyName);
    return Uri(path: '/$path', queryParameters: query.isEmpty ? null : query);
  }

  /// The url of [location] in the page: the page and its hash, or the
  /// folder of the app and the path. On the VM: the hash, or the path.
  String urlOf(Uri location) {
    if (_strategy == FuniUrlStrategy.hash) {
      final hash = _hashOf(location);
      if (!j.kIsWeb) {
        return hash.isEmpty ? '#/' : hash;
      }
      // The full path: a relative url resolves against the <base href> of
      // the page (a host may set it to the folder of the build), not the
      // page's.
      final page = web.window.location;
      return '${page.pathname}${page.search}$hash';
    }
    final path = location.path.startsWith('/')
        ? location.path.substring(1)
        : location.path;
    return '$_basePath$path'
        '${location.hasQuery ? '?${location.query}' : ''}'
        '${location.hasFragment ? '#${location.fragment}' : ''}';
  }

  /// Shows [location] (a link of the app followed): a new history entry,
  /// then the screen of its configuration.
  void navigate(Uri location) {
    if (j.kIsWeb) {
      final url = urlOf(location);
      final page = web.window.location;
      if ('${page.pathname}${page.search}${page.hash}' != url) {
        web.window.history.pushState(null, '', url);
      }
    } else {
      _memory = location;
    }
    _parse(location);
  }

  void _onLocation() {
    final location = _location();
    if (location != _handled) {
      _parse(location);
    }
  }

  void _parse(Uri location, {bool initial = false}) {
    _handled = location;
    final delegate = component.delegate;
    component.parser!
        .parseRouteInformation(funi.RouteInformation(uri: location))
        .then(
          (configuration) => initial
              ? delegate.setInitialRoutePath(configuration)
              : delegate.setNewRoutePath(configuration),
        )
        .then((_) {
          if (!mounted) {
            return;
          }
          // The url of what is shown (an unknown url redirected): replaced.
          _report(replace: true);
          _rebuild();
        });
  }

  void _onDelegate() {
    _report();
    _rebuild();
  }

  void _rebuild() {
    if (!_building) {
      setState(() {});
    }
  }

  /// Shows the url of the delegate's configuration, a new history entry
  /// unless [replace].
  void _report({bool replace = false}) {
    final parser = component.parser;
    final configuration = component.delegate.currentConfiguration;
    if (parser == null || configuration == null) {
      return;
    }
    final information = parser.restoreRouteInformation(configuration);
    if (information == null) {
      return;
    }
    final location = information.uri;
    _handled = location;
    if (!j.kIsWeb) {
      _memory = location;
      return;
    }
    final page = web.window.location;
    final url = urlOf(location);
    if ('${page.pathname}${page.search}${page.hash}' == url) {
      return;
    }
    final history = web.window.history;
    if (replace) {
      history.replaceState(null, '', url);
    } else {
      history.pushState(null, '', url);
    }
  }

  @override
  j.Component build(j.BuildContext context) => _toJaspr(
    component.scope(_FuniRouterView(component.delegate)),
    _funiContext,
  );
}

/// A `LayoutBuilder`: a box as wide as its parent allows (`funi-fill-w`),
/// its child built from that width, measured in the page. The width only:
/// `maxHeight` is infinite, the minimums 0.
///
/// - On the VM (a server, jaspr_test): the width of the window
///   (`MediaQuery`, 800 by default), never measured.
/// - In the browser: that width at the first build, then the width of the
///   box measured after the build (a post frame callback: jaspr builds in a
///   microtask, so the second build is done before the browser paints),
///   then at each change of its width (a `ResizeObserver`, also run
///   before the paint). Only the first build is measured at once: the
///   observer reports a change at most once a frame, so a width that
///   follows what is built cannot freeze the page (it flickers until
///   [_FuniLayoutBuilderState._measure] stops it).
/// - A child of a row (Flutter gives it an infinite width): an infinite
///   width, never measured, the box as wide as its child. Known when
///   converting a direct child ([unboundedWidth], on the VM too), and in
///   the browser from the parent element (through stateless or stateful
///   widgets, which add no element).
class _FuniLayoutBuilder extends j.StatefulComponent {
  const _FuniLayoutBuilder(
    this.layout, {
    super.key,
    this.unboundedWidth = false,
  });

  final funi.LayoutBuilder layout;
  final bool unboundedWidth;

  @override
  j.State<_FuniLayoutBuilder> createState() => _FuniLayoutBuilderState();
}

class _FuniLayoutBuilderState extends j.State<_FuniLayoutBuilder> {
  /// A width back to the one before within this delay is a loop (see
  /// [_measure]), not a resize.
  static const _loopDelay = Duration(milliseconds: 100);

  final _node = j.GlobalNodeKey<web.HTMLElement>();
  web.ResizeObserver? _observer;
  var _measureScheduled = false;

  /// The width measured in the page, null before (and on the VM).
  double? _width;

  /// Whether the parent element is a row (found in the page).
  var _inRow = false;

  /// An infinite width: a child of a row.
  bool get _unbounded => component.unboundedWidth || _inRow;

  /// The width measured before [_width], and when [_width] was set.
  double? _previousWidth;
  DateTime? _widthTime;

  late final funi.BuildContext _funiContext = _FuniBuildContext(
    context,
    () => component.layout,
    () => mounted,
  );

  @override
  void dispose() {
    _observer?.disconnect();
    super.dispose();
  }

  /// Measures the box once the first build is in the page, then watches
  /// it.
  void _scheduleMeasure() {
    if (!j.kIsWeb || _unbounded || _measureScheduled || _observer != null) {
      return;
    }
    _measureScheduled = true;
    context.binding.addPostFrameCallback(() {
      _measureScheduled = false;
      final node = _node.currentNode;
      if (!mounted || node == null) {
        return;
      }
      if (node.parentElement?.classList.contains('funi-row') ?? false) {
        _observer?.disconnect();
        _observer = null;
        setState(() => _inRow = true);
        return;
      }
      _measure();
      if (mounted && _observer == null) {
        _observer = web.ResizeObserver(
          ((JSArray<web.ResizeObserverEntry> entries, web.ResizeObserver _) =>
                  _measure())
              .toJS,
        )..observe(node);
      }
    });
  }

  /// Builds again when the width of the box changed.
  void _measure() {
    final node = _node.currentNode;
    // Not laid out (a `display: none` above it): no width to give.
    if (!mounted ||
        _unbounded ||
        node == null ||
        node.getClientRects().length == 0) {
      return;
    }
    final width = node.getBoundingClientRect().width;
    final current = _width;
    if (width == current) {
      return;
    }
    final now = DateTime.now();
    final since = _widthTime;
    if (current != null &&
        width == _previousWidth &&
        since != null &&
        now.difference(since) < _loopDelay) {
      // Back to the width before at once: the width of the box follows
      // what is built (a parent as wide as its content), each layout
      // giving the other's width. Kept at the wider one, so it stops.
      final wider = math.max(width, current);
      if (wider != current) {
        setState(() {
          _previousWidth = current;
          _width = wider;
          _widthTime = now;
        });
      }
      return;
    }
    setState(() {
      _previousWidth = current;
      _width = width;
      _widthTime = now;
    });
  }

  @override
  j.Component build(j.BuildContext context) {
    final unbounded = _unbounded;
    final width = unbounded
        ? double.infinity
        : _width ?? funi.MediaQuery.maybeSizeOf(_funiContext)?.width ?? 800;
    final child = component.layout.builder(
      _funiContext,
      funi.BoxConstraints(maxWidth: width),
    );
    _scheduleMeasure();
    return _element(
      'div',
      key: _node,
      classes: unbounded
          ? 'funi-box funi-layout'
          : 'funi-box funi-fill-w funi-layout',
      children: [_toJaspr(child, _funiContext)],
    );
  }
}

/// A `ListView.builder`: the items are built by batches, the next one when
/// the end of the list comes within 250px of its bottom (Flutter's cache
/// extent), on a scroll, a resize or a build that leaves room. They are
/// kept once built (Flutter disposes of the ones scrolled far away). On the
/// VM (server rendering, jaspr_test), the first batch.
class _FuniLazyList extends j.StatefulComponent {
  const _FuniLazyList(this.list, {super.key});

  final funi.ListView list;

  @override
  j.State<_FuniLazyList> createState() => _FuniLazyListState();
}

class _FuniLazyListState extends j.State<_FuniLazyList> {
  /// The items built first, then added each time.
  static const _batch = 20;

  /// How close to the end (px) the next batch is built.
  static const _cacheExtent = 250;

  final _node = j.GlobalNodeKey<web.HTMLElement>();
  StreamSubscription<web.Event>? _resize;

  /// The items asked for, built when the builder has them.
  var _asked = _batch;

  /// Whether every item is built (the count reached, or null returned).
  var _complete = false;
  var _checkScheduled = false;

  late final funi.BuildContext _funiContext = _FuniBuildContext(
    context,
    () => component.list,
    () => mounted,
  );

  @override
  void initState() {
    super.initState();
    if (j.kIsWeb) {
      _resize = web.EventStreamProviders.resizeEvent
          .forTarget(web.window)
          .listen((_) => _check());
    }
  }

  @override
  void dispose() {
    _resize?.cancel();
    super.dispose();
  }

  /// Checks the room left once the build is in the page.
  void _scheduleCheck() {
    if (!j.kIsWeb || _checkScheduled) {
      return;
    }
    _checkScheduled = true;
    context.binding.addPostFrameCallback(() {
      _checkScheduled = false;
      _check();
    });
  }

  /// Asks for the next batch when the end is near.
  void _check() {
    if (!mounted || _complete) {
      return;
    }
    final node = _node.currentNode;
    if (node == null) {
      return;
    }
    if (node.scrollHeight - node.scrollTop - node.clientHeight <=
        _cacheExtent) {
      setState(() => _asked += _batch);
    }
  }

  @override
  j.Component build(j.BuildContext context) {
    final list = component.list;
    final itemBuilder = list.itemBuilder!;
    final itemCount = list.itemCount;
    final limit = itemCount == null ? _asked : math.min(_asked, itemCount);
    var complete = itemCount != null && limit >= itemCount;
    final items = <j.Component>[];
    for (var index = 0; index < limit; index++) {
      final item = itemBuilder(_funiContext, index);
      if (item == null) {
        complete = true;
        break;
      }
      items.add(_toJaspr(item, _funiContext));
    }
    _complete = complete;
    _scheduleCheck();
    final padding = list.padding;
    return _element(
      'div',
      key: _node,
      classes: 'funi-list',
      styles: {if (padding != null) 'padding': edgeInsetsCss(padding)},
      events: {'scroll': (_) => _check()},
      children: items,
    );
  }
}
