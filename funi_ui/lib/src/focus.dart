import 'foundation.dart';

/// The focus of a keyboard on one control, as a Flutter `FocusNode`: give
/// it to a button ([requestFocus]), know whether it has it ([hasFocus]),
/// be told when that changes (a listener).
///
/// Make it in a `State`, give it to the `focusNode` of a button, an
/// `IconButton` or an `InkWell`, and [dispose] it with the state. One
/// node is for one control at a time.
///
/// ```dart
/// final _next = FocusNode();
/// // in build:
/// TextButton(focusNode: _next, onPressed: ..., child: const Text('Next'))
/// // when the button before it is turned off:
/// _next.requestFocus();
/// ```
///
/// Flutter: a `FocusNode`. jaspr: the element of the control (`focus()`,
/// `document.activeElement`). A control that cannot be pressed is not
/// given the focus. A listener is told when the focus comes or goes by a
/// key, a pointer or code; a browser does not say when a control loses it
/// by being turned off or removed ([hasFocus] is right all the same).
class FocusNode with ChangeNotifier {
  /// Creates a focus node, [debugLabel] naming it in Flutter's focus tree.
  FocusNode({this.debugLabel});

  /// A name for debugging.
  final String? debugLabel;

  /// What the renderers gave it, the last one first asked.
  final _attachments = <FuniFocusAttachment>[];

  /// Asked for the focus with no control yet.
  var _wanted = false;

  FuniFocusAttachment? get _attachment =>
      _attachments.isEmpty ? null : _attachments.last;

  /// Whether its control, or something in it, has the focus. False while
  /// no control has the node.
  bool get hasFocus => _attachment?.hasFocus ?? false;

  /// Whether its control itself has the focus.
  bool get hasPrimaryFocus => _attachment?.hasPrimaryFocus ?? false;

  /// Gives the focus to its control: the keys go to it, and to the
  /// `CallbackShortcuts` around it. Asked before a control has the node,
  /// it is given when one does. Nothing for a control that cannot be
  /// pressed, or in an `ExcludeFocus`.
  void requestFocus() {
    final attachment = _attachment;
    if (attachment == null) {
      _wanted = true;
    } else {
      attachment.requestFocus();
    }
  }

  /// Takes the focus away from its control, if it has it: no control has
  /// the focus then.
  void unfocus() {
    _wanted = false;
    _attachment?.unfocus();
  }

  void _changed() => notifyListeners();

  /// Frees the node: call it from the `dispose` of the state that made
  /// it. Not to be used after.
  @override
  void dispose() {
    _wanted = false;
    for (final attachment in List.of(_attachments)) {
      attachment.nodeDisposed();
    }
    _attachments.clear();
    super.dispose();
  }
}

/// What a renderer gives a [FocusNode] for the control that has it
/// (`package:funi_ui/funi_ui_renderer.dart`).
abstract interface class FuniFocusAttachment {
  /// Whether the control, or something in it, has the focus.
  bool get hasFocus;

  /// Whether the control itself has the focus.
  bool get hasPrimaryFocus;

  /// Gives the focus to the control, when it can take it.
  void requestFocus();

  /// Takes the focus away from the control, if it has it.
  void unfocus();

  /// The node is disposed: frees what was made for it.
  void nodeDisposed();
}

/// A renderer gives [attachment] to [node]: its control is there. A focus
/// asked for before is asked of it now.
void funiAttachFocusNode(FocusNode node, FuniFocusAttachment attachment) {
  node._attachments.add(attachment);
  if (node._wanted) {
    node._wanted = false;
    attachment.requestFocus();
  }
}

/// A renderer takes [attachment] back from [node]: its control is gone,
/// or has another node.
void funiDetachFocusNode(FocusNode node, FuniFocusAttachment attachment) {
  node._attachments.remove(attachment);
}

/// A renderer tells the listeners of [node] that its focus changed.
void funiFocusNodeChanged(FocusNode node) => node._changed();
