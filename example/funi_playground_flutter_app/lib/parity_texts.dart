/// The texts of the parity mode as Flutter lays them out (a
/// [ParityTextReader] for [PlaygroundParity.fromUri]).
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart' as r;
import 'package:flutter/widgets.dart' as w;
import 'package:funi_playground/parity.dart';
import 'package:material_ui/material_ui.dart' as m;

/// The paragraphs Flutter paints now, in the order of its render trees:
/// their boxes in the window as painted (a floating label scaled), as
/// wide as the glyphs of their line (a paragraph stretched by its parent
/// or not, the same), as the paragraph when they wrap (the room they
/// fill) or an ellipsis or a line count cuts them, as high as their
/// lines.
///
/// Left out: what a render object does not paint ([r.RenderObject.paintsChild]:
/// an offstage or a transparent subtree), the hidden children of an indexed
/// stack (the other entries of a dropdown button), the entries a
/// [m.DropdownMenu] lays out only to find its width.
List<ParityBox> flutterParityTexts() {
  final unpainted = _measuredOnly();
  final texts = <ParityBox>[];
  void visit(r.RenderObject object) {
    if (unpainted.contains(object)) {
      return;
    }
    if (object is r.RenderParagraph) {
      if (object.attached && object.hasSize) {
        final plain = object.text.toPlainText();
        var left = 0.0;
        var right = object.size.width;
        final glyphs = object.getBoxesForSelection(
          r.TextSelection(baseOffset: 0, extentOffset: plain.length),
        );
        final lines = parityLineCount(
          [for (final box in glyphs) box.top],
          [for (final box in glyphs) box.bottom],
        );
        if (lines == 1 && !object.didExceedMaxLines) {
          left = glyphs.map((box) => box.left).reduce(math.min);
          right = glyphs.map((box) => box.right).reduce(math.max);
        }
        final topLeft = object.localToGlobal(r.Offset(left, 0));
        final bottomRight = object.localToGlobal(
          r.Offset(right, object.size.height),
        );
        texts.add(
          ParityBox(
            plain,
            topLeft.dx,
            topLeft.dy,
            bottomRight.dx - topLeft.dx,
            bottomRight.dy - topLeft.dy,
          ),
        );
      }
      return;
    }
    if (object is r.RenderIndexedStack) {
      final shown = object.index;
      var index = 0;
      object.visitChildren((child) {
        if (index++ == shown) {
          visit(child);
        }
      });
      return;
    }
    object.visitChildren((child) {
      if (object.paintsChild(child)) {
        visit(child);
      }
    });
  }

  for (final view in r.RendererBinding.instance.renderViews) {
    view.visitChildren(visit);
  }
  return texts;
}

/// The render objects laid out but never painted: the menu entries of each
/// [m.DropdownMenu], children of its body after its text field (a
/// [m.TextField] a few levels down its first child).
Set<r.RenderObject> _measuredOnly() {
  final measured = <r.RenderObject>{};
  // A text field in the first levels of [element] (its body is far
  // deeper: 20 levels).
  bool isTextField(w.Element element, [int depth = 0]) {
    if (element.widget is m.TextField) {
      return true;
    }
    var found = false;
    if (depth < 6) {
      element.visitChildren(
        (child) => found = found || isTextField(child, depth + 1),
      );
    }
    return found;
  }

  void visit(w.Element element, bool inDropdownMenu) {
    if (inDropdownMenu && element is w.MultiChildRenderObjectElement) {
      final children = <w.Element>[];
      element.visitChildren(children.add);
      if (children.length > 1 && isTextField(children.first)) {
        for (final entry in children.skip(1)) {
          final object = entry.renderObject;
          if (object != null) {
            measured.add(object);
          }
        }
        visit(children.first, inDropdownMenu);
        return;
      }
    }
    final dropdownMenu = inDropdownMenu || element.widget is m.DropdownMenu;
    element.visitChildren((child) => visit(child, dropdownMenu));
  }

  final root = w.WidgetsBinding.instance.rootElement;
  if (root != null) {
    visit(root, false);
  }
  return measured;
}
