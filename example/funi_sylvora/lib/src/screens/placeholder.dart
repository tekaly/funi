import 'package:funi_ui/funi_ui_material.dart';

import '../l10n.dart';
import '../style.dart';
import '../widgets.dart';
import 'news.dart';

/// A screen not written yet.
class PlaceholderScreen extends StatelessWidget {
  /// Creates a placeholder screen.
  const PlaceholderScreen({super.key, required this.title});

  /// The title of the screen.
  final String title;

  @override
  Widget build(BuildContext context) => ListView(
    padding: sylvoraListPadding(context, top: 21),
    children: [
      PageHeading(title),
      EmptyNotice(
        context.l10n.placeholderNotPorted,
        context.l10n.placeholderText,
      ),
      const FooterNote(),
    ],
  );
}
