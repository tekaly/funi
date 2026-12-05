// jaspr_test's component tester: the VM only (run_ci also runs chrome,
// shop_browser_test types in the page). The clicks of a purchase: an
// aisle, a product link, the cart, the checkout sent empty.
@TestOn('vm')
library;

import 'package:funi_shop/funi_shop.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

/// The element around [text] that takes the click (jaspr_test does not
/// bubble the events): a button, a link, a chip.
Finder _clickable(Finder text) => find
    .ancestor(
      of: text,
      matching: find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            (component.events?.containsKey('click') ?? false),
      ),
    )
    .first;

/// The element labelled [label] (an icon button, by its tooltip).
Finder _labelled(String label) => find.byComponentPredicate(
  (component) =>
      component is DomComponent && component.attributes?['aria-label'] == label,
);

void main() {
  testComponents('an aisle, a product, the cart, the checkout empty', (
    tester,
  ) async {
    tester.pumpComponent(funiUiJaspr.component(const ShopApp(language: 'en')));
    await tester.pump();
    expect(find.text('From our orchard to your table'), findsOneComponent);
    expect(find.text('Quince jam'), findsOneComponent);

    await tester.click(_clickable(find.text('Drinks')));
    expect(find.text('Quince jam'), findsNothing);
    expect(find.text('Pear juice'), findsOneComponent);

    // The card: a link (`<a href>`) followed in place.
    final link = _clickable(find.text('Pear juice'));
    expect(
      (link.evaluate().single.component as DomComponent).attributes?['href'],
      '#/product/pear-juice',
    );
    await tester.click(link);
    expect(find.text('€4.20'), findsOneComponent);
    await tester.click(_clickable(find.text('Add to cart')));
    expect(
      find.text('Added to your cart: 1 × Pear juice, 75 cl'),
      findsOneComponent,
    );

    await tester.click(_labelled('Cart'));
    expect(find.text('Your cart'), findsOneComponent);
    await tester.click(_labelled('One more'));
    // The line total and the cart total.
    expect(find.text('€8.40'), findsNComponents(3));

    await tester.click(_clickable(find.text('Checkout')));
    expect(
      find.text('A demo shop: no order is sent, nothing is paid.'),
      findsOneComponent,
    );
    await tester.click(_clickable(find.text('Place the order')));
    expect(find.text('Required'), findsNComponents(2));
    expect(find.text('Your order'), findsOneComponent);
  });

  testComponents('opened at a url, an unknown one opens the catalog', (
    tester,
  ) async {
    // On the VM the location is given; in the browser, the url says.
    tester.pumpComponent(
      funiUiJaspr.component(
        const ShopApp(language: 'fr'),
        location: Uri.parse('/product/walnuts'),
        urlStrategy: FuniUrlStrategy.path,
      ),
    );
    await tester.pump();
    expect(find.text('Cerneaux de noix'), findsOneComponent);
    expect(find.text('7,50 €'), findsOneComponent);
    await tester.click(_clickable(find.text('Retour à la boutique')));
    expect(find.text('Cerneaux de noix'), findsOneComponent);
    expect(find.text('Confiture de coing'), findsNothing);
  });

  testComponents('an unknown url opens the catalog', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const ShopApp(language: 'en'),
        location: Uri.parse('/product/nope'),
        urlStrategy: FuniUrlStrategy.path,
      ),
    );
    await tester.pump();
    expect(find.text('From our orchard to your table'), findsOneComponent);
  });
}
