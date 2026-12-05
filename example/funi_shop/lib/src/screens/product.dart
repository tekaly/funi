import 'package:funi_ui/funi_ui_material.dart';

import '../cart.dart';
import '../catalog.dart';
import '../format.dart';
import '../l10n.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';

/// A product: its picture, its text, its format and quantity picked in
/// two DropdownMenus, the button adding it to the cart.
class ProductScreen extends StatefulWidget {
  /// Creates the screen.
  const ProductScreen({
    super.key,
    required this.product,
    required this.cart,
    required this.navigator,
  });

  /// The product.
  final ShopProduct product;

  /// The cart it is added to.
  final ShopCart cart;

  /// Opens the pages.
  final ShopNavigator navigator;

  /// The quantities of the menu.
  static const quantities = [1, 2, 3, 4, 5, 6];

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  late var _format = widget.product.formats.first;
  var _quantity = 1;

  /// The last line added, said below the button.
  ShopCartLine? _added;

  void _add() {
    widget.cart.add(widget.product, _format, _quantity);
    setState(() => _added = ShopCartLine(widget.product, _format, _quantity));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.shopLanguage;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final product = widget.product;
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final added = _added;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.categoryLabel(product.category),
          style: text.labelLarge.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(
            product.name.of(language),
            style: text.headlineMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: shopInk,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(product.description.of(language), style: text.bodyLarge),
        const SizedBox(height: 20),
        Text(
          formatPrice(_format.price, language),
          style: text.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            // Keyed by the language: Flutter sizes a DropdownMenu from the
            // entries of its first build.
            DropdownMenu<String>(
              key: ValueKey('format-$language'),
              label: Text(l10n.format),
              initialSelection: _format.id,
              dropdownMenuEntries: [
                for (final format in product.formats)
                  DropdownMenuEntry(
                    value: format.id,
                    label:
                        '${format.label.of(language)} · '
                        '${formatPrice(format.price, language)}',
                  ),
              ],
              onSelected: (id) {
                final format = id == null ? null : product.format(id);
                if (format != null) {
                  setState(() => _format = format);
                }
              },
            ),
            DropdownMenu<int>(
              key: ValueKey('quantity-$language'),
              label: Text(l10n.quantity),
              initialSelection: _quantity,
              dropdownMenuEntries: [
                for (final quantity in ProductScreen.quantities)
                  DropdownMenuEntry(value: quantity, label: '$quantity'),
              ],
              onSelected: (quantity) {
                if (quantity != null) {
                  setState(() => _quantity = quantity);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _add,
          icon: const Icon(Icons.add_shopping_cart),
          label: Text(l10n.addToCart),
        ),
        if (added != null) ...[
          const SizedBox(height: 16),
          ShopNote(
            icon: Icons.check,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.added(
                    l10n.lineItem(
                      '${added.quantity}',
                      added.product.name.of(language),
                      added.format.label.of(language),
                    ),
                  ),
                  style: text.bodyMedium.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () =>
                      widget.navigator.open(const ShopRoute.cart()),
                  child: Text(l10n.viewCart),
                ),
              ],
            ),
          ),
        ],
      ],
    );
    final picture = ProductPicture(product, height: wide ? 380 : 260);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () =>
                widget.navigator.open(ShopRoute.catalog(product.category)),
            icon: const Icon(Icons.arrow_back),
            label: Text(l10n.backToShop),
          ),
        ),
        const SizedBox(height: 12),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: picture),
              const SizedBox(width: 40),
              Expanded(child: details),
            ],
          )
        else ...[
          picture,
          const SizedBox(height: 24),
          details,
        ],
      ],
    );
  }
}
