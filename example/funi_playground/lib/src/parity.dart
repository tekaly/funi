/// The parity mode of the playground: the same page measured by both
/// renderers, compared by `tool/parity.dart`.
///
/// Opened with `?parity` in its url, the app takes fixed settings (English,
/// light, the baseline preset unless the url says otherwise), measures the
/// boxes of its probes ([ParityProbe]: the page, each section of a demo, its
/// title, its box) with `findRenderObject`, the same funi code on both
/// renderers, and prints them as one json line ([parityReportPrefix]) once
/// they stop changing (the fonts and the images are in). Given a
/// [ParityTextReader] by its runner app (each renderer reads its own: a
/// text is no widget an app can measure), the texts of the page too.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:funi_ui/funi_ui_material.dart';

import 'l10n.dart';
import 'settings.dart';
import 'themes.dart';

/// The start of the line a report is printed on (the console of the
/// browser), the json of a [ParityReport] after it.
const parityReportPrefix = 'funi-parity ';

/// The id of the root probe, the page: the boxes are measured in it.
const parityPageId = 'page';

/// The texts of the window as a renderer draws them, in its order: the
/// [ParityBox.id] of each is its characters, its box in the window
/// (Flutter: its paragraphs; html: its `.funi-text` elements). Hidden
/// ones are left out.
typedef ParityTextReader = List<ParityBox> Function();

/// The start of the id of a text in a report, its characters after it.
const parityTextPrefix = 'text: ';

/// What the parity mode is asked for, from the query of the url:
/// `?parity`, `&lang=fr`, `&theme=dark`, `&preset=ocean`.
class PlaygroundParity {
  /// Creates the options of the parity mode.
  const PlaygroundParity({
    this.language = 'en',
    this.themeMode = ThemeMode.light,
    this.preset = 'baseline',
    this.output = print,
    this.interval = const Duration(milliseconds: 250),
    this.stableChecks = 4,
    this.texts,
  });

  /// The options of [uri] (`Uri.base`), null when its query has no
  /// `parity`; [texts] reads the texts of the renderer.
  static PlaygroundParity? fromUri(Uri uri, {ParityTextReader? texts}) {
    final query = uri.queryParameters;
    if (!query.containsKey('parity')) {
      return null;
    }
    final language = query['lang'];
    return PlaygroundParity(
      language: playgroundLanguages.containsKey(language) ? language! : 'en',
      themeMode: query['theme'] == 'dark' ? ThemeMode.dark : ThemeMode.light,
      preset: playgroundPreset(query['preset']).id,
      texts: texts,
    );
  }

  /// The language of the app.
  final String language;

  /// Light or dark (never the platform's: both renderers the same).
  final ThemeMode themeMode;

  /// The id of the theme preset.
  final String preset;

  /// Where a report line goes (the console of the browser by default).
  final void Function(String line) output;

  /// How often the boxes are measured.
  final Duration interval;

  /// How many measures in a row must be the same before the report is
  /// printed.
  final int stableChecks;

  /// Reads the texts of the window, null: the probes only.
  final ParityTextReader? texts;

  /// The settings of the app in this mode.
  PlaygroundSettings get settings => PlaygroundSettings(
    preset: preset,
    themeMode: themeMode,
    language: language,
  );
}

/// A box measured: where it is in the page and its size, in logical
/// pixels.
class ParityBox {
  /// Creates a box.
  const ParityBox(this.id, this.x, this.y, this.width, this.height);

  /// The box of [json] (`{"id": ..., "rect": [x, y, w, h]}`).
  factory ParityBox.fromJson(Map<String, Object?> json) {
    final rect = (json['rect']! as List).cast<num>();
    return ParityBox(
      json['id']! as String,
      rect[0].toDouble(),
      rect[1].toDouble(),
      rect[2].toDouble(),
      rect[3].toDouble(),
    );
  }

  /// Its probe: the ids of the probes around it then its own, joined by
  /// `/` (`Text styles/box`).
  final String id;

  /// Its left, in the page.
  final double x;

  /// Its top, in the page.
  final double y;

  /// Its width.
  final double width;

  /// Its height.
  final double height;

  /// The id of the probe around it, null at the top of the page.
  String? get parentId {
    final index = id.lastIndexOf('/');
    return index < 0 ? null : id.substring(0, index);
  }

  /// Its json, the values to a tenth of a pixel.
  Map<String, Object?> toJson() => {
    'id': id,
    'rect': [
      for (final value in [x, y, width, height]) _tenth(value),
    ],
  };

  @override
  String toString() =>
      '$id ${_tenth(x)},${_tenth(y)} ${_tenth(width)}x${_tenth(height)}';
}

/// The characters of a text as its id says them: the spaces of a run
/// as one, trimmed, without the glyphs of an icon font (the private
/// use areas) nor the placeholder of a widget, cut after 48.
String parityTextCharacters(String text) {
  final kept = String.fromCharCodes([
    for (final rune in text.runes)
      if (!(rune >= 0xE000 && rune <= 0xF8FF) &&
          rune < 0xF0000 &&
          rune != 0xFFFC)
        rune,
  ]);
  final characters = kept.replaceAll(RegExp(r'\s+'), ' ').trim();
  return characters.length <= 48
      ? characters
      : '${characters.substring(0, 47)}…';
}

/// The texts of the window [texts] (a [ParityTextReader]) as a report
/// holds them: in the page ([origin], [size] in the window), the
/// others left out (the app bar), as the empty and the 0 sized ones;
/// their id [parityTextPrefix] and their [parityTextCharacters], `#2`...
/// after a text met again.
List<ParityBox> parityPageTexts(
  List<ParityBox> texts,
  Offset origin,
  Size size,
) {
  final seen = <String, int>{};
  final pageTexts = <ParityBox>[];
  for (final text in texts) {
    final characters = parityTextCharacters(text.id);
    final x = text.x - origin.dx;
    final y = text.y - origin.dy;
    final middleX = x + text.width / 2;
    final middleY = y + text.height / 2;
    if (characters.isEmpty ||
        text.width <= 0 ||
        text.height <= 0 ||
        middleX < 0 ||
        middleY < 0 ||
        middleX > size.width ||
        middleY > size.height) {
      continue;
    }
    final count = seen[characters] = (seen[characters] ?? 0) + 1;
    pageTexts.add(
      ParityBox(
        '$parityTextPrefix$characters${count == 1 ? '' : '#$count'}',
        x,
        y,
        text.width,
        text.height,
      ),
    );
  }
  return pageTexts;
}

/// How many lines the glyph boxes given by their [tops] and [bottoms] (in
/// the same order) make: a box whose middle is above the bottom of the
/// first box of a line is on that line (a span of a larger font, a code
/// span with a padding).
int parityLineCount(List<double> tops, List<double> bottoms) {
  final order = [for (var index = 0; index < tops.length; index++) index]
    ..sort((a, b) => tops[a].compareTo(tops[b]));
  var lines = 0;
  var bottom = double.negativeInfinity;
  for (final index in order) {
    if ((tops[index] + bottoms[index]) / 2 >= bottom) {
      lines++;
      bottom = bottoms[index];
    }
  }
  return lines;
}

num _tenth(double value) {
  final rounded = (value * 10).round() / 10;
  return rounded == rounded.roundToDouble() ? rounded.round() : rounded;
}

/// The boxes of a page as one renderer lays it out.
class ParityReport {
  /// Creates a report.
  const ParityReport({
    required this.route,
    required this.window,
    required this.origin,
    required this.boxes,
    this.duplicates = const [],
    this.texts = const [],
  });

  /// The report of [json].
  factory ParityReport.fromJson(Map<String, Object?> json) {
    final window = (json['window']! as List).cast<num>();
    final origin = (json['origin']! as List).cast<num>();
    return ParityReport(
      route: json['route']! as String,
      window: Size(window[0].toDouble(), window[1].toDouble()),
      origin: Offset(origin[0].toDouble(), origin[1].toDouble()),
      boxes: [
        for (final box in json['boxes']! as List)
          ParityBox.fromJson((box as Map).cast<String, Object?>()),
      ],
      duplicates: [
        for (final id in (json['duplicates'] as List?) ?? const []) '$id',
      ],
      texts: [
        for (final text in (json['texts'] as List?) ?? const [])
          ParityBox.fromJson((text as Map).cast<String, Object?>()),
      ],
    );
  }

  /// The report of a printed [line], null when it is not one.
  static ParityReport? fromLine(String line) {
    if (!line.startsWith(parityReportPrefix)) {
      return null;
    }
    return ParityReport.fromJson(
      (jsonDecode(line.substring(parityReportPrefix.length)) as Map)
          .cast<String, Object?>(),
    );
  }

  /// The path of the page (`/widgets/text`).
  final String route;

  /// The size of the window.
  final Size window;

  /// Where the page is in the window (below the app bar).
  final Offset origin;

  /// The boxes, in the page.
  final List<ParityBox> boxes;

  /// The ids given by more than one probe (the next ones got `#2`...).
  final List<String> duplicates;

  /// The texts of the page, in the page: [parityTextPrefix] and their
  /// characters as id (`#2`... after a text met again).
  final List<ParityBox> texts;

  /// The height of the page (its root box).
  double get pageHeight {
    for (final box in boxes) {
      if (box.id == parityPageId) {
        return box.height;
      }
    }
    return 0;
  }

  /// Its json.
  Map<String, Object?> toJson() => {
    'route': route,
    'window': [_tenth(window.width), _tenth(window.height)],
    'origin': [_tenth(origin.dx), _tenth(origin.dy)],
    'boxes': [for (final box in boxes) box.toJson()],
    if (duplicates.isNotEmpty) 'duplicates': duplicates,
    if (texts.isNotEmpty) 'texts': [for (final text in texts) text.toJson()],
  };

  /// The line printed by the app.
  String toLine() => '$parityReportPrefix${jsonEncode(toJson())}';
}

/// How a box of one renderer differs from the same box of the other.
enum ParityDifferenceKind {
  /// Measured by the reference only.
  missing,

  /// Measured by the other renderer only.
  extra,

  /// Not the same size.
  size,

  /// Not at the same place in the box around it.
  position,
}

/// A box that is not the same on both renderers.
class ParityDifference {
  /// Creates a difference.
  const ParityDifference(
    this.id,
    this.kind,
    this.reference,
    this.other, {
    required this.dx,
    required this.dy,
    this.knockOn = false,
  });

  /// The id of the probe.
  final String id;

  /// What differs.
  final ParityDifferenceKind kind;

  /// The box of the reference (Flutter), null when [kind] is
  /// [ParityDifferenceKind.extra].
  final ParityBox? reference;

  /// The box of the other renderer (jaspr), null when [kind] is
  /// [ParityDifferenceKind.missing].
  final ParityBox? other;

  /// How much wider (a size) or more to the right (a position) the other
  /// box is, in pixels.
  final double dx;

  /// How much taller (a size) or lower (a position) the other box is, in
  /// pixels.
  final double dy;

  /// Whether the boxes in it (a size), or the boxes above it or before it
  /// in the box around it (a position), account for it: not a difference
  /// of its own.
  final bool knockOn;

  /// The largest difference, in pixels (infinite for a box missing on one
  /// side).
  double get delta =>
      kind == ParityDifferenceKind.missing || kind == ParityDifferenceKind.extra
      ? double.infinity
      : math.max(dx.abs(), dy.abs());

  @override
  String toString() =>
      '${kind.name} $id: $reference / $other'
      '${delta.isFinite ? ' (${_tenth(dx)}, ${_tenth(dy)})' : ''}'
      '${knockOn ? ', knock-on' : ''}';
}

/// The boxes of [other] that differ from those of [reference] by more than
/// [tolerance] pixels, the largest first: a size, or a place in the box of
/// the probe around it (the page for a section, the smallest probe holding
/// it for a text).
///
/// A probe on one side only is a difference; a text on one side only is
/// not (Flutter's own widgets draw texts html has not, an icon is a text
/// for one and a picture for the other): [parityTextsApart] lists them.
///
/// A difference the boxes inside account for (a section taller by the
/// height its box grew; in rows: the largest change of each row, one row
/// under the other), or the boxes above it or before it in the same box (a
/// note pushed down), is a knock-on: left out unless [knockOn]. Only when
/// one of them differs by more than [tolerance] itself: many small changes
/// adding up (rows of labels 0.05 shorter each) are the difference.
List<ParityDifference> compareParityReports(
  ParityReport reference,
  ParityReport other, {
  double tolerance = 1,
  bool knockOn = false,
}) {
  Map<String, ParityBox> byId(ParityReport report) => {
    for (final box in report.boxes) box.id: box,
    for (final text in report.texts) text.id: text,
  };
  final references = byId(reference);
  final others = byId(other);
  final textIds = {for (final text in reference.texts) text.id};
  // The probes both renderers have.
  final probes = [
    for (final box in reference.boxes)
      if (others.containsKey(box.id)) box,
  ];
  // The box around a text: the smallest probe holding its middle.
  String? textParent(ParityBox text) {
    final x = text.x + text.width / 2;
    final y = text.y + text.height / 2;
    ParityBox? smallest;
    for (final probe in probes) {
      if (x >= probe.x &&
          x <= probe.x + probe.width &&
          y >= probe.y &&
          y <= probe.y + probe.height &&
          (smallest == null ||
              probe.width * probe.height < smallest.width * smallest.height)) {
        smallest = probe;
      }
    }
    return smallest?.id;
  }

  // The box around: the probe around, the page for a section (the
  // description is outside the page).
  String? parentOf(ParityBox box) {
    if (textIds.contains(box.id)) {
      return textParent(box);
    }
    return box.parentId ??
        (box.id == parityPageId ||
                box.id == 'description' ||
                !references.containsKey(parityPageId)
            ? null
            : parityPageId);
  }

  final children = <String, List<String>>{};
  for (final box in references.values) {
    if (!others.containsKey(box.id)) {
      continue;
    }
    final parent = parentOf(box);
    if (parent != null) {
      (children[parent] ??= []).add(box.id);
    }
  }
  double width(String id) => others[id]!.width - references[id]!.width;
  double height(String id) => others[id]!.height - references[id]!.height;
  bool near(double a, double b) => (a - b).abs() <= tolerance;
  bool sizeDiffers(String id) =>
      width(id).abs() > tolerance || height(id).abs() > tolerance;
  double largest(Iterable<double> values) =>
      values.fold(0, (best, value) => value.abs() > best.abs() ? value : best);
  double sum(Iterable<double> values) =>
      values.fold(0, (total, value) => total + value);
  // [ids] in rows: the boxes whose heights overlap, side by side.
  List<List<String>> rows(Iterable<String> ids) {
    final sorted = [...ids]
      ..sort((a, b) => references[a]!.y.compareTo(references[b]!.y));
    final lines = <List<String>>[];
    var bottom = double.negativeInfinity;
    for (final id in sorted) {
      final box = references[id]!;
      if (lines.isEmpty || box.y >= bottom - tolerance) {
        lines.add([id]);
        bottom = box.y + box.height;
      } else {
        lines.last.add(id);
        bottom = math.max(bottom, box.y + box.height);
      }
    }
    return lines;
  }

  final differences = <ParityDifference>[];
  for (final box in references.values) {
    final twin = others[box.id];
    if (twin == null) {
      if (!textIds.contains(box.id)) {
        differences.add(
          ParityDifference(
            box.id,
            ParityDifferenceKind.missing,
            box,
            null,
            dx: 0,
            dy: 0,
          ),
        );
      }
      continue;
    }
    final kids = children[box.id] ?? const <String>[];
    if (sizeDiffers(box.id)) {
      final changed = kids.where(sizeDiffers).toList();
      final lines = rows(kids);
      final explained =
          changed.isNotEmpty &&
          // In rows: the rows one under the other, the widest row.
          ((near(
                    height(box.id),
                    sum(lines.map((l) => largest(l.map(height)))),
                  ) &&
                  near(
                    width(box.id),
                    largest(lines.map((l) => sum(l.map(width)))),
                  )) ||
              // One under the other (a sum) or side by side (the largest).
              ((near(width(box.id), sum(changed.map(width))) ||
                      near(width(box.id), largest(changed.map(width)))) &&
                  (near(height(box.id), sum(changed.map(height))) ||
                      near(height(box.id), largest(changed.map(height))))));
      differences.add(
        ParityDifference(
          box.id,
          ParityDifferenceKind.size,
          box,
          twin,
          dx: width(box.id),
          dy: height(box.id),
          knockOn: explained,
        ),
      );
      continue;
    }
    if (box.id == parityPageId) {
      continue;
    }
    final parentId = parentOf(box);
    final parent = parentId == null ? null : references[parentId];
    final otherParent = parentId == null ? null : others[parentId];
    final double dx;
    final double dy;
    if (parent != null && otherParent != null) {
      dx = (twin.x - otherParent.x) - (box.x - parent.x);
      dy = (twin.y - otherParent.y) - (box.y - parent.y);
    } else {
      dx = twin.x - box.x;
      dy = 0;
    }
    if (dx.abs() <= tolerance && dy.abs() <= tolerance) {
      continue;
    }
    // The boxes of the same box above it (in rows), and before it on its
    // line.
    final siblings = parentId == null
        ? const <String>[]
        : [
            for (final id in children[parentId] ?? const <String>[])
              if (id != box.id) id,
          ];
    final above = <String>[];
    final before = <String>[];
    for (final id in siblings) {
      final sibling = references[id]!;
      if (sibling.y + sibling.height <= box.y + tolerance) {
        above.add(id);
      } else if (sibling.x + sibling.width <= box.x + tolerance &&
          sibling.y < box.y + box.height &&
          box.y < sibling.y + sibling.height) {
        before.add(id);
      }
    }
    final moved = [...above, ...before].any(sizeDiffers);
    differences.add(
      ParityDifference(
        box.id,
        ParityDifferenceKind.position,
        box,
        twin,
        dx: dx,
        dy: dy,
        knockOn:
            moved &&
            near(dx, sum(before.map(width))) &&
            near(dy, sum(rows(above).map((l) => largest(l.map(height))))),
      ),
    );
  }
  for (final box in others.values) {
    if (!references.containsKey(box.id) &&
        !box.id.startsWith(parityTextPrefix)) {
      differences.add(
        ParityDifference(
          box.id,
          ParityDifferenceKind.extra,
          null,
          box,
          dx: 0,
          dy: 0,
        ),
      );
    }
  }
  differences.sort((a, b) => b.delta.compareTo(a.delta));
  return [
    for (final difference in differences)
      if (knockOn || !difference.knockOn) difference,
  ];
}

/// The texts of [reference] and [other] not met on the other side: by
/// their id, the characters and the rank of a text met again.
({List<String> referenceOnly, List<String> otherOnly}) parityTextsApart(
  ParityReport reference,
  ParityReport other,
) {
  final referenceIds = {for (final text in reference.texts) text.id};
  final otherIds = {for (final text in other.texts) text.id};
  return (
    referenceOnly: [
      for (final id in referenceIds)
        if (!otherIds.contains(id)) id,
    ],
    otherOnly: [
      for (final id in otherIds)
        if (!referenceIds.contains(id)) id,
    ],
  );
}

/// Measures the probes of a page and prints its report once stable.
class ParityRecorder {
  /// Creates the recorder of [parity].
  ParityRecorder(this.parity);

  /// The options.
  final PlaygroundParity parity;

  /// The path of the page shown.
  var route = '/';

  /// The size of the window.
  var window = Size.zero;

  final _probes = <String, BuildContext>{};
  final _duplicates = <String>{};
  Timer? _timer;
  String? _last;
  var _same = 0;
  String? _printed;

  /// Starts measuring.
  void start() {
    _timer ??= Timer.periodic(parity.interval, (_) => _check());
  }

  /// Stops measuring.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  /// Registers the probe of [context] as [id]; returns its id in the
  /// report ([id], or `#2`... after it when another probe has it).
  String register(String id, BuildContext context) {
    var key = id;
    var index = 2;
    for (
      var known = _probes[key];
      known != null && !identical(known, context);
      known = _probes[key]
    ) {
      _duplicates.add(id);
      key = '$id#${index++}';
    }
    _probes[key] = context;
    return key;
  }

  /// Forgets the probe [key] of [context].
  void unregister(String key, BuildContext context) {
    if (identical(_probes[key], context)) {
      _probes.remove(key);
    }
  }

  /// The boxes of the probes now, null before the page is laid out.
  ParityReport? measure() {
    final page = _probes[parityPageId]?.findRenderObject();
    if (page is! RenderBox) {
      return null;
    }
    final boxes = <ParityBox>[];
    for (final MapEntry(key: id, value: context) in _probes.entries) {
      if (!context.mounted) {
        continue;
      }
      final box = context.findRenderObject();
      if (box is! RenderBox) {
        continue;
      }
      final offset = identical(box, page)
          ? Offset.zero
          : box.localToGlobal(Offset.zero, ancestor: page);
      boxes.add(
        ParityBox(id, offset.dx, offset.dy, box.size.width, box.size.height),
      );
    }
    boxes.sort((a, b) {
      final byTop = a.y.compareTo(b.y);
      return byTop != 0 ? byTop : a.id.compareTo(b.id);
    });
    final origin = page.localToGlobal(Offset.zero);
    return ParityReport(
      route: route,
      window: window,
      origin: origin,
      boxes: boxes,
      duplicates: _duplicates.toList()..sort(),
      texts: switch (parity.texts) {
        final read? => parityPageTexts(read(), origin, page.size),
        null => const [],
      },
    );
  }

  void _check() {
    final line = measure()?.toLine();
    if (line == null) {
      return;
    }
    if (line == _last) {
      _same++;
    } else {
      _last = line;
      _same = 1;
    }
    if (_same >= parity.stableChecks && line != _printed) {
      _printed = line;
      parity.output(line);
    }
  }
}

/// Measures the probes below it when [parity] is given (nothing
/// otherwise): the frame of the playground, at [route].
class ParityHost extends StatefulWidget {
  /// Creates the host.
  const ParityHost({
    super.key,
    required this.parity,
    required this.route,
    required this.child,
  });

  /// The options of the parity mode, null when off.
  final PlaygroundParity? parity;

  /// The path of the page shown.
  final String route;

  /// The app.
  final Widget child;

  @override
  State<ParityHost> createState() => _ParityHostState();
}

class _ParityHostState extends State<ParityHost> {
  ParityRecorder? _recorder;

  @override
  void initState() {
    super.initState();
    final parity = widget.parity;
    if (parity != null) {
      _recorder = ParityRecorder(parity)..start();
    }
  }

  @override
  void dispose() {
    _recorder?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recorder = _recorder;
    if (recorder == null) {
      return widget.child;
    }
    recorder
      ..route = widget.route
      ..window = MediaQuery.sizeOf(context);
    return _ParityScope(recorder: recorder, path: null, child: widget.child);
  }
}

/// The recorder, and the id of the probe around.
class _ParityScope extends InheritedWidget {
  const _ParityScope({
    required this.recorder,
    required this.path,
    required super.child,
  });

  final ParityRecorder recorder;

  /// The id of the probe around, null above the page.
  final String? path;

  static _ParityScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ParityScope>();

  @override
  bool updateShouldNotify(_ParityScope oldWidget) =>
      recorder != oldWidget.recorder || path != oldWidget.path;
}

/// A box measured in the parity mode, [id] in its report (after the ids
/// of the probes around it); nothing but [child] otherwise.
///
/// The probe of the page is [parityPageId]: the others are measured in
/// it, and the ids of the probes below it start without it.
class ParityProbe extends StatefulWidget {
  /// Creates the probe of [child].
  const ParityProbe(this.id, {super.key, required this.child});

  /// Its name in the probe around it: unique there (a `/` in it is
  /// written `|`).
  final String id;

  /// What is measured.
  final Widget child;

  @override
  State<ParityProbe> createState() => _ParityProbeState();
}

class _ParityProbeState extends State<ParityProbe> {
  ParityRecorder? _recorder;
  String? _key;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _register();
  }

  @override
  void didUpdateWidget(ParityProbe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _register();
    }
  }

  void _register() {
    _unregister();
    final scope = _ParityScope.maybeOf(context);
    if (scope == null) {
      return;
    }
    final id = widget.id.replaceAll('/', '|');
    final path = scope.path;
    final recorder = _recorder = scope.recorder;
    _key = recorder.register(
      path == null || id == parityPageId
          ? id
          : (path.isEmpty ? id : '$path/$id'),
      context,
    );
  }

  void _unregister() {
    final key = _key;
    if (key != null) {
      _recorder?.unregister(key, context);
    }
    _key = null;
    _recorder = null;
  }

  @override
  void dispose() {
    _unregister();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final key = _key;
    final recorder = _recorder;
    if (key == null || recorder == null) {
      return widget.child;
    }
    return _ParityScope(
      recorder: recorder,
      // Below the page, the ids start again.
      path: key == parityPageId ? '' : key,
      child: widget.child,
    );
  }
}
