import 'package:funi_ui/funi_ui_material.dart';

/// A text in the two languages of the shop.
class ShopText {
  /// Creates the text, in English and in French.
  const ShopText(this.en, this.fr);

  /// The English text.
  final String en;

  /// The French text.
  final String fr;

  /// The text in [language] (`en`, `fr`), the English one for any other.
  String of(String language) => language == 'fr' ? fr : en;
}

/// The aisles of the shop, each at `/category/<name>`.
enum ShopCategory {
  /// Jams, butters and honey.
  spreads,

  /// Juices.
  drinks,

  /// Dried fruits, nuts, vinegar.
  pantry,
}

/// The container a product is drawn in (with funi boxes, no image).
enum ShopShape {
  /// A jar and its lid.
  jar,

  /// A bottle, its neck and its cap.
  bottle,

  /// A paper bag, folded.
  bag,
}

/// A format of a product, at its price.
class ShopFormat {
  /// Creates the format [id], [label], at [price] cents.
  const ShopFormat(this.id, this.label, this.price);

  /// Its id among the formats of the product.
  final String id;

  /// Its label (`250 g`, `6 × 75 cl`).
  final ShopText label;

  /// Its price, in cents of euro.
  final int price;
}

/// A product of the shop.
class ShopProduct {
  /// Creates the product.
  const ShopProduct({
    required this.id,
    required this.number,
    required this.category,
    required this.name,
    required this.description,
    required this.shape,
    required this.color,
    required this.formats,
  });

  /// Its id, in its url (`/product/<id>`).
  final String id;

  /// The number on its label (`Nº 3`).
  final int number;

  /// Its aisle.
  final ShopCategory category;

  /// Its name.
  final ShopText name;

  /// A sentence or two about it.
  final ShopText description;

  /// The container of its drawing.
  final ShopShape shape;

  /// The color of what is inside.
  final Color color;

  /// Its formats, the first one chosen by default.
  final List<ShopFormat> formats;

  /// Its lowest price, in cents.
  int get fromPrice =>
      formats.map((format) => format.price).reduce((a, b) => a < b ? a : b);

  /// The format [id], null if none.
  ShopFormat? format(String id) {
    for (final format in formats) {
      if (format.id == id) {
        return format;
      }
    }
    return null;
  }
}

/// The products of Brumaverger, an orchard that does not exist.
const shopCatalog = <ShopProduct>[
  ShopProduct(
    id: 'quince-jam',
    number: 1,
    category: ShopCategory.spreads,
    name: ShopText('Quince jam', 'Confiture de coing'),
    description: ShopText(
      'Quinces cooked slowly with a little lemon, until they turn amber.',
      "Des coings cuits lentement avec un peu de citron, jusqu'à devenir "
          'ambrés.',
    ),
    shape: ShopShape.jar,
    color: Color(0xFFD9932B),
    formats: [
      ShopFormat('250g', ShopText('250 g', '250 g'), 480),
      ShopFormat('450g', ShopText('450 g', '450 g'), 790),
    ],
  ),
  ShopProduct(
    id: 'plum-jam',
    number: 2,
    category: ShopCategory.spreads,
    name: ShopText('Plum and cinnamon jam', 'Confiture prune-cannelle'),
    description: ShopText(
      'Late plums from the old trees, a stick of cinnamon in each batch.',
      'Des prunes tardives des vieux arbres, un bâton de cannelle par '
          'chaudron.',
    ),
    shape: ShopShape.jar,
    color: Color(0xFF6E2A4F),
    formats: [
      ShopFormat('250g', ShopText('250 g', '250 g'), 520),
      ShopFormat('450g', ShopText('450 g', '450 g'), 840),
    ],
  ),
  ShopProduct(
    id: 'apple-butter',
    number: 3,
    category: ShopCategory.spreads,
    name: ShopText('Apple butter', 'Beurre de pomme'),
    description: ShopText(
      'Apples reduced for a whole day into a dark, spiced spread.',
      'Des pommes réduites toute une journée en une pâte sombre et épicée.',
    ),
    shape: ShopShape.jar,
    color: Color(0xFF9A5226),
    formats: [ShopFormat('220g', ShopText('220 g', '220 g'), 560)],
  ),
  ShopProduct(
    id: 'orchard-honey',
    number: 4,
    category: ShopCategory.spreads,
    name: ShopText('Orchard blossom honey', 'Miel de fleurs du verger'),
    description: ShopText(
      'From the hives between the apple rows, harvested once in June.',
      'Des ruches entre les rangs de pommiers, récolté une fois en juin.',
    ),
    shape: ShopShape.jar,
    color: Color(0xFFE5B02F),
    formats: [
      ShopFormat('250g', ShopText('250 g', '250 g'), 650),
      ShopFormat('500g', ShopText('500 g', '500 g'), 1190),
      ShopFormat('1kg', ShopText('1 kg', '1 kg'), 2100),
    ],
  ),
  ShopProduct(
    id: 'apple-juice',
    number: 5,
    category: ShopCategory.drinks,
    name: ShopText('Cloudy apple juice', 'Jus de pomme trouble'),
    description: ShopText(
      'Pressed from four varieties, neither filtered nor sweetened.',
      'Pressé à partir de quatre variétés, ni filtré ni sucré.',
    ),
    shape: ShopShape.bottle,
    color: Color(0xFFD7B23E),
    formats: [
      ShopFormat('75cl', ShopText('75 cl', '75 cl'), 390),
      ShopFormat(
        '6x75cl',
        ShopText('Case of 6 × 75 cl', 'Carton de 6 × 75 cl'),
        2100,
      ),
    ],
  ),
  ShopProduct(
    id: 'pear-juice',
    number: 6,
    category: ShopCategory.drinks,
    name: ShopText('Pear juice', 'Jus de poire'),
    description: ShopText(
      'Soft and round, from the pears too ripe to travel.',
      'Doux et rond, fait des poires trop mûres pour voyager.',
    ),
    shape: ShopShape.bottle,
    color: Color(0xFFA3AE45),
    formats: [
      ShopFormat('75cl', ShopText('75 cl', '75 cl'), 420),
      ShopFormat(
        '6x75cl',
        ShopText('Case of 6 × 75 cl', 'Carton de 6 × 75 cl'),
        2280,
      ),
    ],
  ),
  ShopProduct(
    id: 'apple-elderflower',
    number: 7,
    category: ShopCategory.drinks,
    name: ShopText('Sparkling apple and elderflower', 'Pétillant pomme-sureau'),
    description: ShopText(
      'Apple juice, elderflowers from the hedges, a few bubbles. No alcohol.',
      'Du jus de pomme, des fleurs de sureau des haies, quelques bulles. '
          'Sans alcool.',
    ),
    shape: ShopShape.bottle,
    color: Color(0xFFB9C978),
    formats: [ShopFormat('75cl', ShopText('75 cl', '75 cl'), 540)],
  ),
  ShopProduct(
    id: 'apple-chips',
    number: 8,
    category: ShopCategory.pantry,
    name: ShopText('Dried apple chips', 'Chips de pomme séchée'),
    description: ShopText(
      'Thin slices dried at low heat, crisp, nothing added.',
      'Des tranches fines séchées à basse température, croustillantes, sans '
          'rien ajouter.',
    ),
    shape: ShopShape.bag,
    color: Color(0xFFC4503A),
    formats: [
      ShopFormat('80g', ShopText('80 g', '80 g'), 360),
      ShopFormat('200g', ShopText('200 g', '200 g'), 780),
    ],
  ),
  ShopProduct(
    id: 'cider-vinegar',
    number: 9,
    category: ShopCategory.pantry,
    name: ShopText('Apple cider vinegar', 'Vinaigre de cidre'),
    description: ShopText(
      'Aged a year in oak barrels, for salads and pickles.',
      'Vieilli un an en fût de chêne, pour les salades et les pickles.',
    ),
    shape: ShopShape.bottle,
    color: Color(0xFF8E4F22),
    formats: [ShopFormat('50cl', ShopText('50 cl', '50 cl'), 490)],
  ),
  ShopProduct(
    id: 'walnuts',
    number: 10,
    category: ShopCategory.pantry,
    name: ShopText('Walnut kernels', 'Cerneaux de noix'),
    description: ShopText(
      'From the walnut trees at the edge of the orchard, shelled by hand.',
      'Des noyers en bordure du verger, décortiqués à la main.',
    ),
    shape: ShopShape.bag,
    color: Color(0xFF8A6A45),
    formats: [ShopFormat('250g', ShopText('250 g', '250 g'), 750)],
  ),
];

/// The product [id] of [catalog], null if none.
ShopProduct? shopProductOf(
  String id, {
  List<ShopProduct> catalog = shopCatalog,
}) {
  for (final product in catalog) {
    if (product.id == id) {
      return product;
    }
  }
  return null;
}
