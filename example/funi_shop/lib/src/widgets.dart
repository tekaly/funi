import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/link.dart';

import 'cart.dart';
import 'catalog.dart';
import 'format.dart';
import 'l10n.dart';
import 'navigation.dart';
import 'style.dart';

/// The logo: an apple and its leaf, drawn with boxes.
class ShopLogo extends StatelessWidget {
  /// Creates the logo, [size] wide and high.
  const ShopLogo({super.key, this.size = 36});

  /// Its width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = size / 36;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned(
            left: 3 * s,
            top: 6 * s,
            child: Container(
              width: 30 * s,
              height: 30 * s,
              decoration: BoxDecoration(
                color: shopSeedColor,
                borderRadius: BorderRadius.circular(15 * s),
              ),
            ),
          ),
          Positioned(
            left: 18 * s,
            top: 0,
            child: Container(
              width: 12 * s,
              height: 9 * s,
              decoration: BoxDecoration(
                color: shopLeaf,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(9 * s),
                  bottomRight: Radius.circular(9 * s),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The picture of a product: its jar, bottle or bag drawn with boxes on a
/// gradient of its color, no image.
class ProductPicture extends StatelessWidget {
  /// Creates the picture, [height] high, [width] wide (its parent's when
  /// null).
  const ProductPicture(
    this.product, {
    super.key,
    this.height = 160,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.background = true,
  });

  /// The product.
  final ShopProduct product;

  /// Its height: the drawing is scaled to it.
  final double height;

  /// Its width, its parent's when null.
  final double? width;

  /// The corners of its background.
  final BorderRadius borderRadius;

  /// Whether the gradient is drawn behind.
  final bool background;

  @override
  Widget build(BuildContext context) {
    final color = product.color;
    return Container(
      width: width,
      height: height,
      decoration: background
          ? BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(color.withValues(alpha: 0.10), shopCream),
                  Color.alphaBlend(color.withValues(alpha: 0.32), shopCream),
                ],
              ),
              borderRadius: borderRadius,
            )
          : null,
      child: Center(child: _drawing(height / 160)),
    );
  }

  Widget _drawing(double s) {
    final color = product.color;
    Widget box(
      double width,
      double height,
      Color color, {
      BorderRadius? radius,
      Widget? child,
    }) => Container(
      width: width * s,
      height: height * s,
      decoration: BoxDecoration(color: color, borderRadius: radius),
      child: child,
    );
    BorderRadius round(double radius) => BorderRadius.circular(radius * s);
    // The label: its number when the drawing is large enough to read it.
    Widget label(double width, double height) => box(
      width,
      height,
      shopCream,
      radius: round(4),
      child: s < 0.6
          ? null
          : Center(
              child: Text(
                'Nº ${product.number}',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11 * s,
                  fontWeight: FontWeight.w700,
                  color: shopInk,
                ),
              ),
            ),
    );
    final children = switch (product.shape) {
      ShopShape.jar => [
        box(60, 14, shopLid, radius: round(4)),
        SizedBox(height: 2 * s),
        box(
          80,
          86,
          color,
          radius: round(16),
          child: Center(child: label(58, 32)),
        ),
      ],
      ShopShape.bottle => [
        box(16, 10, shopLid, radius: round(3)),
        box(20, 22, color),
        box(
          52,
          88,
          color,
          radius: round(12),
          child: Center(child: label(40, 30)),
        ),
      ],
      ShopShape.bag => [
        box(
          76,
          12,
          Color.alphaBlend(shopLid.withValues(alpha: 0.35), color),
          radius: round(2),
        ),
        box(
          76,
          88,
          color,
          radius: BorderRadius.only(
            bottomLeft: Radius.circular(8 * s),
            bottomRight: Radius.circular(8 * s),
          ),
          child: Center(child: label(54, 32)),
        ),
      ],
    };
    return Column(mainAxisSize: MainAxisSize.min, children: children);
  }
}

/// The cart button of the top bar, the number of items on a badge.
class CartButton extends StatelessWidget {
  /// Creates the button.
  const CartButton({super.key, required this.count, required this.onPressed});

  /// The number of items in the cart.
  final int count;

  /// Opens the cart.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        IconButton(
          onPressed: onPressed,
          tooltip: context.l10n.cartTooltip,
          icon: const Icon(Icons.shopping_cart),
        ),
        if (count > 0)
          Positioned(
            right: 2,
            top: 2,
            child: GestureDetector(
              onTap: onPressed,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A note in a tinted box: the demo warning of the checkout, a product
/// added.
class ShopNote extends StatelessWidget {
  /// Creates the note.
  const ShopNote({
    super.key,
    required this.child,
    this.icon = Icons.info_outlined,
  });

  /// Its text, and maybe a button.
  final Widget child;

  /// Its icon.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A label and its price on a line.
class PriceRow extends StatelessWidget {
  /// Creates the line.
  const PriceRow(this.label, this.value, {super.key, this.strong = false});

  /// What is counted.
  final String label;

  /// Its price, as written.
  final String value;

  /// Whether it is the total.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = strong
        ? text.titleMedium.copyWith(fontWeight: FontWeight.w700)
        : text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// The lines of an order and its totals ([showLines] false: the totals
/// only); the delivery chosen at the checkout when [deliveryPrice] is
/// null.
class OrderSummary extends StatelessWidget {
  /// Creates the summary.
  const OrderSummary({
    super.key,
    required this.lines,
    this.deliveryPrice,
    this.showLines = true,
  });

  /// The lines.
  final List<ShopCartLine> lines;

  /// The price of the delivery in cents, null before the checkout.
  final int? deliveryPrice;

  /// Whether the lines are listed above the totals.
  final bool showLines;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.shopLanguage;
    final text = Theme.of(context).textTheme;
    final subtotal = lines.fold(0, (total, line) => total + line.total);
    final delivery = deliveryPrice;
    String price(int cents) => formatPrice(cents, language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLines) ...[
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      l10n.lineItem(
                        '${line.quantity}',
                        line.product.name.of(language),
                        line.format.label.of(language),
                      ),
                      style: text.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(price(line.total), style: text.bodyMedium),
                ],
              ),
            ),
          const Divider(height: 16),
        ],
        PriceRow(l10n.subtotal, price(subtotal)),
        PriceRow(l10n.shipping, switch (delivery) {
          null => l10n.shippingAtCheckout,
          0 => l10n.free,
          _ => price(delivery),
        }),
        const Divider(height: 16),
        PriceRow(l10n.total, price(subtotal + (delivery ?? 0)), strong: true),
      ],
    );
  }
}

/// An empty cart: a word and the way back to the products.
class EmptyCart extends StatelessWidget {
  /// Creates the view.
  const EmptyCart({super.key, required this.navigator, this.message});

  /// Opens the catalog.
  final ShopNavigator navigator;

  /// What is said, the cart empty by default.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            Icons.shopping_cart,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            message ?? context.l10n.cartEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => navigator.open(const ShopRoute.catalog()),
            child: Text(context.l10n.backToShop),
          ),
        ],
      ),
    );
  }
}

/// [child] as a link to [route]: an `<a href>` on the web (html), followed
/// in place by the router; a tap on Flutter.
class RouteLink extends StatelessWidget {
  /// Creates the link.
  const RouteLink({
    super.key,
    required this.route,
    required this.child,
    this.borderRadius,
  });

  /// The page opened.
  final ShopRoute route;

  /// The content.
  final Widget child;

  /// The corners of the ink of a tap.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) => Link(
    uri: route.uri,
    builder: (context, followLink) => followLink == null
        ? child
        : InkWell(onTap: followLink, borderRadius: borderRadius, child: child),
  );
}
