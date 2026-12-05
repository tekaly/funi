import 'package:meta/meta.dart';

import 'foundation.dart';
import 'framework.dart';

/// When the fields of a form check their value, as a Flutter
/// `AutovalidateMode`.
enum AutovalidateMode {
  /// Only on `FormState.validate` (or `FormFieldState.validate`).
  disabled,

  /// At each build.
  always,

  /// At each build once the user changed the value.
  onUserInteraction,
}

/// Checks a [value]: an error message, or null when it is valid, as a
/// Flutter `FormFieldValidator`.
typedef FormFieldValidator<T> = String? Function(T? value);

/// Receives the value of a field on `FormState.save`, as a Flutter
/// `FormFieldSetter`.
typedef FormFieldSetter<T> = void Function(T? newValue);

/// Builds the widget of a field, given its state, as a Flutter
/// `FormFieldBuilder`.
typedef FormFieldBuilder<T> = Widget Function(FormFieldState<T> field);

/// A group of [FormField]s (a `TextFormField`...) saved, reset and
/// validated together, as a Flutter `Form`: reach its [FormState] with a
/// `GlobalKey<FormState>` or [Form.of].
class Form extends StatefulWidget {
  /// Creates a form.
  const Form({
    super.key,
    required this.child,
    this.onChanged,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  /// The widget below this widget in the tree, holding the fields.
  final Widget child;

  /// Called when a field changes.
  final VoidCallback? onChanged;

  /// When the fields check their value (a field's own mode wins).
  final AutovalidateMode autovalidateMode;

  /// The state of the nearest form above [context], or null.
  static FormState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FormScope>()?.formState;

  /// The state of the nearest form above [context].
  static FormState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'Form.of() called with no Form above the context');
    return state!;
  }

  @override
  FormState createState() => FormState();
}

/// The state of a [Form]: [save], [reset] and [validate] its fields.
class FormState extends State<Form> {
  final _fields = <FormFieldState<dynamic>>{};
  var _generation = 0;

  void _register(FormFieldState<dynamic> field) => _fields.add(field);

  void _unregister(FormFieldState<dynamic> field) => _fields.remove(field);

  void _fieldDidChange() {
    widget.onChanged?.call();
    _forceRebuild();
  }

  void _forceRebuild() {
    setState(() {
      _generation++;
    });
  }

  /// Calls the `onSaved` of each field.
  void save() {
    for (final field in _fields) {
      field.save();
    }
  }

  /// Resets each field to its initial value, without errors.
  void reset() {
    for (final field in _fields) {
      field.reset();
    }
    _fieldDidChange();
  }

  /// Validates each field (their errors show): whether all are valid.
  bool validate() {
    _forceRebuild();
    var valid = true;
    for (final field in _fields) {
      valid = field.validate() && valid;
    }
    return valid;
  }

  @override
  Widget build(BuildContext context) =>
      _FormScope(formState: this, generation: _generation, child: widget.child);
}

class _FormScope extends InheritedWidget {
  const _FormScope({
    required super.child,
    required this.formState,
    required this.generation,
  });

  final FormState formState;

  /// Changes when the form rebuilds its fields.
  final int generation;

  @override
  bool updateShouldNotify(_FormScope oldWidget) =>
      generation != oldWidget.generation;
}

/// A field of a [Form] holding a value of type [T], as a Flutter
/// `FormField`: its [builder] shows the value and the error of its
/// [FormFieldState].
class FormField<T> extends StatefulWidget {
  /// Creates a field.
  const FormField({
    super.key,
    required this.builder,
    this.onSaved,
    this.forceErrorText,
    this.validator,
    this.initialValue,
    this.enabled = true,
    this.autovalidateMode,
  });

  /// Builds the widget of the field.
  final FormFieldBuilder<T> builder;

  /// Called with the value on `FormState.save`.
  final FormFieldSetter<T>? onSaved;

  /// An error shown whatever the value (a server error...).
  final String? forceErrorText;

  /// Checks the value.
  final FormFieldValidator<T>? validator;

  /// The value before any change, and after a reset.
  final T? initialValue;

  /// Whether the field takes input (a disabled field is not validated).
  final bool enabled;

  /// When the field checks its value; null: that of the form.
  final AutovalidateMode? autovalidateMode;

  @override
  FormFieldState<T> createState() => FormFieldState<T>();
}

/// The state of a [FormField]: its [value] and its [errorText].
class FormFieldState<T> extends State<FormField<T>> {
  T? _value;
  String? _errorText;
  var _hasInteractedByUser = false;
  FormState? _form;

  /// The current value.
  T? get value => _value;

  /// The error of the last validation, or [FormField.forceErrorText].
  String? get errorText => widget.forceErrorText ?? _errorText;

  /// Whether [errorText] is not null.
  bool get hasError => errorText != null;

  /// Whether the user changed the value since the last reset.
  bool get hasInteractedByUser => _hasInteractedByUser;

  /// Whether the value passes the validator (without showing its error).
  bool get isValid =>
      widget.forceErrorText == null && widget.validator?.call(_value) == null;

  /// Calls [FormField.onSaved] with the value.
  void save() => widget.onSaved?.call(value);

  /// Back to the initial value, without error.
  @mustCallSuper
  void reset() {
    setState(() {
      _value = widget.initialValue;
      _hasInteractedByUser = false;
      _errorText = null;
    });
    _form?._fieldDidChange();
  }

  /// Checks the value (its error shows): whether it is valid.
  bool validate() {
    setState(_validate);
    return !hasError;
  }

  void _validate() {
    if (widget.forceErrorText != null) {
      _errorText = widget.forceErrorText;
      return;
    }
    _errorText = widget.validator?.call(_value);
  }

  /// Changes the value, as the user did (the form is told).
  @mustCallSuper
  void didChange(T? value) {
    setState(() {
      _value = value;
      _hasInteractedByUser = true;
    });
    _form?._fieldDidChange();
  }

  /// Changes the value without telling the form nor rebuilding.
  @protected
  void setValue(T? value) {
    _value = value;
  }

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void dispose() {
    _form?._unregister(this);
    _form = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = Form.maybeOf(context);
    if (!identical(form, _form)) {
      _form?._unregister(this);
      _form = form;
    }
    form?._register(this);
    if (widget.enabled) {
      final mode =
          widget.autovalidateMode ??
          form?.widget.autovalidateMode ??
          AutovalidateMode.disabled;
      switch (mode) {
        case AutovalidateMode.always:
          _validate();
        case AutovalidateMode.onUserInteraction:
          if (_hasInteractedByUser) {
            _validate();
          }
        case AutovalidateMode.disabled:
          break;
      }
    }
    return widget.builder(this);
  }
}
