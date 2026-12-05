import 'form.dart';
import 'foundation.dart';
import 'framework.dart';
import 'input_decoration.dart';
import 'painting.dart';
import 'primitives.dart';

/// A dropdown in a [Form], as a Flutter `DropdownButtonFormField`: the
/// selected item of [items] in an [InputDecoration] (label, helper, error,
/// border), a tap opens the list. Its value is validated, saved and reset
/// with the form.
///
/// In Flutter the list is Flutter's menu. In html a transparent `<select>`
/// over the field keeps the focus, the value and the keys; a press opens a
/// menu drawn as Flutter's (the canvas color, elevation 8, the items in the
/// style of the field, 48 high), under the field (not over it, as
/// Flutter's); on a phone or a tablet (a coarse pointer) or in a browser
/// without popovers, the list of the browser (its picker).
class DropdownButtonFormField<T> extends FormField<T> {
  /// Creates a dropdown form field.
  DropdownButtonFormField({
    super.key,
    required List<DropdownMenuItem<T>>? items,
    super.initialValue,
    Widget? hint,
    Widget? disabledHint,
    required this.onChanged,
    TextStyle? style,
    Widget? icon,
    Color? iconDisabledColor,
    Color? iconEnabledColor,
    double iconSize = 24,
    bool isExpanded = false,
    bool autofocus = false,
    InputDecoration? decoration,
    super.onSaved,
    super.validator,
    super.forceErrorText,
    super.autovalidateMode,
  }) : assert(
         items == null ||
             items.isEmpty ||
             initialValue == null ||
             items.where((item) => item.value == initialValue).length == 1,
         'There should be exactly one item with the value $initialValue',
       ),
       decoration = decoration ?? const InputDecoration(),
       super(
         builder: (field) {
           final state = field as _DropdownButtonFormFieldState<T>;
           return RawDropdownField(
             items: items,
             value: state.value,
             hint: hint,
             disabledHint: disabledHint,
             onChanged: onChanged == null
                 ? null
                 : (value) => state.didChange(value as T?),
             decoration: (decoration ?? const InputDecoration()).copyWith(
               errorText: field.errorText,
             ),
             style: style,
             icon: icon,
             iconDisabledColor: iconDisabledColor,
             iconEnabledColor: iconEnabledColor,
             iconSize: iconSize,
             isExpanded: isExpanded,
             autofocus: autofocus,
           );
         },
       );

  /// Called with the value of the item the user picks; null disables the
  /// field.
  final ValueChanged<T?>? onChanged;

  /// The label, helper, error, icons and border of the field.
  final InputDecoration decoration;

  @override
  FormFieldState<T> createState() => _DropdownButtonFormFieldState<T>();
}

class _DropdownButtonFormFieldState<T> extends FormFieldState<T> {
  DropdownButtonFormField<T> get _field => widget as DropdownButtonFormField<T>;

  @override
  void didChange(T? value) {
    super.didChange(value);
    _field.onChanged?.call(value);
  }

  @override
  void didUpdateWidget(FormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Flutter: a new initial value is the value.
    if (oldWidget.initialValue != widget.initialValue) {
      setValue(widget.initialValue);
    }
  }

  @override
  void reset() {
    super.reset();
    _field.onChanged?.call(value);
  }
}
