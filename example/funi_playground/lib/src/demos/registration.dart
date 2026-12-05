import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// A registration form as an event app needs one (the festenao forms): a
/// contact and an address the platform fills in ([AutofillGroup], the
/// autofill hints of each field), a date typed or picked
/// ([showDatePicker]), dropdowns, a day and a time of arrival picked
/// ([showDatePicker] on the days of the event, [showTimePicker]), a
/// question with one answer (radio tiles, with a free "other"), questions
/// with several (filter chips, checkbox tiles), a number with presets,
/// switches, a consent asked only when health data is given, and a recap
/// of what is sent.
class RegistrationFormDemo extends StatefulWidget {
  /// Creates the demo.
  const RegistrationFormDemo({super.key});

  @override
  State<RegistrationFormDemo> createState() => _RegistrationFormDemoState();
}

/// The days of the event and the meals served each day.
const _dayMeals = {
  'fri': ['dinner'],
  'sat': ['lunch', 'dinner'],
  'sun': ['lunch'],
};

/// The dates of the days of the event (a fictional one).
final _eventDays = {
  'fri': DateTime(2027, 7, 9),
  'sat': DateTime(2027, 7, 10),
  'sun': DateTime(2027, 7, 11),
};

/// The first day of a date of birth.
final _birthdayFirst = DateTime(1900);

/// [day] as the date of birth is typed: `2027-07-09`.
String _isoDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

const _sizes = ['S', 'M', 'L', 'XL'];

/// The answers to the number of guests.
const _guestPresets = [0, 1, 2, 3, 4];
const _maxGuests = 6;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _phonePattern = RegExp(r'^\+?[0-9 ().-]{6,}$');
final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

class _RegistrationFormDemoState extends State<RegistrationFormDemo> {
  final _formKey = GlobalKey<FormState>();

  /// The text answers, as the form saves them.
  final _saved = <String, String>{};
  final _guests = TextEditingController(text: '0');
  final _birthday = TextEditingController();
  DateTime? _arrivalDay;
  TimeOfDay? _arrivalTime;
  String? _country;
  String? _role;
  String? _size;
  String? _transport;
  final _days = <String>{};
  final _meals = <String>{};
  final _diets = <String>{};
  final _tasks = <String>{};
  var _health = '';
  var _schedule = true;
  var _sharePhone = false;

  /// Whether the last submit found errors.
  var _failed = false;

  /// What the last submit sent: labels and values.
  List<(String, String)>? _recap;

  @override
  void dispose() {
    _guests.dispose();
    _birthday.dispose();
    super.dispose();
  }

  FormFieldSetter<String> _save(String key) =>
      (value) => _saved[key] = (value ?? '').trim();

  void _toggle(Set<String> values, String value, bool on) => setState(() {
    if (on) {
      values.add(value);
    } else {
      values.remove(value);
    }
  });

  void _toggleDay(String day, bool on) => setState(() {
    if (on) {
      _days.add(day);
    } else {
      _days.remove(day);
      // Its meals go with it, and the arrival on it.
      _meals.removeWhere((meal) => meal.startsWith('$day-'));
      if (DateUtils.isSameDay(_arrivalDay, _eventDays[day])) {
        _arrivalDay = null;
      }
    }
  });

  /// The calendar of the date of birth: from the date typed, else its year
  /// first.
  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final typed = _birthday.text.trim();
    var initial = _datePattern.hasMatch(typed)
        ? DateTime.tryParse(typed)
        : null;
    if (initial != null &&
        (initial.isBefore(_birthdayFirst) || initial.isAfter(now))) {
      initial = null;
    }
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _birthdayFirst,
      lastDate: now,
      initialDatePickerMode: initial == null
          ? DatePickerMode.year
          : DatePickerMode.day,
      helpText: context.l10n.regBirthday,
    );
    if (day != null) {
      _birthday.text = _isoDay(day);
    }
  }

  /// The calendar of the arrival: the days of the event, those chosen when
  /// there are.
  Future<void> _pickArrivalDay() async {
    final chosen = [
      for (final MapEntry(key: id, value: day) in _eventDays.entries)
        if (_days.contains(id)) day,
    ];
    bool selectable(DateTime day) =>
        chosen.isEmpty || chosen.any((one) => DateUtils.isSameDay(one, day));
    final current = _arrivalDay;
    final day = await showDatePicker(
      context: context,
      initialDate: current != null && selectable(current)
          ? current
          : chosen.firstOrNull ?? _eventDays['fri'],
      firstDate: _eventDays['fri']!,
      lastDate: _eventDays['sun']!,
      selectableDayPredicate: selectable,
      helpText: context.l10n.regArrivalDayHelp,
    );
    if (day != null) {
      setState(() => _arrivalDay = day);
    }
  }

  /// The time of arrival, typed in two fields (the only way in html; the
  /// same on Flutter, for the comparison).
  Future<void> _pickArrivalTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _arrivalTime ?? const TimeOfDay(hour: 18, minute: 0),
      initialEntryMode: TimePickerEntryMode.input,
      helpText: context.l10n.regArrivalTimeHelp,
    );
    if (time != null) {
      setState(() => _arrivalTime = time);
    }
  }

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) {
      setState(() {
        _failed = true;
        _recap = null;
      });
      return;
    }
    _saved.clear();
    form.save();
    final l10n = context.l10n;
    String yesNo(bool value) => value ? l10n.regYes : l10n.regNo;
    String list(Iterable<String> values) => values.join(', ');
    final days = _dayLabels(l10n);
    final transports = _transportLabels(l10n);
    final diets = _dietLabels(l10n);
    final tasks = _taskLabels(l10n);
    final transport = _transport == 'other'
        ? _saved['transportOther']!
        : transports[_transport]!;
    final arrivalDay = _arrivalDay;
    final arrivalTime = _arrivalTime;
    final arrival = [
      if (arrivalDay != null)
        MaterialLocalizations.of(context).formatMediumDate(arrivalDay),
      if (arrivalTime != null) arrivalTime.format(context),
    ].join(', ');
    final rows = [
      (l10n.fieldName, '${_saved['firstName']} ${_saved['lastName']}'),
      (l10n.fieldEmail, _saved['email']!),
      (l10n.regPhone, _saved['phone']!),
      (l10n.regOrganization, _saved['organization']!),
      (l10n.regBirthday, _saved['birthday']!),
      (
        l10n.regAddress,
        list(
          [
            _saved['street']!,
            '${_saved['postalCode']} ${_saved['city']}'.trim(),
            ?_countryLabels(l10n)[_country],
          ].where((part) => part.isNotEmpty),
        ),
      ),
      (l10n.regRole, _roleLabels(l10n)[_role]!),
      (
        l10n.regDays,
        list([
          for (final day in _dayMeals.keys)
            if (_days.contains(day)) days[day]!,
        ]),
      ),
      (l10n.regArrival, arrival),
      (
        l10n.regMeals,
        list([
          for (final MapEntry(key: day, value: meals) in _dayMeals.entries)
            for (final meal in meals)
              if (_meals.contains('$day-$meal'))
                _mealLabel(l10n, days[day]!, meal),
        ]),
      ),
      (l10n.regSize, _size ?? ''),
      (l10n.regTransport, transport),
      (l10n.regGuests, _saved['guests']!),
      (
        l10n.regDiets,
        list([
          for (final diet in diets.keys)
            if (_diets.contains(diet)) diets[diet]!,
        ]),
      ),
      (l10n.regHealth, _saved['health']!),
      (
        l10n.regTasks,
        list([
          for (final task in tasks.keys)
            if (_tasks.contains(task)) tasks[task]!,
        ]),
      ),
      (l10n.regSchedule, yesNo(_schedule)),
      (l10n.regSharePhone, yesNo(_sharePhone)),
      (l10n.regNote, _saved['note']!),
    ];
    setState(() {
      _failed = false;
      _recap = [
        for (final row in rows)
          if (row.$2.isNotEmpty) row,
      ];
    });
  }

  void _reset() {
    // The fields of the form: their initial value, no error.
    _formKey.currentState!.reset();
    // After it: a field with a controller is reset to its text.
    _guests.text = '0';
    _birthday.clear();
    setState(() {
      _saved.clear();
      _arrivalDay = null;
      _arrivalTime = null;
      _size = null;
      _transport = null;
      _days.clear();
      _meals.clear();
      _diets.clear();
      _tasks.clear();
      _health = '';
      _schedule = true;
      _sharePhone = false;
      _failed = false;
      _recap = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const gap = SizedBox(height: 16);
    const border = OutlineInputBorder();
    // The fields and the chips are inset as the text of the tiles is: the
    // tiles take the width of their section (their ink too).
    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: child,
    );
    Widget section(String title, List<Widget> children, {String? note}) =>
        DemoSection(
          title,
          note: note,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );
    Widget chips(List<Widget> children) =>
        inset(Wrap(spacing: 8, children: children));
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? l10n.formRequired : null;

    final days = _dayLabels(l10n);
    final localizations = MaterialLocalizations.of(context);
    final arrivalDay = _arrivalDay;
    final arrivalTime = _arrivalTime;
    final needsHealthConsent = _diets.isNotEmpty || _health.trim().isNotEmpty;
    final recap = _recap;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      // One group: a saved contact fills the name, the email, the phone and
      // the address at once.
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            section(l10n.regContact, note: l10n.regAutofillNote, [
              inset(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.givenName],
                        decoration: InputDecoration(
                          labelText: l10n.regFirstName,
                          border: border,
                        ),
                        validator: required,
                        onSaved: _save('firstName'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.familyName],
                        decoration: InputDecoration(
                          labelText: l10n.regLastName,
                          border: border,
                        ),
                        validator: required,
                        onSaved: _save('lastName'),
                      ),
                    ),
                  ],
                ),
              ),
              gap,
              inset(
                TextFormField(
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: l10n.fieldEmail,
                    prefixIcon: const Icon(Icons.mail_outlined),
                    border: border,
                  ),
                  validator: (value) =>
                      required(value) ??
                      (_emailPattern.hasMatch(value!.trim())
                          ? null
                          : l10n.fieldEmailInvalid),
                  onSaved: _save('email'),
                ),
              ),
              gap,
              inset(
                TextFormField(
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  decoration: InputDecoration(
                    labelText: l10n.regPhone,
                    prefixIcon: const Icon(Icons.call_outlined),
                    border: border,
                  ),
                  validator: (value) =>
                      required(value) ??
                      (_phonePattern.hasMatch(value!.trim())
                          ? null
                          : l10n.regPhoneInvalid),
                  onSaved: _save('phone'),
                ),
              ),
              gap,
              inset(
                TextFormField(
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.organizationName],
                  decoration: InputDecoration(
                    labelText: l10n.regOrganization,
                    border: border,
                  ),
                  onSaved: _save('organization'),
                ),
              ),
              gap,
              inset(
                TextFormField(
                  controller: _birthday,
                  keyboardType: TextInputType.datetime,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.birthday],
                  decoration: InputDecoration(
                    labelText: l10n.regBirthday,
                    hintText: l10n.regBirthdayHint,
                    border: border,
                    // Typed, filled in, or picked.
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      tooltip: l10n.regBirthdayPick,
                      onPressed: _pickBirthday,
                    ),
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    return text.isEmpty ||
                            (_datePattern.hasMatch(text) &&
                                DateTime.tryParse(text) != null)
                        ? null
                        : l10n.regBirthdayInvalid;
                  },
                  onSaved: _save('birthday'),
                ),
              ),
            ]),
            section(l10n.regAddress, [
              inset(
                TextFormField(
                  keyboardType: TextInputType.streetAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.streetAddressLine1],
                  decoration: InputDecoration(
                    labelText: l10n.regStreet,
                    border: border,
                  ),
                  onSaved: _save('street'),
                ),
              ),
              gap,
              inset(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 130,
                      child: TextFormField(
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.postalCode],
                        decoration: InputDecoration(
                          labelText: l10n.regPostalCode,
                          border: border,
                        ),
                        onSaved: _save('postalCode'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.addressCity],
                        decoration: InputDecoration(
                          labelText: l10n.regCity,
                          border: border,
                        ),
                        onSaved: _save('city'),
                      ),
                    ),
                  ],
                ),
              ),
              gap,
              inset(
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.regCountry,
                    prefixIcon: const Icon(Icons.place_outlined),
                    border: border,
                  ),
                  items: [
                    for (final MapEntry(key: code, value: name)
                        in _countryLabels(l10n).entries)
                      DropdownMenuItem(value: code, child: Text(name)),
                  ],
                  onChanged: (value) => setState(() => _country = value),
                ),
              ),
            ]),
            section(l10n.regStay, [
              inset(
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.regRole,
                    border: border,
                  ),
                  hint: Text(l10n.regRoleHint),
                  items: [
                    for (final MapEntry(key: id, value: name) in _roleLabels(
                      l10n,
                    ).entries)
                      DropdownMenuItem(value: id, child: Text(name)),
                  ],
                  validator: (value) =>
                      value == null ? l10n.formRequired : null,
                  onChanged: (value) => setState(() => _role = value),
                ),
              ),
              _Question(l10n.regDays),
              chips([
                for (final MapEntry(key: day, value: name) in days.entries)
                  FilterChip(
                    label: Text(name),
                    selected: _days.contains(day),
                    onSelected: (on) => _toggleDay(day, on),
                  ),
              ]),
              // The meals of the chosen days.
              _Question(l10n.regMeals),
              if (_days.isEmpty)
                inset(
                  Text(
                    l10n.regMealsNone,
                    style: theme.textTheme.bodyMedium.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                chips([
                  for (final MapEntry(key: day, value: meals)
                      in _dayMeals.entries)
                    if (_days.contains(day))
                      for (final meal in meals)
                        FilterChip(
                          label: Text(_mealLabel(l10n, days[day]!, meal)),
                          selected: _meals.contains('$day-$meal'),
                          onSelected: (on) => _toggle(_meals, '$day-$meal', on),
                        ),
                ]),
              // Picked, not typed: read only fields, rebuilt with the
              // value (in the language of the app).
              _Question(l10n.regArrival),
              inset(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _PickedField(
                        text: arrivalDay == null
                            ? ''
                            : localizations.formatMediumDate(arrivalDay),
                        label: l10n.regArrivalDay,
                        helper: l10n.regArrivalDayNote,
                        icon: Icons.calendar_today,
                        tooltip: l10n.regArrivalDayPick,
                        onPick: _pickArrivalDay,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PickedField(
                        text: arrivalTime?.format(context) ?? '',
                        label: l10n.regArrivalTime,
                        icon: Icons.access_time,
                        tooltip: l10n.regArrivalTimePick,
                        onPick: _pickArrivalTime,
                      ),
                    ),
                  ],
                ),
              ),
              _Question(l10n.regSize),
              chips([
                for (final size in _sizes)
                  ChoiceChip(
                    label: Text(size),
                    selected: _size == size,
                    onSelected: (on) =>
                        setState(() => _size = on ? size : null),
                  ),
              ]),
              // One answer, required: the radios of a group, in a field of
              // the form for its error.
              _Question(l10n.regTransport),
              FormField<String>(
                validator: (value) =>
                    value == null ? l10n.regChoiceRequired : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RadioGroup<String>(
                      groupValue: field.value,
                      onChanged: (value) {
                        field.didChange(value);
                        setState(() => _transport = value);
                      },
                      child: Column(
                        children: [
                          for (final MapEntry(key: id, value: name)
                              in _transportLabels(l10n).entries)
                            RadioListTile<String>(
                              value: id,
                              title: Text(name),
                              subtitle: id == 'car'
                                  ? Text(l10n.regTransportCarNote)
                                  : null,
                            ),
                        ],
                      ),
                    ),
                    if (field.hasError) _QuestionError(field.errorText!),
                  ],
                ),
              ),
              // The free answer of "another way".
              if (_transport == 'other') ...[
                const SizedBox(height: 8),
                inset(
                  TextFormField(
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.regTransportOtherLabel,
                      border: border,
                    ),
                    validator: required,
                    onSaved: _save('transportOther'),
                  ),
                ),
              ],
              // A number: its usual answers a tap away, any other typed.
              _Question(l10n.regGuests),
              inset(
                Wrap(
                  children: [
                    for (final count in _guestPresets)
                      TextButton(
                        onPressed: () => _guests.text = '$count',
                        child: Text('$count'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              inset(
                TextFormField(
                  controller: _guests,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.regGuests,
                    border: border,
                  ),
                  validator: (value) {
                    final count = int.tryParse((value ?? '').trim());
                    return count == null || count < 0 || count > _maxGuests
                        ? l10n.regGuestsRange(0, _maxGuests)
                        : null;
                  },
                  onSaved: _save('guests'),
                ),
              ),
            ]),
            section(l10n.regFood, [
              _Question(l10n.regDiets, first: true),
              chips([
                for (final MapEntry(key: id, value: name) in _dietLabels(
                  l10n,
                ).entries)
                  FilterChip(
                    label: Text(name),
                    selected: _diets.contains(id),
                    onSelected: (on) => _toggle(_diets, id, on),
                  ),
              ]),
              const SizedBox(height: 8),
              inset(
                TextFormField(
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.regHealth,
                    border: border,
                  ),
                  onChanged: (value) => setState(() => _health = value),
                  onSaved: _save('health'),
                ),
              ),
              // Asked only when there is health data to keep.
              if (needsHealthConsent)
                FormField<bool>(
                  key: const ValueKey('health-consent'),
                  initialValue: false,
                  validator: (value) =>
                      value == true ? null : l10n.formConsentRequired,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        value: field.value,
                        onChanged: field.didChange,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(l10n.regHealthConsent),
                        subtitle: Text(l10n.regHealthConsentNote),
                      ),
                      if (field.hasError) _QuestionError(field.errorText!),
                    ],
                  ),
                ),
            ]),
            section(l10n.regPreferences, [
              // Several answers: a tile with a checkbox for each.
              _Question(l10n.regTasks, first: true),
              for (final MapEntry(key: id, value: name) in _taskLabels(
                l10n,
              ).entries)
                CheckboxListTile(
                  value: _tasks.contains(id),
                  onChanged: (on) => _toggle(_tasks, id, on!),
                  title: Text(name),
                ),
              const Divider(),
              SwitchListTile(
                value: _schedule,
                onChanged: (on) => setState(() => _schedule = on),
                secondary: const Icon(Icons.calendar_today_outlined),
                title: Text(l10n.regSchedule),
                subtitle: Text(l10n.regScheduleNote),
              ),
              SwitchListTile(
                value: _sharePhone,
                onChanged: (on) => setState(() => _sharePhone = on),
                secondary: const Icon(Icons.call_outlined),
                title: Text(l10n.regSharePhone),
              ),
              const SizedBox(height: 8),
              inset(
                TextFormField(
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 300,
                  decoration: InputDecoration(
                    labelText: l10n.regNote,
                    border: border,
                  ),
                  onSaved: _save('note'),
                ),
              ),
              FormField<bool>(
                initialValue: false,
                validator: (value) =>
                    value == true ? null : l10n.formConsentRequired,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CheckboxListTile(
                      value: field.value,
                      onChanged: field.didChange,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(l10n.regCharter),
                    ),
                    if (field.hasError) _QuestionError(field.errorText!),
                  ],
                ),
              ),
              gap,
              // A wrap: on a narrow phone (or a large text) Reset goes under.
              inset(
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.send),
                      label: Text(l10n.regSubmit),
                    ),
                    TextButton(onPressed: _reset, child: Text(l10n.formReset)),
                  ],
                ),
              ),
              if (_failed) ...[
                const SizedBox(height: 8),
                _QuestionError(l10n.regFix),
              ],
            ]),
            if (recap != null)
              section(l10n.regRecap, [
                inset(
                  Row(
                    children: [
                      Icon(Icons.check, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.regDone(_saved['firstName'] ?? ''),
                          style: theme.textTheme.titleMedium.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                for (final (label, value) in recap)
                  inset(_RecapRow(label, value)),
              ]),
          ],
        ),
      ),
    );
  }
}

Map<String, String> _countryLabels(PlaygroundLocalizations l10n) => {
  'be': l10n.regCountryBe,
  'ca': l10n.regCountryCa,
  'fr': l10n.regCountryFr,
  'de': l10n.regCountryDe,
  'ch': l10n.regCountryCh,
  'uk': l10n.regCountryUk,
};

Map<String, String> _roleLabels(PlaygroundLocalizations l10n) => {
  'volunteer': l10n.regRoleVolunteer,
  'artist': l10n.regRoleArtist,
  'technician': l10n.regRoleTechnician,
  'guest': l10n.regRoleGuest,
};

Map<String, String> _dayLabels(PlaygroundLocalizations l10n) => {
  'fri': l10n.regDayFri,
  'sat': l10n.regDaySat,
  'sun': l10n.regDaySun,
};

String _mealLabel(PlaygroundLocalizations l10n, String day, String meal) =>
    meal == 'lunch' ? l10n.regMealLunch(day) : l10n.regMealDinner(day);

Map<String, String> _transportLabels(PlaygroundLocalizations l10n) => {
  'car': l10n.regTransportCar,
  'train': l10n.regTransportTrain,
  'bike': l10n.regTransportBike,
  'other': l10n.regTransportOther,
};

Map<String, String> _dietLabels(PlaygroundLocalizations l10n) => {
  'vegetarian': l10n.regDietVegetarian,
  'vegan': l10n.regDietVegan,
  'gluten-free': l10n.regDietGlutenFree,
  'no-pork': l10n.regDietNoPork,
};

Map<String, String> _taskLabels(PlaygroundLocalizations l10n) => {
  'bar': l10n.regTaskBar,
  'welcome': l10n.regTaskWelcome,
  'setup': l10n.regTaskSetup,
  'cleanup': l10n.regTaskCleanup,
};

/// The label of a question, over its chips or its tiles.
/// A value picked in a dialog: a read only field of the form, [text] its
/// value, the button of its suffix opening the dialog.
class _PickedField extends StatelessWidget {
  const _PickedField({
    required this.text,
    required this.label,
    required this.icon,
    required this.tooltip,
    required this.onPick,
    this.helper,
  });

  final String text;
  final String label;
  final String? helper;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => TextFormField(
    // A new field for a new value: its text, as the form resets it.
    key: ValueKey('$label $text'),
    initialValue: text,
    readOnly: true,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        icon: Icon(icon),
        tooltip: tooltip,
        onPressed: onPick,
      ),
    ),
  );
}

class _Question extends StatelessWidget {
  const _Question(this.text, {this.first = false});

  final String text;

  /// Whether it opens its section (no space over it).
  final bool first;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, first ? 0 : 20, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.labelLarge.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// The error of a question that is not a text field (radios, a consent),
/// as the error line of a field.
class _QuestionError extends StatelessWidget {
  const _QuestionError(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        text,
        style: theme.textTheme.bodySmall.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}

/// A line of the recap: what was asked, what was answered.
class _RecapRow extends StatelessWidget {
  const _RecapRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
