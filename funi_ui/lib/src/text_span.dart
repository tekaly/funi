import 'package:meta/meta.dart';

import 'gestures.dart';
import 'painting.dart';

/// A part of a rich text, as a Flutter `InlineSpan`: only [TextSpan].
///
/// Sealed: a renderer switches over the spans with no default case.
@immutable
sealed class InlineSpan {
  const InlineSpan({this.style});

  /// The style of the span and of its children (only its non null fields,
  /// the others are inherited).
  final TextStyle? style;

  /// The text of the span and of its children, without the styles.
  String toPlainText() {
    final buffer = StringBuffer();
    computeToPlainText(buffer);
    return buffer.toString();
  }

  /// Writes the text of the span and of its children in [buffer].
  void computeToPlainText(StringBuffer buffer);
}

/// A run of text with a style and children, as a Flutter `TextSpan`: the
/// content of `Text.rich`. A [recognizer] makes it a link.
class TextSpan extends InlineSpan {
  /// Creates a text span.
  const TextSpan({this.text, this.children, super.style, this.recognizer});

  /// The text before the [children].
  final String? text;

  /// The spans after [text], in its style.
  final List<InlineSpan>? children;

  /// Recognizes a tap on the text of this span (not on its children): a
  /// link (Flutter: a link node in the semantics tree, the click cursor;
  /// html: a `role=link` element, focusable, opened by Enter).
  final GestureRecognizer? recognizer;

  @override
  void computeToPlainText(StringBuffer buffer) {
    final text = this.text;
    if (text != null) {
      buffer.write(text);
    }
    for (final child in children ?? const <InlineSpan>[]) {
      child.computeToPlainText(buffer);
    }
  }

  @override
  String toString() => 'TextSpan(${toPlainText()})';
}
