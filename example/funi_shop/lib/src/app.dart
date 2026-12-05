import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_web.dart' show DocumentHead;
import 'package:funi_ui/link.dart';

import 'cart.dart';
import 'catalog.dart';
import 'l10n.dart';
import 'navigation.dart';
import 'screens/cart.dart';
import 'screens/catalog.dart';
import 'screens/checkout.dart';
import 'screens/product.dart';
import 'screens/thanks.dart';
import 'style.dart';
import 'widgets.dart';

/// Brumaverger, a fictional orchard shop: its catalog, product pages,
/// cart and checkout, each page at its path (`/product/quince-jam`). A
/// demo: the checkout asks for no payment, nothing is sent.
class ShopApp extends StatefulWidget {
  /// Creates the shop.
  const ShopApp({super.key, this.language, this.languageStore, this.cartStore});

  /// The language at start (`en`, `fr`), else the stored one, else the
  /// user's (the browser's, the device's).
  final String? language;

  /// Where the language chosen in the top bar is kept (in memory when
  /// null).
  final ShopLanguageStore? languageStore;

  /// Where the cart is kept between two visits (in memory when null).
  final ShopCartStore? cartStore;

  @override
  State<ShopApp> createState() => _ShopAppState();
}

class _ShopAppState extends State<ShopApp> {
  late final _cart = ShopCart(store: widget.cartStore);

  /// The last order placed, shown at `/thanks`.
  ShopOrder? _order;

  late final _router = ShopRouterDelegate(
    (route, navigator) => ListenableBuilder(
      listenable: _cart,
      builder: (context, _) => ShopShell(
        route: route,
        navigator: navigator,
        cart: _cart,
        order: _order,
        onOrder: (order) => _order = order,
        onLanguage: _setLanguage,
      ),
    ),
  );

  /// The language chosen in the top bar, null for the user's.
  late var _language = _supported(
    widget.language ?? widget.languageStore?.read(),
  );

  static String? _supported(String? language) =>
      shopLanguages.containsKey(language) ? language : null;

  void _setLanguage(String language) {
    setState(() => _language = _supported(language));
    widget.languageStore?.write(_language);
  }

  @override
  void dispose() {
    _router.dispose();
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Brumaverger',
    debugShowCheckedModeBanner: false,
    theme: shopTheme,
    fonts: shopFonts,
    locale: switch (_language) {
      final language? => Locale(language),
      null => null,
    },
    supportedLocales: ShopLocalizations.supportedLocales,
    localizationsDelegates: ShopLocalizations.localizationsDelegates,
    routeInformationParser: const ShopRouteParser(),
    routerDelegate: _router,
  );
}

/// Where the language chosen in the top bar is kept (the local storage of
/// the browser on the web): `en`, `fr`, null for the user's.
abstract interface class ShopLanguageStore {
  /// The language kept, null if none.
  String? read();

  /// Keeps [language], null to forget it.
  void write(String? language);
}

/// The frame of every page: the top bar (the shop, the other language, the
/// cart), the page of [route], the footer; the title of the browser tab.
class ShopShell extends StatelessWidget {
  /// Creates the frame.
  const ShopShell({
    super.key,
    required this.route,
    required this.navigator,
    required this.cart,
    required this.onOrder,
    required this.onLanguage,
    this.order,
  });

  /// The page shown.
  final ShopRoute route;

  /// Opens the pages.
  final ShopNavigator navigator;

  /// The cart.
  final ShopCart cart;

  /// The last order placed.
  final ShopOrder? order;

  /// Keeps an order placed.
  final ValueChanged<ShopOrder> onOrder;

  /// Switches the language.
  final ValueChanged<String> onLanguage;

  String _title(ShopLocalizations l10n, String language) {
    final page = switch (route.page) {
      ShopPage.catalog => switch (route.category) {
        final category? => l10n.categoryLabel(category),
        null => l10n.appTagline,
      },
      ShopPage.product =>
        shopProductOf(route.id)?.name.of(language) ?? l10n.appTagline,
      ShopPage.cart => l10n.cartTitle,
      ShopPage.checkout => l10n.checkoutTitle,
      ShopPage.thanks => l10n.checkoutTitle,
    };
    return '$page · Brumaverger';
  }

  Widget _page() => switch (route.page) {
    ShopPage.catalog => CatalogScreen(
      navigator: navigator,
      category: route.category,
    ),
    ShopPage.product => switch (shopProductOf(route.id)) {
      final product? => ProductScreen(
        key: ValueKey(product.id),
        product: product,
        cart: cart,
        navigator: navigator,
      ),
      null => CatalogScreen(navigator: navigator),
    },
    ShopPage.cart => CartScreen(cart: cart, navigator: navigator),
    ShopPage.checkout => CheckoutScreen(
      cart: cart,
      navigator: navigator,
      onOrder: onOrder,
    ),
    ShopPage.thanks => ThanksScreen(navigator: navigator, order: order),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.shopLanguage;
    final theme = Theme.of(context);
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ShopLogo(),
        const SizedBox(width: 12),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Brumaverger',
              style: theme.textTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: shopInk,
              ),
            ),
            Text(
              l10n.appTagline,
              style: theme.textTheme.bodySmall.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
    return DocumentHead(
      title: _title(l10n, language),
      description: l10n.heroText,
      child: Scaffold(
        appBar: AppBar(
          title: Link(
            uri: const ShopRoute.catalog().uri,
            builder: (context, followLink) => followLink == null
                ? brand
                : InkWell(onTap: followLink, child: brand),
          ),
          actions: [
            TextButton(
              onPressed: () => onLanguage(l10n.otherLanguageCode),
              child: Text(l10n.otherLanguage),
            ),
            const SizedBox(width: 4),
            CartButton(
              count: cart.count,
              onPressed: () => navigator.open(const ShopRoute.cart()),
            ),
            const SizedBox(width: 12),
          ],
        ),
        // A new page starts at its top.
        body: SingleChildScrollView(
          key: ValueKey(route.path),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1080),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _page(),
                  const SizedBox(height: 48),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Text(
                    l10n.footer,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
