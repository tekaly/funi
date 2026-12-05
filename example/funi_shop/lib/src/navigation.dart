import 'package:funi_ui/funi_ui_material.dart';

import 'catalog.dart';

/// The pages of the shop.
enum ShopPage {
  /// The products, all or those of an aisle.
  catalog,

  /// A product.
  product,

  /// The cart.
  cart,

  /// The checkout form.
  checkout,

  /// The order placed.
  thanks,
}

/// Where the shop is: a page and its argument, each at its path.
class ShopRoute {
  /// The products, those of [category] when given (`/`,
  /// `/category/<name>`).
  const ShopRoute.catalog([this.category]) : page = ShopPage.catalog, id = '';

  /// The product [id] (`/product/<id>`).
  const ShopRoute.product(this.id) : page = ShopPage.product, category = null;

  /// The cart (`/cart`).
  const ShopRoute.cart() : page = ShopPage.cart, id = '', category = null;

  /// The checkout (`/checkout`).
  const ShopRoute.checkout()
    : page = ShopPage.checkout,
      id = '',
      category = null;

  /// The order placed (`/thanks`).
  const ShopRoute.thanks() : page = ShopPage.thanks, id = '', category = null;

  /// The route of a url path, null when unknown (an unknown product
  /// included).
  static ShopRoute? fromPath(
    String path, {
    List<ShopProduct> catalog = shopCatalog,
  }) {
    final segments = Uri(path: path).pathSegments.where((s) => s.isNotEmpty);
    switch (segments.toList()) {
      case []:
        return const ShopRoute.catalog();
      case ['category', final name]:
        for (final category in ShopCategory.values) {
          if (category.name == name) {
            return ShopRoute.catalog(category);
          }
        }
      case ['product', final id]
          when shopProductOf(id, catalog: catalog) != null:
        return ShopRoute.product(id);
      case ['cart']:
        return const ShopRoute.cart();
      case ['checkout']:
        return const ShopRoute.checkout();
      case ['thanks']:
        return const ShopRoute.thanks();
    }
    return null;
  }

  /// The page.
  final ShopPage page;

  /// The aisle of [ShopPage.catalog], null for every product.
  final ShopCategory? category;

  /// The product of [ShopPage.product].
  final String id;

  /// Its url path.
  String get path => switch (page) {
    ShopPage.catalog => switch (category) {
      final category? => '/category/${category.name}',
      null => '/',
    },
    ShopPage.product => '/product/$id',
    ShopPage.cart => '/cart',
    ShopPage.checkout => '/checkout',
    ShopPage.thanks => '/thanks',
  };

  /// Its url, relative to the app.
  Uri get uri => Uri(path: path);

  @override
  bool operator ==(Object other) => other is ShopRoute && other.path == path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'ShopRoute($path)';
}

/// The url of each route: its path (`/product/quince-jam`,
/// `#/product/quince-jam` in the hash url strategy); an unknown url opens
/// the catalog.
class ShopRouteParser extends RouteInformationParser<ShopRoute> {
  /// Creates the parser.
  const ShopRouteParser();

  @override
  Future<ShopRoute> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(
        ShopRoute.fromPath(routeInformation.uri.path) ??
            const ShopRoute.catalog(),
      );

  @override
  RouteInformation restoreRouteInformation(ShopRoute configuration) =>
      RouteInformation(uri: configuration.uri);
}

/// Opens a page.
abstract interface class ShopNavigator {
  /// Shows [route].
  void open(ShopRoute route);
}

/// The router of the shop: one page at a time, its url in the address bar.
class ShopRouterDelegate extends RouterDelegate<ShopRoute>
    with ChangeNotifier
    implements ShopNavigator {
  /// Creates the delegate, on the catalog.
  ShopRouterDelegate(this.builder);

  /// Builds the app on a route.
  final Widget Function(ShopRoute route, ShopNavigator navigator) builder;

  var _route = const ShopRoute.catalog();

  @override
  ShopRoute get currentConfiguration => _route;

  @override
  Future<void> setNewRoutePath(ShopRoute configuration) {
    _route = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  void open(ShopRoute route) {
    if (route != _route) {
      _route = route;
      notifyListeners();
    }
  }

  /// The system back button: from the checkout to the cart, from a product
  /// to its aisle, from another page to the catalog, out of the app from
  /// the catalog.
  @override
  Future<bool> popRoute() {
    final route = _route;
    final ShopRoute back;
    switch (route.page) {
      case ShopPage.catalog when route.category == null:
        return SynchronousFuture(false);
      case ShopPage.checkout:
        back = const ShopRoute.cart();
      case ShopPage.product:
        back = ShopRoute.catalog(shopProductOf(route.id)?.category);
      default:
        back = const ShopRoute.catalog();
    }
    open(back);
    return SynchronousFuture(true);
  }

  @override
  Widget build(BuildContext context) => builder(_route, this);
}
