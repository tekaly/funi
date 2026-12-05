import 'form.dart';
import 'foundation.dart';
import 'input_decoration.dart';
import 'painting.dart';
import 'primitives.dart';
import 'text_input.dart';

/// A [TextField] in a [Form], as a Flutter `TextFormField`: its text is
/// the value of a [FormField], validated, saved and reset with the form.
class TextFormField extends FormField<String> {
  /// Creates a text form field; [initialValue] or the text of
  /// [controller], not both.
  TextFormField({
    super.key,
    this.controller,
    String? initialValue,
    InputDecoration? decoration = const InputDecoration(),
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextStyle? style,
    TextAlign textAlign = TextAlign.start,
    bool autofocus = false,
    bool obscureText = false,
    bool autocorrect = true,
    int? maxLines = 1,
    int? minLines,
    int? maxLength,
    ValueChanged<String>? onChanged,
    VoidCallback? onEditingComplete,
    ValueChanged<String>? onFieldSubmitted,
    super.onSaved,
    super.validator,
    super.forceErrorText,
    bool? enabled,
    bool readOnly = false,
    Iterable<String> autofillHints = const <String>[],
    super.autovalidateMode,
  }) : assert(initialValue == null || controller == null),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         enabled: enabled ?? decoration?.enabled ?? true,
         builder: (field) {
           final state = field as _TextFormFieldState;
           final effectiveDecoration = (decoration ?? const InputDecoration())
               .copyWith(errorText: field.errorText);
           return TextField(
             controller: state._effectiveController,
             decoration: effectiveDecoration,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             textCapitalization: textCapitalization,
             style: style,
             textAlign: textAlign,
             autofocus: autofocus,
             obscureText: obscureText,
             autocorrect: autocorrect,
             maxLines: maxLines,
             minLines: minLines,
             maxLength: maxLength,
             onChanged: (value) {
               field.didChange(value);
               onChanged?.call(value);
             },
             onEditingComplete: onEditingComplete,
             onSubmitted: onFieldSubmitted,
             enabled: enabled ?? decoration?.enabled ?? true,
             readOnly: readOnly,
             autofillHints: autofillHints,
           );
         },
       );

  /// The text of the field; null, the field keeps its own.
  final TextEditingController? controller;

  @override
  FormFieldState<String> createState() => _TextFormFieldState();
}

class _TextFormFieldState extends FormFieldState<String> {
  TextEditingController? _controller;

  TextEditingController get _effectiveController =>
      _textFormField.controller ?? _controller!;

  TextFormField get _textFormField => widget as TextFormField;

  @override
  void initState() {
    super.initState();
    if (_textFormField.controller == null) {
      _controller = TextEditingController(text: widget.initialValue);
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(FormField<String> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldController = (oldWidget as TextFormField).controller;
    final controller = _textFormField.controller;
    if (oldController == controller) {
      return;
    }
    (oldController ?? _controller)?.removeListener(_handleControllerChanged);
    if (controller == null) {
      _controller = TextEditingController(text: oldController?.text);
    } else {
      setValue(controller.text);
      _controller?.dispose();
      _controller = null;
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_effectiveController.text != value) {
      _effectiveController.text = value ?? '';
    }
  }

  @override
  void reset() {
    // Before super.reset(): the controller listener sees the new text.
    _effectiveController.text = widget.initialValue ?? '';
    super.reset();
  }

  void _handleControllerChanged() {
    // The controller changed by code: the field follows.
    if (_effectiveController.text != value) {
      didChange(_effectiveController.text);
    }
  }
}
