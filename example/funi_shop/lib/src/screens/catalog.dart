import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/responsive.dart';

import '../catalog.dart';
import '../format.dart';
import '../l10n.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';

/// The products: every one, or those of [category], in a grid of as many
/// columns as fit.
class CatalogScreen extends StatelessWidget {
  /// Creates the screen.
  const CatalogScreen({
    super.key,
    required this.navigator,
    this.category,
    this.catalog = shopCatalog,
  });

  /// Opens the pages.
  final ShopNavigator navigator;

  /// The aisle shown, every product when null.
  final ShopCategory? category;

  /// The products.
  final List<ShopProduct> catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final products = [
      for (final product in catalog)
        if (category == null || product.category == category) product,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hero(catalog: catalog),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in [null, ...ShopCategory.values])
              ChoiceChip(
                label: Text(l10n.categoryLabel(category)),
                selected: this.category == category,
                onSelected: (_) => navigator.open(ShopRoute.catalog(category)),
              ),
          ],
        ),
        const SizedBox(height: 20),
        ResponsiveGrid(
          minItemWidth: 220,
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final product in products) ProductCard(product: product),
          ],
        ),
      ],
    );
  }
}

/// The top of the catalog: what the shop is, three of its products.
class _Hero extends StatelessWidget {
  const _Hero({required this.catalog});

  final List<ShopProduct> catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    // A jar, a bottle, a bag.
    final shown = [
      for (final shape in ShopShape.values)
        for (final product in catalog.where((p) => p.shape == shape).take(1))
          product,
    ];
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(shopSeedColor.withValues(alpha: 0.06), shopCream),
            Color.alphaBlend(shopSeedColor.withValues(alpha: 0.16), shopCream),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.heroTitle,
                    style: text.headlineMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: shopInk,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.heroText,
                  style: text.bodyLarge.copyWith(color: shopInk),
                ),
              ],
            ),
          ),
          if (wide) ...[
            const SizedBox(width: 24),
            for (final product in shown)
              ProductPicture(
                product,
                height: 120,
                width: 88,
                background: false,
              ),
          ],
        ],
      ),
    );
  }
}

/// A product in the grid: its picture, name, description and lowest
/// price, a link to its page.
class ProductCard extends StatelessWidget {
  /// Creates the card.
  const ProductCard({super.key, required this.product});

  /// The product.
  final ShopProduct product;

  @override
  Widget build(BuildContext context) {
    final language = context.shopLanguage;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    const radius = BorderRadius.all(Radius.circular(16));
    return Card(
      child: RouteLink(
        route: ShopRoute.product(product.id),
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProductPicture(
              product,
              height: 150,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name.of(language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: shopInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description.of(language),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.fromPrice(
                      formatPrice(product.fromPrice, language),
                    ),
                    style: text.labelLarge.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
