import 'package:funi_ui/funi_ui_material.dart';

import '../cart.dart';
import '../format.dart';
import '../l10n.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';

/// The cart: its lines (quantity, removal), its totals, the checkout
/// button.
class CartScreen extends StatelessWidget {
  /// Creates the screen.
  const CartScreen({super.key, required this.cart, required this.navigator});

  /// The cart.
  final ShopCart cart;

  /// Opens the pages.
  final ShopNavigator navigator;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.shopLanguage;
    final text = Theme.of(context).textTheme;
    final title = Semantics(
      header: true,
      child: Text(
        l10n.cartTitle,
        style: text.headlineSmall.copyWith(
          fontWeight: FontWeight.w700,
          color: shopInk,
        ),
      ),
    );
    if (cart.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          EmptyCart(navigator: navigator),
        ],
      );
    }
    final lines = cart.lines;
    final list = Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, line) in lines.indexed) ...[
            if (index > 0) const Divider(height: 1),
            _CartLineTile(cart: cart, line: line),
          ],
        ],
      ),
    );
    final totals = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OrderSummary(lines: lines, showLines: false),
            const SizedBox(height: 8),
            Text(
              l10n.shippingNote(
                formatPrice(shopDeliveryPrice, language),
                formatPrice(shopFreeDeliveryFrom, language),
              ),
              style: text.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => navigator.open(const ShopRoute.checkout()),
              child: Text(l10n.checkout),
            ),
          ],
        ),
      ),
    );
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        const SizedBox(height: 16),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: list),
              const SizedBox(width: 24),
              Expanded(flex: 2, child: totals),
            ],
          )
        else ...[
          list,
          const SizedBox(height: 16),
          totals,
        ],
      ],
    );
  }
}

/// A line of the cart: the product (a link to its page), its format and
/// price, its quantity (- and +), its total, its removal.
class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.cart, required this.line});

  final ShopCart cart;
  final ShopCartLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.shopLanguage;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final quantity = line.quantity;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RouteLink(
                route: ShopRoute.product(line.product.id),
                borderRadius: BorderRadius.circular(12),
                child: ProductPicture(
                  line.product,
                  height: 64,
                  width: 64,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.product.name.of(language),
                      style: text.titleSmall.copyWith(color: shopInk),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${line.format.label.of(language)} · '
                      '${formatPrice(line.format.price, language)}',
                      style: text.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => cart.remove(line),
                tooltip: l10n.removeLine,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 64, right: 12),
            child: Row(
              children: [
                IconButton(
                  onPressed: quantity > 1
                      ? () => cart.setQuantity(line, quantity - 1)
                      : null,
                  tooltip: l10n.decrease,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    '$quantity',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: quantity < ShopCart.maxQuantity
                      ? () => cart.setQuantity(line, quantity + 1)
                      : null,
                  tooltip: l10n.increase,
                  icon: const Icon(Icons.add),
                ),
                const Spacer(),
                Text(
                  formatPrice(line.total, language),
                  style: text.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
