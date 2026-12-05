import 'package:funi_ui/funi_ui_material.dart';

import '../cart.dart';
import '../l10n.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';

/// The order placed: thanks, the demo reminder (nothing sent, nothing
/// paid), the order.
class ThanksScreen extends StatelessWidget {
  /// Creates the screen.
  const ThanksScreen({super.key, required this.navigator, this.order});

  /// Opens the pages.
  final ShopNavigator navigator;

  /// The order placed, null when none (the page opened by its url).
  final ShopOrder? order;

  @override
  Widget build(BuildContext context) {
    final order = this.order;
    final l10n = context.l10n;
    if (order == null) {
      return EmptyCart(navigator: navigator, message: l10n.thanksNone);
    }
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Center(
                  child: Icon(
                    Icons.check,
                    size: 36,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.thanksTitle(order.name),
                textAlign: TextAlign.center,
                style: text.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: shopInk,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.thanksDemo,
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: OrderSummary(
                  lines: order.lines,
                  deliveryPrice: order.deliveryPrice,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: FilledButton(
                onPressed: () => navigator.open(const ShopRoute.catalog()),
                child: Text(l10n.backToShop),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
