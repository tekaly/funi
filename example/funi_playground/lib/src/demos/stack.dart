import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// Stack, Positioned, Align: a badge on an avatar, a caption over a
/// picture.
class StackDemo extends StatelessWidget {
  /// Creates the demo.
  const StackDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.stackBadge,
          note: 'Stack(clipBehavior: Clip.none), Positioned(top:, right:)',
          child: Row(
            children: [
              for (final count in [1, 12, 0])
                Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.mail_outlined,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      if (count > 0)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.error,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: theme.textTheme.labelSmall.copyWith(
                                color: scheme.onError,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          l10n.stackCaption,
          padding: EdgeInsets.zero,
          note: 'Positioned.fill, Positioned(left:, right:, bottom:), Align',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 180,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [scheme.primary, scheme.tertiary],
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0.8, -0.6),
                    child: Icon(
                      Icons.auto_awesome_outlined,
                      size: 40,
                      color: scheme.onPrimary,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      color: const Color(0x99000000),
                      child: Text(
                        l10n.stackCaptionText,
                        style: theme.textTheme.titleMedium.copyWith(
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
