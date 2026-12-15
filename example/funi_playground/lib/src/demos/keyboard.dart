import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/services.dart';

import '../kit.dart';
import '../l10n.dart';

/// CallbackShortcuts, FocusNode, ExcludeFocus: keys bound around buttons,
/// the focus given from code, a part Tab passes over.
class KeyboardDemo extends StatefulWidget {
  /// Creates the demo.
  const KeyboardDemo({super.key});

  @override
  State<KeyboardDemo> createState() => _KeyboardDemoState();
}

class _KeyboardDemoState extends State<KeyboardDemo> {
  final _minus = FocusNode(debugLabel: 'minus');
  final _plus = FocusNode(debugLabel: 'plus');
  var _value = 5;

  static const _max = 10;

  @override
  void dispose() {
    _minus.dispose();
    _plus.dispose();
    super.dispose();
  }

  void _add(int delta) =>
      setState(() => _value = (_value + delta).clamp(0, _max));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'CallbackShortcuts',
          note: l10n.shortcutsNote,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                  _add(-1),
              const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                  _add(1),
              const SingleActivator(LogicalKeyboardKey.home): () =>
                  setState(() => _value = 0),
              const SingleActivator(LogicalKeyboardKey.end): () =>
                  setState(() => _value = _max),
            },
            child: Row(
              children: [
                IconButton(
                  focusNode: _minus,
                  tooltip: l10n.keyboardLess,
                  icon: const Icon(Icons.remove),
                  // The focus from the press: the keys work after a click,
                  // with Flutter too.
                  onPressed: () {
                    _minus.requestFocus();
                    _add(-1);
                  },
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    '$_value',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  focusNode: _plus,
                  tooltip: l10n.keyboardMore,
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    _plus.requestFocus();
                    _add(1);
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        if (_value > 0)
                          Expanded(
                            flex: _value,
                            child: Container(
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        if (_value < _max)
                          Expanded(
                            flex: _max - _value,
                            child: const SizedBox(),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          'FocusNode',
          note: l10n.focusNodeNote,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: _minus.requestFocus,
                child: Text(l10n.focusLess),
              ),
              OutlinedButton(
                onPressed: _plus.requestFocus,
                child: Text(l10n.focusMore),
              ),
            ],
          ),
        ),
        DemoSection(
          'ExcludeFocus',
          note: l10n.excludeFocusNote,
          child: Semantics(
            container: true,
            image: true,
            label: l10n.excludeFocusLabel,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: ExcludeFocus(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final label in ['A', 'B', 'C'])
                        FilledButton.tonal(
                          onPressed: () {},
                          child: Text(label),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
