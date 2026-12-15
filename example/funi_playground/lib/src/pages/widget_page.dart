import 'package:funi_ui/funi_ui_material.dart';

import '../catalog.dart';
import '../l10n.dart';
import '../parity.dart';

/// The page of a demo: what it shows, then its live widgets.
class WidgetPage extends StatelessWidget {
  /// Creates the page of [demo].
  const WidgetPage(this.demo, {super.key});

  /// The demo shown.
  final PlaygroundDemo demo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        ParityProbe(
          'description',
          child: Text(
            demo.description(context.l10n),
            style: theme.textTheme.bodyMedium.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ParityProbe(parityPageId, child: demo.builder()),
      ],
    );
  }
}
