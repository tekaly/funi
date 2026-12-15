import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// The Material 3 buttons, their icon variants, disabled ones, the icon
/// buttons.
class ButtonsDemo extends StatefulWidget {
  /// Creates the demo.
  const ButtonsDemo({super.key});

  @override
  State<ButtonsDemo> createState() => _ButtonsDemoState();
}

class _ButtonsDemoState extends State<ButtonsDemo> {
  final _presses = ValueNotifier(0);

  @override
  void dispose() {
    _presses.dispose();
    super.dispose();
  }

  void _press() => _presses.value++;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget wrap(List<Widget> children) =>
        Wrap(spacing: 8, runSpacing: 0, children: children);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.buttonKinds,
          note:
              'FilledButton, FilledButton.tonal, ElevatedButton, '
              'OutlinedButton, TextButton',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              wrap([
                FilledButton(onPressed: _press, child: Text(l10n.buttonFilled)),
                FilledButton.tonal(
                  onPressed: _press,
                  child: Text(l10n.buttonTonal),
                ),
                ElevatedButton(
                  onPressed: _press,
                  child: Text(l10n.buttonElevated),
                ),
                OutlinedButton(
                  onPressed: _press,
                  child: Text(l10n.buttonOutlined),
                ),
                TextButton(onPressed: _press, child: Text(l10n.buttonText)),
              ]),
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: _presses,
                builder: (context, child) => Text(
                  l10n.buttonPresses(_presses.value),
                  style: theme.textTheme.titleMedium.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.buttonIcons,
          note: 'FilledButton.icon(icon: ..., label: ...), iconAlignment',
          child: wrap([
            FilledButton.icon(
              onPressed: _press,
              icon: const Icon(Icons.send),
              label: Text(l10n.formSend),
            ),
            OutlinedButton.icon(
              onPressed: _press,
              icon: const Icon(Icons.add),
              label: Text(l10n.buttonAdd),
            ),
            TextButton.icon(
              onPressed: _press,
              icon: const Icon(Icons.arrow_forward),
              iconAlignment: IconAlignment.end,
              label: Text(l10n.buttonNext),
            ),
          ]),
        ),
        DemoSection(
          l10n.buttonIconButtons,
          note: 'IconButton, .filled, .filledTonal, .outlined (tooltip)',
          child: wrap([
            IconButton(
              onPressed: _press,
              tooltip: l10n.buttonAdd,
              icon: const Icon(Icons.add),
            ),
            IconButton.filled(
              onPressed: _press,
              tooltip: l10n.buttonAdd,
              icon: const Icon(Icons.add),
            ),
            IconButton.filledTonal(
              onPressed: _press,
              tooltip: l10n.buttonAdd,
              icon: const Icon(Icons.add),
            ),
            IconButton.outlined(
              onPressed: _press,
              tooltip: l10n.buttonAdd,
              icon: const Icon(Icons.add),
            ),
          ]),
        ),
        DemoSection(
          l10n.buttonDisabled,
          note: 'onPressed: null',
          child: wrap([
            FilledButton(onPressed: null, child: Text(l10n.buttonFilled)),
            OutlinedButton(onPressed: null, child: Text(l10n.buttonOutlined)),
            TextButton(onPressed: null, child: Text(l10n.buttonText)),
            const IconButton.filled(onPressed: null, icon: Icon(Icons.add)),
          ]),
        ),
      ],
    );
  }
}

/// Text fields: the borders, the decorations, a password, several lines,
/// a controller.
class TextFieldDemo extends StatefulWidget {
  /// Creates the demo.
  const TextFieldDemo({super.key});

  @override
  State<TextFieldDemo> createState() => _TextFieldDemoState();
}

class _TextFieldDemoState extends State<TextFieldDemo> {
  final _name = TextEditingController();
  final _email = TextEditingController(text: 'ada@');
  late final _disabled = TextEditingController();
  var _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _disabled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.fieldBorders,
          note: 'InputDecoration(border: ...), filled: true',
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(labelText: l10n.fieldUnderline),
              ),
              gap,
              TextField(
                decoration: InputDecoration(
                  labelText: l10n.fieldFilled,
                  filled: true,
                ),
              ),
              gap,
              TextField(
                decoration: InputDecoration(
                  labelText: l10n.fieldOutlined,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.fieldDecorations,
          note:
              'labelText, hintText, helperText, errorText, prefixIcon, '
              'suffixIcon, maxLength',
          child: Column(
            children: [
              TextField(
                controller: _name,
                maxLength: 30,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(
                  labelText: l10n.fieldName,
                  hintText: l10n.fieldNameHint,
                  helperText: l10n.fieldNameHelper,
                  prefixIcon: const Icon(Icons.person_outline),
                  border: const OutlineInputBorder(),
                ),
              ),
              gap,
              ListenableBuilder(
                listenable: _email,
                builder: (context, child) {
                  final email = _email.text;
                  final valid = email.isEmpty || _isEmail(email);
                  return TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: l10n.fieldEmail,
                      errorText: valid ? null : l10n.fieldEmailInvalid,
                      border: const OutlineInputBorder(),
                    ),
                  );
                },
              ),
              gap,
              TextField(
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: l10n.fieldPassword,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? l10n.fieldShow : l10n.fieldHide,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              gap,
              TextField(
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.fieldSearch,
                  filled: true,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.all(Radius.circular(28)),
                  ),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.fieldMore,
          note: 'maxLines, minLines, enabled: false, a controller',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: l10n.fieldMessage,
                  border: const OutlineInputBorder(),
                ),
              ),
              gap,
              TextField(
                enabled: false,
                controller: _disabled..text = l10n.fieldDisabledText,
                decoration: InputDecoration(
                  labelText: l10n.fieldDisabled,
                  filled: true,
                ),
              ),
              gap,
              ListenableBuilder(
                listenable: _name,
                builder: (context, child) => InfoRow(
                  'TextEditingController.text',
                  _name.text.isEmpty ? '-' : _name.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

bool _isEmail(String value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

/// Checkboxes (one with a null value) and switches.
class ToggleDemo extends StatefulWidget {
  /// Creates the demo.
  const ToggleDemo({super.key});

  @override
  State<ToggleDemo> createState() => _ToggleDemoState();
}

class _ToggleDemoState extends State<ToggleDemo> {
  var _news = true;
  var _terms = false;
  bool? _some;
  var _wifi = true;
  var _bluetooth = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget row(String label, Widget toggle) => Row(
      children: [
        toggle,
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.toggleCheckboxes,
          note: 'Checkbox(value: ..., onChanged: ...), tristate: true',
          child: Column(
            children: [
              row(
                l10n.toggleNews,
                Checkbox(
                  value: _news,
                  onChanged: (value) => setState(() => _news = value!),
                ),
              ),
              row(
                l10n.toggleTerms,
                Checkbox(
                  value: _terms,
                  onChanged: (value) => setState(() => _terms = value!),
                ),
              ),
              row(
                l10n.toggleSome,
                Checkbox(
                  value: _some,
                  tristate: true,
                  onChanged: (value) => setState(() => _some = value),
                ),
              ),
              row(
                l10n.fieldDisabled,
                const Checkbox(value: true, onChanged: null),
              ),
            ],
          ),
        ),
        DemoSection(
          l10n.toggleSwitches,
          note: 'Switch(value: ..., onChanged: ...)',
          child: Column(
            children: [
              row(
                l10n.toggleWifi,
                Switch(
                  value: _wifi,
                  onChanged: (value) => setState(() => _wifi = value),
                ),
              ),
              row(
                l10n.toggleBluetooth,
                Switch(
                  value: _bluetooth,
                  onChanged: (value) => setState(() => _bluetooth = value),
                ),
              ),
              row(
                l10n.fieldDisabled,
                const Switch(value: true, onChanged: null),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A contact form: its fields validated together, a consent checkbox as a
/// FormField of its own.
class FormDemo extends StatefulWidget {
  /// Creates the demo.
  const FormDemo({super.key});

  @override
  State<FormDemo> createState() => _FormDemoState();
}

class _FormDemoState extends State<FormDemo> {
  final _formKey = GlobalKey<FormState>();
  String? _name;
  String? _sentTo;

  void _send() {
    final form = _formKey.currentState!;
    if (form.validate()) {
      form.save();
      setState(() => _sentTo = _name);
    } else {
      setState(() => _sentTo = null);
    }
  }

  void _reset() {
    _formKey.currentState!.reset();
    setState(() => _sentTo = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    const gap = SizedBox(height: 16);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? l10n.formRequired : null;
    final sentTo = _sentTo;
    return DemoSection(
      l10n.formContact,
      note:
          'Form(key: formKey), TextFormField(validator: ...), '
          'formKey.currentState!.validate()',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(
                labelText: l10n.fieldName,
                border: const OutlineInputBorder(),
              ),
              validator: required,
              onSaved: (value) => _name = value,
            ),
            gap,
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                labelText: l10n.fieldEmail,
                border: const OutlineInputBorder(),
              ),
              validator: (value) =>
                  required(value) ??
                  (_isEmail(value!.trim()) ? null : l10n.fieldEmailInvalid),
            ),
            gap,
            TextFormField(
              minLines: 3,
              maxLines: 6,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: l10n.fieldMessage,
                border: const OutlineInputBorder(),
              ),
              validator: required,
            ),
            FormField<bool>(
              initialValue: false,
              validator: (value) =>
                  value == true ? null : l10n.formConsentRequired,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Checkbox(value: field.value, onChanged: field.didChange),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.formConsent)),
                    ],
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        field.errorText!,
                        style: theme.textTheme.bodySmall.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            gap,
            Row(
              children: [
                FilledButton.icon(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                  label: Text(l10n.formSend),
                ),
                const SizedBox(width: 8),
                TextButton(onPressed: _reset, child: Text(l10n.formReset)),
              ],
            ),
            if (sentTo != null) ...[
              gap,
              Row(
                children: [
                  Icon(Icons.check, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.formSent(sentTo),
                      style: theme.textTheme.titleMedium.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Taps, double taps and long presses on a box.
class GestureDemo extends StatefulWidget {
  /// Creates the demo.
  const GestureDemo({super.key});

  @override
  State<GestureDemo> createState() => _GestureDemoState();
}

class _GestureDemoState extends State<GestureDemo> {
  var _taps = 0;
  var _doubleTaps = 0;
  var _longPresses = 0;
  var _last = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tapSection(context),
        const DemoSection('onPanUpdate', child: _PanSample()),
        DemoSection(
          'MouseRegion',
          note: 'MouseRegion(cursor: SystemMouseCursors.grab, child: ...)',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (name, cursor) in [
                ('click', SystemMouseCursors.click),
                ('text', SystemMouseCursors.text),
                ('grab', SystemMouseCursors.grab),
                ('move', SystemMouseCursors.move),
                ('precise', SystemMouseCursors.precise),
                ('forbidden', SystemMouseCursors.forbidden),
                ('resizeLeftRight', SystemMouseCursors.resizeLeftRight),
              ])
                MouseRegion(
                  cursor: cursor,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      name,
                      style: theme.textTheme.labelLarge.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tapSection(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DemoSection(
      l10n.gestureBox,
      note: 'GestureDetector(onTap: ..., onDoubleTap: ..., onLongPress: ...)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _taps++;
              _last = l10n.gestureTap;
            }),
            onDoubleTap: () => setState(() {
              _doubleTaps++;
              _last = l10n.gestureDoubleTap;
            }),
            onLongPress: () => setState(() {
              _longPresses++;
              _last = l10n.gestureLongPress;
            }),
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  _last.isEmpty ? l10n.gestureHint : _last,
                  style: theme.textTheme.titleMedium.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          InfoRow('onTap', '$_taps'),
          InfoRow('onDoubleTap', '$_doubleTaps'),
          InfoRow('onLongPress', '$_longPresses'),
        ],
      ),
    );
  }
}

/// A dot dragged in a box: GestureDetector's pan callbacks, the grab
/// cursor over it.
class _PanSample extends StatefulWidget {
  const _PanSample();

  @override
  State<_PanSample> createState() => _PanSampleState();
}

class _PanSampleState extends State<_PanSample> {
  static const _dot = 48.0;
  static const _height = 160.0;
  var _position = const Offset(16, 16);
  var _dragging = false;
  var _moves = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: _height,
          decoration: BoxDecoration(
            color: demoBackground(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              Positioned(
                left: _position.dx,
                top: _position.dy,
                child: MouseRegion(
                  cursor: _dragging
                      ? SystemMouseCursors.grabbing
                      : SystemMouseCursors.grab,
                  child: GestureDetector(
                    onPanStart: (_) => setState(() => _dragging = true),
                    onPanUpdate: (details) => setState(() {
                      _moves++;
                      _position = Offset(
                        (_position.dx + details.delta.dx).clamp(0.0, 600.0),
                        (_position.dy + details.delta.dy).clamp(
                          0.0,
                          _height - _dot,
                        ),
                      );
                    }),
                    onPanEnd: (_) => setState(() => _dragging = false),
                    onPanCancel: () => setState(() => _dragging = false),
                    child: Container(
                      width: _dot,
                      height: _dot,
                      decoration: BoxDecoration(
                        color: _dragging ? scheme.tertiary : scheme.primary,
                        borderRadius: BorderRadius.circular(_dot / 2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.panHint, style: theme.textTheme.bodySmall),
        InfoRow('Offset', '${_position.dx.round()}, ${_position.dy.round()}'),
        InfoRow('onPanUpdate', '$_moves'),
      ],
    );
  }
}
