import 'package:funi_shop/funi_shop.dart';
import 'package:test/test.dart';

/// A cart store in memory.
class _MemoryStore implements ShopCartStore {
  String? value;

  @override
  String? read() => value;

  @override
  void write(String? cart) => value = cart;
}

void main() {
  test('the catalog: unique ids and numbers, a format each', () {
    expect(shopCatalog.map((p) => p.id).toSet(), hasLength(shopCatalog.length));
    expect(
      shopCatalog.map((p) => p.number).toSet(),
      hasLength(shopCatalog.length),
    );
    for (final product in shopCatalog) {
      expect(product.formats, isNotEmpty);
      expect(
        product.formats.map((f) => f.id).toSet(),
        hasLength(product.formats.length),
      );
    }
    for (final category in ShopCategory.values) {
      expect(shopCatalog.where((p) => p.category == category), isNotEmpty);
    }
    final honey = shopProductOf('orchard-honey')!;
    expect(honey.fromPrice, 650);
    expect(honey.format('1kg')!.price, 2100);
    expect(honey.format('2kg'), isNull);
    expect(shopProductOf('nope'), isNull);
  });

  test('prices in each language', () {
    expect(formatPrice(480, 'en'), '€4.80');
    expect(formatPrice(480, 'fr'), '4,80 €');
    expect(formatPrice(2105, 'en'), '€21.05');
    expect(formatPrice(0, 'fr'), '0,00 €');
  });

  test('the cart: lines merged, quantities, totals, kept in its store', () {
    final store = _MemoryStore();
    final cart = ShopCart(store: store);
    var changes = 0;
    cart.addListener(() => changes++);
    final jam = shopProductOf('quince-jam')!;
    final juice = shopProductOf('apple-juice')!;
    cart.add(jam, jam.formats.first, 2);
    cart.add(juice, juice.format('6x75cl')!);
    cart.add(jam, jam.formats.first);
    expect(cart.lines, hasLength(2));
    expect(cart.count, 4);
    expect(cart.subtotal, 3 * 480 + 2100);
    expect(store.value, 'quince-jam/250g/3,apple-juice/6x75cl/1');
    expect(changes, 3);

    // A new visit: the cart of the store.
    final again = ShopCart(store: store);
    expect(ShopCart.encode(again.lines), store.value);
    cart.setQuantity(cart.lines.first, 120);
    expect(cart.lines.first.quantity, ShopCart.maxQuantity);
    cart.remove(cart.lines.first);
    expect(cart.lines.single.product.id, 'apple-juice');
    cart.clear();
    expect(cart.isEmpty, isTrue);
    expect(store.value, isNull);
  });

  test('a stored cart: the unknown products, formats and counts skipped', () {
    final lines = ShopCart.decode(
      'quince-jam/250g/2,nope/250g/1,quince-jam/9kg/1,pear-juice/75cl/x,'
      'pear-juice/75cl/0,broken,walnuts/250g/3',
    );
    expect(ShopCart.encode(lines), 'quince-jam/250g/2,walnuts/250g/3');
    expect(ShopCart.decode(null), isEmpty);
    expect(ShopCart.decode(''), isEmpty);
  });

  test('the delivery: free pickup, home delivery free from 45 euros', () {
    expect(shopDeliveryPriceOf(ShopDelivery.pickup, 1000), 0);
    expect(shopDeliveryPriceOf(ShopDelivery.home, 1000), shopDeliveryPrice);
    expect(shopDeliveryPriceOf(ShopDelivery.home, shopFreeDeliveryFrom), 0);
    final jam = shopProductOf('plum-jam')!;
    final order = ShopOrder(
      name: 'Ada',
      email: 'ada@example.com',
      delivery: ShopDelivery.home,
      address: '1 rue des Pommiers, 69000 Lyon',
      lines: [ShopCartLine(jam, jam.formats.first, 2)],
    );
    expect(order.subtotal, 1040);
    expect(order.total, 1040 + shopDeliveryPrice);
  });

  test('each page at its path, the unknown ones null', () {
    const routes = [
      ShopRoute.catalog(),
      ShopRoute.catalog(ShopCategory.drinks),
      ShopRoute.product('pear-juice'),
      ShopRoute.cart(),
      ShopRoute.checkout(),
      ShopRoute.thanks(),
    ];
    for (final route in routes) {
      expect(ShopRoute.fromPath(route.path), route);
    }
    expect(
      const ShopRoute.catalog(ShopCategory.drinks).path,
      '/category/drinks',
    );
    expect(const ShopRoute.product('pear-juice').path, '/product/pear-juice');
    expect(ShopRoute.fromPath('/product/pear-juice/'), routes[2]);
    expect(ShopRoute.fromPath('/product/nope'), isNull);
    expect(ShopRoute.fromPath('/category/nope'), isNull);
    expect(ShopRoute.fromPath('/somewhere'), isNull);
  });

  test('the back button: checkout to cart, product to its aisle', () async {
    final opened = <ShopRoute>[];
    final router = ShopRouterDelegate((route, navigator) {
      throw UnimplementedError();
    })..addListener(() {});
    Future<bool> back(ShopRoute from) async {
      router.open(from);
      final popped = await router.popRoute();
      opened.add(router.currentConfiguration);
      return popped;
    }

    expect(await back(const ShopRoute.checkout()), isTrue);
    expect(await back(const ShopRoute.product('walnuts')), isTrue);
    expect(await back(const ShopRoute.thanks()), isTrue);
    expect(await back(const ShopRoute.catalog(ShopCategory.spreads)), isTrue);
    expect(opened, const [
      ShopRoute.cart(),
      ShopRoute.catalog(ShopCategory.pantry),
      ShopRoute.catalog(),
      ShopRoute.catalog(),
    ]);
    router.open(const ShopRoute.catalog());
    expect(await router.popRoute(), isFalse);
    router.dispose();
  });
}
