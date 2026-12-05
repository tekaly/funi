// A purchase in a real page (`dart test -p chrome`): the format and the
// quantity picked in the DropdownMenus (their menus), the checkout
// form typed in, the order placed; the url of each page in the hash (the
// strategy of a component by default).
@TestOn('browser')
library;

import 'package:funi_shop/funi_shop.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

/// The text of the app.
String _text() => web.document.querySelector('.funi-app')!.textContent ?? '';

/// The element to click whose label, title or text is [text] (or starts
/// with it: a tile and its subtitle).
web.HTMLElement _find(String text) {
  final all = web.document.querySelectorAll(
    'button, a, label, [role=button], [role=radio], [aria-label], [title]',
  );
  final elements = [
    for (var i = 0; i < all.length; i++) all.item(i)! as web.HTMLElement,
  ];
  for (final test in <bool Function(web.HTMLElement)>[
    (e) =>
        e.getAttribute('aria-label') == text || e.getAttribute('title') == text,
    (e) => e.textContent?.trim() == text,
    (e) => e.textContent?.trim().startsWith(text) ?? false,
  ]) {
    for (final element in elements) {
      if (test(element)) {
        return element;
      }
    }
  }
  throw StateError('not found: $text');
}

Future<void> _click(String text) async {
  _find(text).click();
  await _settle();
}

/// Picks the entry [index] of the DropdownMenu [menu]: on a desktop its
/// field is a text field, a press opens its menu and the row is clicked;
/// elsewhere it is the native list of the browser.
Future<void> _pick(int menu, int index) async {
  final field =
      web.document
              .querySelectorAll(
                'input.funi-dropdown-input, select.funi-dropdown-select',
              )
              .item(menu)!
          as web.HTMLElement;
  if (field.tagName.toLowerCase() == 'select') {
    (field as web.HTMLSelectElement).value = '$index';
    field.dispatchEvent(web.Event('change', web.EventInit(bubbles: true)));
  } else {
    field.dispatchEvent(
      web.MouseEvent(
        'mousedown',
        web.MouseEventInit(bubbles: true, cancelable: true, button: 0),
      ),
    );
    await _settle();
    (web.document.querySelectorAll('.funi-menu-item').item(index)!
            as web.HTMLElement)
        .click();
  }
  await _settle();
}

/// Types [value] in the text field [index] of the page.
Future<void> _type(int index, String value) async {
  final input =
      web.document
              .querySelectorAll(
                'input:not([type=radio]):not(.funi-dropdown-input)',
              )
              .item(index)!
          as web.HTMLInputElement;
  input.value = value;
  input.dispatchEvent(web.Event('input', web.EventInit(bubbles: true)));
  await _settle();
}

void main() {
  testClient('a purchase: the menus, the form typed in, thanks', (
    tester,
  ) async {
    web.window.location.hash = '#/product/pear-juice';
    tester.pumpComponent(funiUiJaspr.component(const ShopApp(language: 'en')));
    await _settle();
    expect(_text(), contains('€4.20'));
    await _pick(0, 1);
    expect(_text(), contains('€22.80'));
    await _pick(1, 1);
    await _click('Add to cart');
    expect(
      _text(),
      contains('Added to your cart: 2 × Pear juice, Case of 6 × 75 cl'),
    );
    await _click('View the cart');
    expect(web.window.location.hash, '#/cart');
    await _click('One more');
    expect(_text(), contains('€68.40'));

    await _click('Checkout');
    expect(web.window.location.hash, '#/checkout');
    await _type(0, 'Ada');
    await _type(1, 'ada@example.com');
    await _click('Home delivery');
    await _type(2, '1 rue des Pommiers');
    await _type(3, '69000');
    await _type(4, 'Lyon');
    await _click('Place the order');

    expect(web.window.location.hash, '#/thanks');
    expect(_text(), contains('Thank you, Ada!'));
    expect(_text(), contains('3 × Pear juice, Case of 6 × 75 cl'));
    // Free from 45 euros.
    expect(_text(), contains('Free'));
    // The cart emptied: no badge.
    expect(
      _find('Cart').closest('.funi-stack')!.querySelector('.funi-positioned'),
      isNull,
    );
  });
}
