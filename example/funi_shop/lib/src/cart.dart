import 'package:funi_ui/funi_ui_material.dart';

import 'catalog.dart';
import 'format.dart';

/// A line of the cart: a product in a format, its quantity.
class ShopCartLine {
  /// Creates the line.
  const ShopCartLine(this.product, this.format, this.quantity);

  /// The product.
  final ShopProduct product;

  /// Its format.
  final ShopFormat format;

  /// How many, 1 to [ShopCart.maxQuantity].
  final int quantity;

  /// Its price, in cents.
  int get total => format.price * quantity;

  /// Its key in the cart: one line per product and format.
  String get key => '${product.id}/${format.id}';
}

/// Where the cart is kept between two visits (the local storage of the
/// browser on the web): its lines as text, null for none.
abstract interface class ShopCartStore {
  /// The cart kept, null if none.
  String? read();

  /// Keeps [cart], null to forget it.
  void write(String? cart);
}

/// The cart: its lines, in the order they were added, kept in [store].
class ShopCart extends ChangeNotifier {
  /// Creates the cart, with the lines kept in [store].
  ShopCart({this.store, this.catalog = shopCatalog}) {
    _lines.addAll(decode(store?.read(), catalog: catalog));
  }

  /// The most of a line.
  static const maxQuantity = 99;

  /// Where the cart is kept, in memory only when null.
  final ShopCartStore? store;

  /// The products.
  final List<ShopProduct> catalog;

  final _lines = <ShopCartLine>[];

  /// Its lines.
  List<ShopCartLine> get lines => List.unmodifiable(_lines);

  /// Whether it has no line.
  bool get isEmpty => _lines.isEmpty;

  /// The number of items.
  int get count => _lines.fold(0, (count, line) => count + line.quantity);

  /// The price of its lines, in cents.
  int get subtotal => _lines.fold(0, (total, line) => total + line.total);

  /// Adds [quantity] [product] in [format], to its line if any.
  void add(ShopProduct product, ShopFormat format, [int quantity = 1]) {
    final key = '${product.id}/${format.id}';
    final index = _lines.indexWhere((line) => line.key == key);
    if (index < 0) {
      _lines.add(ShopCartLine(product, format, _clamp(quantity)));
    } else {
      final line = _lines[index];
      _lines[index] = ShopCartLine(
        product,
        format,
        _clamp(line.quantity + quantity),
      );
    }
    _changed();
  }

  /// Sets the quantity of [line], removing it at 0.
  void setQuantity(ShopCartLine line, int quantity) {
    final index = _lines.indexWhere((other) => other.key == line.key);
    if (index < 0) {
      return;
    }
    if (quantity <= 0) {
      _lines.removeAt(index);
    } else {
      _lines[index] = ShopCartLine(line.product, line.format, _clamp(quantity));
    }
    _changed();
  }

  /// Removes [line].
  void remove(ShopCartLine line) => setQuantity(line, 0);

  /// Empties the cart.
  void clear() {
    if (_lines.isNotEmpty) {
      _lines.clear();
      _changed();
    }
  }

  static int _clamp(int quantity) => quantity.clamp(1, maxQuantity);

  void _changed() {
    store?.write(_lines.isEmpty ? null : encode(_lines));
    notifyListeners();
  }

  /// [lines] as text: `<product>/<format>/<quantity>`, comma separated.
  static String encode(Iterable<ShopCartLine> lines) => lines
      .map((line) => '${line.product.id}/${line.format.id}/${line.quantity}')
      .join(',');

  /// The lines of [text] ([encode]), the unknown products and formats
  /// skipped.
  static List<ShopCartLine> decode(
    String? text, {
    List<ShopProduct> catalog = shopCatalog,
  }) {
    final lines = <String, ShopCartLine>{};
    for (final item in (text ?? '').split(',')) {
      if (item.split('/') case [final productId, final formatId, final count]) {
        final product = shopProductOf(productId, catalog: catalog);
        final format = product?.format(formatId);
        final quantity = int.tryParse(count);
        if (product != null && format != null && quantity != null) {
          if (quantity > 0) {
            final line = ShopCartLine(product, format, _clamp(quantity));
            lines[line.key] = line;
          }
        }
      }
    }
    return lines.values.toList();
  }
}

/// How an order reaches its buyer.
enum ShopDelivery {
  /// At the orchard, on Saturday mornings: free.
  pickup,

  /// At home: [shopDeliveryPrice], free from [shopFreeDeliveryFrom].
  home,
}

/// The price of [delivery] for a [subtotal], in cents.
int shopDeliveryPriceOf(ShopDelivery delivery, int subtotal) =>
    switch (delivery) {
      ShopDelivery.pickup => 0,
      ShopDelivery.home =>
        subtotal >= shopFreeDeliveryFrom ? 0 : shopDeliveryPrice,
    };

/// An order placed at the checkout: in the app only, nothing is sent.
class ShopOrder {
  /// Creates the order.
  const ShopOrder({
    required this.name,
    required this.email,
    required this.delivery,
    required this.lines,
    this.address,
  });

  /// The name of the buyer.
  final String name;

  /// Their email.
  final String email;

  /// How it is delivered.
  final ShopDelivery delivery;

  /// The address of a home delivery, on one line.
  final String? address;

  /// Its lines.
  final List<ShopCartLine> lines;

  /// The price of its lines, in cents.
  int get subtotal => lines.fold(0, (total, line) => total + line.total);

  /// The price of the delivery, in cents.
  int get deliveryPrice => shopDeliveryPriceOf(delivery, subtotal);

  /// What it costs, in cents.
  int get total => subtotal + deliveryPrice;
}
