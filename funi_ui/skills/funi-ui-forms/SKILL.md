---
name: funi-ui-forms
description: >-
  Use when building inputs and forms in a funi app with package:funi_ui
  (funi_ui_material.dart): TextField, TextEditingController,
  InputDecoration and its borders, keyboard types and AutofillHints,
  AutofillGroup, Form, GlobalKey<FormState>, TextFormField, FormField,
  validators and AutovalidateMode, Checkbox, Switch, RadioGroup and Radio,
  CheckboxListTile, SwitchListTile, RadioListTile, FilterChip, ChoiceChip,
  DropdownButtonFormField, DropdownMenu, showDatePicker, showTimePicker,
  TimeOfDay and MaterialLocalizations date formats. Covers what the html
  renderer draws with the browser's own fields and what funi does not have
  (Slider, FocusNode, input formatters, showDialog).
---

# funi_ui forms

The fields of a funi app have Flutter's names and contracts: a
`TextField` with its controller and its `InputDecoration`, a `Form` with a
key, validators, `save` and `reset`, the Material toggles, dropdowns and
pickers. Flutter draws them itself; html uses the fields of the browser
(`<input>`, `<textarea>`, `<select>`, `<dialog>`) dressed as Material 3, so
the keyboard, the autofill and the accessibility are the platform's.

```dart
import 'package:funi_ui/funi_ui_material.dart';

class ContactForm extends StatefulWidget {
  const ContactForm({super.key, required this.onSend});

  final void Function(String name, String email) onSend;

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final _formKey = GlobalKey<FormState>();
  String? _name;
  String? _email;

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  void _send() {
    final form = _formKey.currentState!;
    if (form.validate()) {
      form.save();
      widget.onSend(_name!, _email!);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
          validator: _required,
          onSaved: (value) => _name = value?.trim(),
        ),
        const SizedBox(height: 16),
        TextFormField(
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.mail_outlined),
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              _required(value) ??
              (value!.contains('@') ? null : 'Not an email address'),
          onSaved: (value) => _email = value?.trim(),
          onFieldSubmitted: (_) => _send(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            FilledButton(onPressed: _send, child: const Text('Send')),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => _formKey.currentState!.reset(),
              child: const Text('Reset'),
            ),
          ],
        ),
      ],
    ),
  );
}
```

## Guidelines

### Setup

* The packages are not on pub.dev: the shared app package depends on
  `funi_ui` by git (`url: https://github.com/tekaly/funi`, `path: funi_ui`).
  Everything here comes with `package:funi_ui/funi_ui_material.dart`.

### Text fields

* `TextField(controller:, decoration:, keyboardType:, textInputAction:,
  textCapitalization:, style:, textAlign:, autofocus:, obscureText:,
  autocorrect:, maxLines:, minLines:, maxLength:, onChanged:,
  onEditingComplete:, onSubmitted:, enabled:, readOnly:, autofillHints:)`.
  No `focusNode`, `inputFormatters`, `onTap`, `cursorColor`,
  `textAlignVertical`, `expands`: validate or clean the text in `onChanged`
  or in a validator.
* A `TextEditingController` belongs to a `State`: create it once, dispose
  of it. It is a `ValueNotifier<TextEditingValue>` (`text`, `selection`,
  `clear()`): listen to it with a `ListenableBuilder`. Without a
  controller the field keeps its own text and tells it in `onChanged`.
* Several lines: `maxLines: null` (grows) or `minLines` and `maxLines`.
  `maxLength` shows a counter and limits the text.
* Give each field of a person's data its `keyboardType` and its
  `autofillHints` (`AutofillHints.email`, `givenName`, `postalCode`,
  `newPassword`...: Flutter's constants), and wrap the fields of one
  record in an `AutofillGroup`: the `<form>` and the `autocomplete`
  attributes in html, what a password manager and a phone keyboard read.
* `InputDecoration(labelText:, hintText:, helperText:, errorText:,
  prefixIcon:, suffixIcon:, counterText:, filled:, fillColor:, border:,
  enabledBorder:, focusedBorder:, errorBorder:, isDense:, contentPadding:,
  floatingLabelBehavior:, enabled:)` and its styles and colors. Borders:
  `UnderlineInputBorder` (the default), `OutlineInputBorder`,
  `InputBorder.none`. No `prefix`, `suffix`, `prefixText`, `label` widget,
  `icon`, `errorMaxLines`: the helper and the error are one line.
* A theme for all the fields: `ThemeData(inputDecorationTheme:
  InputDecorationThemeData(...))`.

### Forms

* `Form(key: GlobalKey<FormState>(), child: ...)`: `validate()` shows the
  errors and tells whether there are none, `save()` calls each `onSaved`,
  `reset()` puts the initial values back. The key is a field of the
  `State`, never created in `build`.
* `TextFormField` is a `TextField` in a form: `validator`, `onSaved`,
  `initialValue` or `controller` (not both), `forceErrorText`,
  `onFieldSubmitted`. It is not const.
* `AutovalidateMode.onUserInteraction` (on the form or on a field) shows
  an error once the field was changed; `disabled` waits for `validate()`.
* Another kind of value in the form: `FormField<T>(initialValue:,
  validator:, onSaved:, builder: (field) => ...)`; the builder draws the
  input and its error from `field.value`, `field.didChange(value)`,
  `field.hasError`, `field.errorText`.
* `DropdownButtonFormField<T>(items: [DropdownMenuItem(value:, child:)],
  initialValue:, onChanged:, decoration:, validator:, isExpanded:)` is a
  list in a form. `onChanged` is required; null disables it.
* A text shown again with another value (a field holding a picked date)
  needs a new `key` when the value changes: `initialValue` is read once.

### Toggles and choices

* `Checkbox(value:, onChanged:)`, `Switch(value:, onChanged:)`: the value
  is yours, set it in `onChanged`; a null `onChanged` disables.
* Radios: one `RadioGroup<T>(groupValue:, onChanged:, child:)` around the
  `Radio<T>(value:)` or `RadioListTile<T>(value:, title:)` of a question.
  A radio has no `groupValue` nor `onChanged` of its own, and belongs to
  the nearest group above it.
* `CheckboxListTile`, `SwitchListTile`, `RadioListTile`: the whole row
  toggles. Prefer them on a phone: a bare `Checkbox` is a small target.
* `FilterChip(label:, selected:, onSelected:)` for several answers,
  `ChoiceChip(label:, selected:, onSelected:)` for one. No `ActionChip`,
  `InputChip`, plain `Chip`.
* `DropdownMenu<T>(dropdownMenuEntries: [DropdownMenuEntry(value:,
  label:)], label:, initialSelection:, onSelected:, enableFilter:,
  width:, expandedInsets:, controller:, errorText:)` is Material 3's
  menu, outside a form. Its `label` is a widget, a `DropdownMenuEntry`
  label a string.

### Pickers

* `showDatePicker(context:, firstDate:, lastDate:, initialDate:,
  selectableDayPredicate:, helpText:, initialDatePickerMode:)` and
  `showTimePicker(context:, initialTime:, initialEntryMode:, helpText:)`
  return a future of the value, null when dismissed. Check `mounted`
  before the `setState` that follows.
* They need the `context` of a widget below the `MaterialApp`, built by a
  renderer.
* Write a picked value with the locale: `time.format(context)`,
  `MaterialLocalizations.of(context).formatMediumDate(day)` (also
  `formatShortDate`, `formatFullDate`, `formatMonthYear`,
  `formatCompactDate`). `DateUtils.isSameDay`, `dateOnly`, `addDaysToDate`
  compare and move days.
* There is no `showDialog`, bottom sheet nor snack bar: ask a confirmation
  in the page (a row of buttons shown by a state), tell a result in the
  page.

### What differs between the renderers

* html fields are the browser's: its caret, selection, spell check,
  autofill dropdown and, on a phone, its keyboard and its list picker for
  the dropdowns. Do not design on Flutter's exact text field behavior
  (selection handles, magnifier, toolbar).
* In html the time picker is the two typed fields whatever
  `initialEntryMode` says (no dial), and the date picker the portrait
  calendar. Start Flutter's with `TimePickerEntryMode.input` to get the
  same in both.
* Give a `DropdownMenuItem` a `Text` child and a `DropdownMenuEntry` a
  plain label: on a phone html shows the list of the browser, the texts
  only. Do not count on `onChanged` for a pick of the item already
  selected (Flutter calls it, html does not).
* Only the first of the `autofillHints` of a field is used in html.
* The counter of `maxLength` counts code points in html, grapheme
  clusters in Flutter: they differ on some emojis.
* A button, a toggle or a chip keeps a 48px tap target in html, as
  Flutter on a phone: do not lay them out tighter for a desktop.

## Examples

### A field of its own with a controller

```dart
import 'package:funi_ui/funi_ui_material.dart';

class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, child) => TextField(
      controller: _controller,
      keyboardType: TextInputType.webSearch,
      textInputAction: TextInputAction.search,
      onSubmitted: widget.onSearch,
      decoration: InputDecoration(
        hintText: 'Search',
        prefixIcon: const Icon(Icons.search),
        // A clear button once there is a text.
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  widget.onSearch('');
                },
              ),
        filled: true,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
      ),
    ),
  );
}
```

### More examples

[references/examples.md](references/examples.md):
* choices: a dropdown, radios with an error, chips, a switch
* the fields of an address, filled in by the platform
* a day and a time picked in a dialog

## Common mistakes

* `The named parameter 'groupValue' isn't defined` on a `Radio` or a
  `RadioListTile`: the group value and `onChanged` are on the `RadioGroup`
  around them.
* `The named parameter 'value' isn't defined` on a
  `DropdownButtonFormField`: it is `initialValue`.
* A `TextFormField` in a `const` list does not compile: it is not const.
* A text field in a `Row` without a width: wrap it in an `Expanded` or a
  `SizedBox` (an error in Flutter, a default width in html).
* A field showing a picked value keeps the old one: `initialValue` is read
  once. Change its `key` with the value, or use a controller.
* `validate()` on a null `currentState`: the key is created in `build`, or
  the `Form` is not built yet.
* A picker throws a `FlutterError` about its context: the context is not
  one of a widget shown by a renderer (a test of the shared package
  calling it directly).
* `inputFormatters`, `FocusNode`, `Slider`, `SegmentedButton`,
  `showDialog` do not compile: funi has none of them yet.

## More

* [funi-ui-app](../funi-ui-app/SKILL.md): the widgets, the buttons and
  their styles; [funi-ui-theme](../funi-ui-theme/SKILL.md):
  `inputDecorationTheme`, `checkboxTheme`, `switchTheme`;
  [funi-ui-l10n](../funi-ui-l10n/SKILL.md): the language of the pickers
  and of the dates.
* `doc/design.md` (the inputs, the differences between the renderers) of
  https://github.com/tekaly/funi.
