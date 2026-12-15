import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// Opacity, Transform, IgnorePointer, DefaultTextStyle.merge.
class EffectsDemo extends StatefulWidget {
  /// Creates the demo.
  const EffectsDemo({super.key});

  @override
  State<EffectsDemo> createState() => _EffectsDemoState();
}

class _EffectsDemoState extends State<EffectsDemo> {
  var _ignoring = true;
  var _taps = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // The place a transformed box keeps: outlined, the box painted
    // elsewhere.
    Widget slot(Widget child) => Container(
      width: 64,
      height: 48,
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(6),
      ),
      child: child,
    );
    final box = DemoBox(scheme.primary, width: 64, height: 48, label: 'A');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'Opacity',
          note: 'Opacity(opacity: 0.6, child: ...)',
          child: Row(
            children: [
              for (final opacity in [1.0, 0.6, 0.3]) ...[
                Opacity(
                  opacity: opacity,
                  child: DemoBox(
                    scheme.tertiary,
                    width: 64,
                    height: 48,
                    label: '$opacity',
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ],
          ),
        ),
        DemoSection(
          'Transform.translate, Transform.scale',
          note: l10n.transformNote,
          child: Wrap(
            spacing: 28,
            runSpacing: 28,
            children: [
              slot(
                Transform.translate(offset: const Offset(12, 8), child: box),
              ),
              slot(Transform.scale(scale: 0.6, child: box)),
              slot(
                Transform.scale(
                  scaleX: 1.4,
                  alignment: Alignment.centerLeft,
                  child: box,
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          'IgnorePointer',
          note: l10n.ignorePointerNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('ignoring: $_ignoring'),
                value: _ignoring,
                onChanged: (value) => setState(() => _ignoring = value),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IgnorePointer(
                    ignoring: _ignoring,
                    child: FilledButton(
                      onPressed: () => setState(() => _taps++),
                      child: Text(l10n.tapMe),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(l10n.effectTaps(_taps)),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          'DefaultTextStyle.merge',
          note: l10n.defaultTextStyleNote,
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.defaultTextStyleInherited),
                const SizedBox(height: 4),
                Text(
                  l10n.defaultTextStyleMerged,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The curves the animation demo offers.
const playgroundCurves = <String, Curve>{
  'linear': Curves.linear,
  'ease': Curves.ease,
  'easeIn': Curves.easeIn,
  'easeOut': Curves.easeOut,
  'easeInOut': Curves.easeInOut,
};

/// The four implicit animations, a curve to choose, the less motion of the
/// system.
class AnimationDemo extends StatefulWidget {
  /// Creates the demo.
  const AnimationDemo({super.key});

  @override
  State<AnimationDemo> createState() => _AnimationDemoState();
}

class _AnimationDemoState extends State<AnimationDemo> {
  var _on = false;
  var _curve = 'easeInOut';

  static const _duration = Duration(milliseconds: 600);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final curve = playgroundCurves[_curve] ?? Curves.linear;
    final box = DemoBox(scheme.primary, width: 64, height: 48, label: 'A');
    // A lane the box moves in: clipped, so what slides out is hidden.
    Widget lane(Widget child) => Container(
      height: 64,
      decoration: BoxDecoration(
        color: demoBackground(context),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.animationControls,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final name in playgroundCurves.keys)
                    ChoicePill(
                      label: 'Curves.$name',
                      selected: name == _curve,
                      onTap: () => setState(() => _curve = name),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => setState(() => _on = !_on),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.animationPlay),
              ),
              const SizedBox(height: 8),
              InfoRow(
                'MediaQuery.disableAnimationsOf',
                '${MediaQuery.disableAnimationsOf(context)}',
              ),
            ],
          ),
        ),
        DemoSection(
          'AnimatedOpacity',
          note:
              'AnimatedOpacity(opacity: on ? 0.2 : 1, duration: ..., curve: ...)',
          child: Row(
            children: [
              AnimatedOpacity(
                opacity: _on ? 0.2 : 1,
                duration: _duration,
                curve: curve,
                child: box,
              ),
            ],
          ),
        ),
        DemoSection(
          'AnimatedScale',
          note: 'AnimatedScale(scale: on ? 1.5 : 1, ...)',
          child: SizedBox(
            height: 80,
            child: Center(
              child: AnimatedScale(
                scale: _on ? 1.5 : 1,
                duration: _duration,
                curve: curve,
                child: box,
              ),
            ),
          ),
        ),
        DemoSection(
          'AnimatedSlide',
          note: l10n.animatedSlideNote,
          child: lane(
            Row(
              children: [
                AnimatedSlide(
                  offset: _on ? const Offset(2, 0) : Offset.zero,
                  duration: _duration,
                  curve: curve,
                  child: Padding(padding: const EdgeInsets.all(8), child: box),
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          'AnimatedPositioned',
          note: 'Stack(children: [AnimatedPositioned(left: ..., top: 8, ...)])',
          child: lane(
            Stack(
              children: [
                AnimatedPositioned(
                  left: _on ? 160 : 8,
                  top: 8,
                  duration: _duration,
                  curve: curve,
                  child: box,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
