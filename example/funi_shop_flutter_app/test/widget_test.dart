// The shop run by Flutter: a purchase through the real widgets (a product
// card, its DropdownMenus, the cart, the checkout form), the url of each
// page reported, a url opened, the back button.
import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter/widgets.dart' show EditableText, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_shop/funi_shop.dart';
import 'package:funi_ui_flutter/funi_ui_flutter.dart';

/// A navigation message of the platform (a url opened, the back button).
Future<void> _platform(WidgetTester tester, MethodCall call) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    SystemChannels.navigation.codec.encodeMethodCall(call),
    (_) {},
  );
  await tester.pumpAndSettle();
}

/// Taps [finder] and settles; a link goes through the navigation channel
/// of the engine first.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// Records the urls the app reports.
List<String> _urls(WidgetTester tester) {
  final urls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.navigation,
    (call) async {
      if (call.method == 'routeInformationUpdated') {
        final arguments = call.arguments as Map<Object?, Object?>;
        urls.add((arguments['uri'] ?? arguments['location']).toString());
      }
      return null;
    },
  );
  return urls;
}

Future<void> _start(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1280, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(funiUiFlutter.widget(const ShopApp(language: 'en')));
  await tester.pumpAndSettle();
}

void main() {
  // The font of the app, loaded once before the tests: a font file
  // arriving during a test changes its layout and leaves a frame
  // callback behind.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await funiUiFlutter.loadFonts(shopFonts);
  });

  testWidgets('an aisle, a product, the cart, the checkout, thanks', (
    tester,
  ) async {
    final urls = _urls(tester);
    await _start(tester);
    expect(find.text('From our orchard to your table'), findsOneWidget);
    expect(find.text('Quince jam'), findsOneWidget);

    await _tap(tester, find.text('Drinks'));
    expect(find.text('Quince jam'), findsNothing);
    expect(find.text('Pear juice'), findsOneWidget);
    expect(urls.last, '/category/drinks');

    // The card: a link to the product.
    await _tap(tester, find.text('Pear juice'));
    expect(urls.last, '/product/pear-juice');
    expect(find.text('€4.20'), findsOneWidget);
    // The label is in the width sizer of the menu too.
    await _tap(tester, find.text('Format').first);
    await _tap(tester, find.text('Case of 6 × 75 cl · €22.80').last);
    expect(find.text('€22.80'), findsOneWidget);
    await _tap(tester, find.text('Quantity').first);
    await _tap(tester, find.text('2').last);
    await _tap(tester, find.text('Add to cart'));
    expect(
      find.text('Added to your cart: 2 × Pear juice, Case of 6 × 75 cl'),
      findsOneWidget,
    );

    await _tap(tester, find.text('View the cart'));
    expect(urls.last, '/cart');
    expect(find.text('Your cart'), findsOneWidget);
    // The line total and the cart total.
    expect(find.text('€45.60'), findsNWidgets(3));
    await _tap(tester, find.byTooltip('One more'));
    expect(find.text('€68.40'), findsNWidgets(3));

    await _tap(tester, find.text('Checkout'));
    expect(urls.last, '/checkout');
    expect(
      find.text('A demo shop: no order is sent, nothing is paid.'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Place the order'));
    expect(find.text('Required'), findsNWidgets(2));
    await tester.enterText(find.byType(EditableText).at(0), 'Ada');
    await tester.enterText(find.byType(EditableText).at(1), 'ada@example');
    await _tap(tester, find.text('Home delivery'));
    await _tap(tester, find.text('Place the order'));
    expect(find.text('Not an email address'), findsOneWidget);
    expect(find.text('Required'), findsNWidgets(3));
    // Free from 45 euros.
    expect(find.text('Free'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).at(1), 'ada@example.com');
    await tester.enterText(
      find.byType(EditableText).at(2),
      '1 rue des Pommiers',
    );
    await tester.enterText(find.byType(EditableText).at(3), '69000');
    await tester.enterText(find.byType(EditableText).at(4), 'Lyon');
    await _tap(tester, find.text('Place the order'));

    expect(urls.last, '/thanks');
    expect(find.text('Thank you, Ada!'), findsOneWidget);
    expect(
      find.text('This was a demo: nothing was sent, nothing was paid.'),
      findsOneWidget,
    );
    expect(find.text('3 × Pear juice, Case of 6 × 75 cl'), findsOneWidget);
    // The cart emptied: no badge.
    expect(find.text('3'), findsNothing);

    await _tap(tester, find.text('FR'));
    expect(find.text('Merci, Ada !'), findsOneWidget);
    expect(find.text('3 × Jus de poire, Carton de 6 × 75 cl'), findsOneWidget);
  });

  testWidgets('a url opened, the back button, an unknown url', (tester) async {
    final urls = _urls(tester);
    await _start(tester);
    await _platform(
      tester,
      const MethodCall('pushRouteInformation', {
        'location': '/product/walnuts',
        'state': null,
      }),
    );
    expect(find.text('Walnut kernels'), findsOneWidget);
    expect(find.text('€7.50'), findsOneWidget);
    // Back: its aisle.
    await _platform(tester, const MethodCall('popRoute'));
    expect(urls.last, '/category/pantry');
    expect(find.text('Walnut kernels'), findsOneWidget);
    expect(find.text('Quince jam'), findsNothing);
    await _platform(
      tester,
      const MethodCall('pushRouteInformation', {
        'location': '/product/nope',
        'state': null,
      }),
    );
    expect(find.text('From our orchard to your table'), findsOneWidget);
    expect(find.text('Quince jam'), findsOneWidget);
  });
}
