import 'package:funi_shop/funi_shop.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// Each page at its path (`/product/quince-jam`), on the web.
void main() =>
    funiUiFlutter.runApp(const ShopApp(), urlStrategy: FuniUrlStrategy.path);
