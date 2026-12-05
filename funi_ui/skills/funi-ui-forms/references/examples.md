# funi_ui forms: more examples

Examples of the [funi-ui-forms](../SKILL.md) skill, written against
`package:funi_ui/funi_ui_material.dart`.

## Choices: a dropdown, radios with an error, chips, a switch

```dart
import 'package:funi_ui/funi_ui_material.dart';

class Preferences extends StatefulWidget {
  const Preferences({super.key});

  @override
  State<Preferences> createState() => _PreferencesState();
}

class _PreferencesState extends State<Preferences> {
  final _formKey = GlobalKey<FormState>();
  final _days = <String>{};
  String? _size;
  var _newsletter = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Country',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'fr', child: Text('France')),
              DropdownMenuItem(value: 'it', child: Text('Italy')),
            ],
            validator: (value) => value == null ? 'Required' : null,
            onChanged: (value) {},
          ),
          // One answer, required: the radios of a group in a form field.
          FormField<String>(
            validator: (value) => value == null ? 'Choose one' : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RadioGroup<String>(
                  groupValue: field.value,
                  onChanged: field.didChange,
                  child: const Column(
                    children: [
                      RadioListTile<String>(
                        value: 'train',
                        title: Text('Train'),
                      ),
                      RadioListTile<String>(value: 'car', title: Text('Car')),
                    ],
                  ),
                ),
                if (field.hasError)
                  Text(
                    field.errorText!,
                    style: theme.textTheme.bodySmall.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final day in const ['Fri', 'Sat', 'Sun'])
                FilterChip(
                  label: Text(day),
                  selected: _days.contains(day),
                  onSelected: (on) => setState(
                    () => on ? _days.add(day) : _days.remove(day),
                  ),
                ),
              for (final size in const ['S', 'M', 'L'])
                ChoiceChip(
                  label: Text(size),
                  selected: _size == size,
                  onSelected: (on) => setState(() => _size = on ? size : null),
                ),
            ],
          ),
          SwitchListTile(
            value: _newsletter,
            onChanged: (value) => setState(() => _newsletter = value),
            title: const Text('Newsletter'),
          ),
          FilledButton(
            onPressed: () => _formKey.currentState!.validate(),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
```

## The fields of an address, filled in by the platform

```dart
import 'package:funi_ui/funi_ui_material.dart';

Widget addressFields() => AutofillGroup(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TextFormField(
        keyboardType: TextInputType.streetAddress,
        autofillHints: const [AutofillHints.streetAddressLine1],
        decoration: const InputDecoration(labelText: 'Street'),
      ),
      Row(
        children: [
          SizedBox(
            width: 120,
            child: TextFormField(
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.postalCode],
              decoration: const InputDecoration(labelText: 'Postal code'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.addressCity],
              decoration: const InputDecoration(labelText: 'City'),
            ),
          ),
        ],
      ),
    ],
  ),
);
```

## A day and a time picked in a dialog

```dart
import 'package:funi_ui/funi_ui_material.dart';

class Arrival extends StatefulWidget {
  const Arrival({super.key});

  @override
  State<Arrival> createState() => _ArrivalState();
}

class _ArrivalState extends State<Arrival> {
  DateTime? _day;
  TimeOfDay? _time;

  Future<void> _pickDay() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: today,
      lastDate: DateUtils.addDaysToDate(today, 60),
      // No Monday.
      selectableDayPredicate: (day) => day.weekday != DateTime.monday,
      helpText: 'Arrival',
    );
    if (day != null && mounted) {
      setState(() => _day = day);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
      // The typed fields: the only way in html, the same in Flutter.
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (time != null && mounted) {
      setState(() => _time = time);
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = _day;
    final dayText = day == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // A read only field showing the value, its button opening the
        // dialog; a new key for a new value (initialValue is read once).
        TextFormField(
          key: ValueKey('day $dayText'),
          initialValue: dayText,
          readOnly: true,
          decoration: InputDecoration(
            labelText: 'Day',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: 'Pick a day',
              icon: const Icon(Icons.calendar_today),
              onPressed: _pickDay,
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: _pickTime,
          child: Text(_time?.format(context) ?? 'Pick a time'),
        ),
      ],
    );
  }
}
```
