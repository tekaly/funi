import 'package:funi_ui/funi_ui_material.dart';

import '../cart.dart';
import '../format.dart';
import '../l10n.dart';
import '../navigation.dart';
import '../style.dart';
import '../widgets.dart';

/// The checkout: who, how it is delivered, the order and its total. No
/// payment field: a demo shop, nothing is sent, nothing is paid (a note
/// says so).
class CheckoutScreen extends StatefulWidget {
  /// Creates the screen.
  const CheckoutScreen({
    super.key,
    required this.cart,
    required this.navigator,
    required this.onOrder,
  });

  /// The cart ordered.
  final ShopCart cart;

  /// Opens the pages.
  final ShopNavigator navigator;

  /// Keeps the order placed (the app shows it on the next page).
  final ValueChanged<ShopOrder> onOrder;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _street = TextEditingController();
  final _postalCode = TextEditingController();
  final _city = TextEditingController();
  var _delivery = ShopDelivery.pickup;

  @override
  void dispose() {
    for (final controller in [_name, _email, _street, _postalCode, _city]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? context.l10n.required : null;

  String? _emailError(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) {
      return context.l10n.required;
    }
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : context.l10n.emailInvalid;
  }

  void _place() {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    final home = _delivery == ShopDelivery.home;
    widget.onOrder(
      ShopOrder(
        name: _name.text.trim(),
        email: _email.text.trim(),
        delivery: _delivery,
        address: home
            ? '${_street.text.trim()}, ${_postalCode.text.trim()} '
                  '${_city.text.trim()}'
            : null,
        lines: widget.cart.lines,
      ),
    );
    widget.cart.clear();
    widget.navigator.open(const ShopRoute.thanks());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.shopLanguage;
    final text = Theme.of(context).textTheme;
    final cart = widget.cart;
    final title = Semantics(
      header: true,
      child: Text(
        l10n.checkoutTitle,
        style: text.headlineSmall.copyWith(
          fontWeight: FontWeight.w700,
          color: shopInk,
        ),
      ),
    );
    if (cart.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          EmptyCart(navigator: widget.navigator),
        ],
      );
    }
    final home = _delivery == ShopDelivery.home;
    final form = Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: l10n.fieldName),
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              decoration: InputDecoration(labelText: l10n.fieldEmail),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              validator: _emailError,
            ),
            const SizedBox(height: 24),
            Text(l10n.deliveryTitle, style: text.titleMedium),
            const SizedBox(height: 8),
            RadioGroup<ShopDelivery>(
              groupValue: _delivery,
              onChanged: (delivery) {
                if (delivery != null) {
                  setState(() => _delivery = delivery);
                }
              },
              child: Column(
                children: [
                  RadioListTile<ShopDelivery>(
                    value: ShopDelivery.pickup,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.pickup),
                    subtitle: Text(l10n.pickupDetail),
                  ),
                  RadioListTile<ShopDelivery>(
                    value: ShopDelivery.home,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.homeDelivery),
                    subtitle: Text(
                      l10n.homeDeliveryDetail(
                        formatPrice(shopDeliveryPrice, language),
                        formatPrice(shopFreeDeliveryFrom, language),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (home) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _street,
                decoration: InputDecoration(labelText: l10n.fieldStreet),
                autofillHints: const [AutofillHints.streetAddressLine1],
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: TextFormField(
                      controller: _postalCode,
                      decoration: InputDecoration(
                        labelText: l10n.fieldPostalCode,
                      ),
                      autofillHints: const [AutofillHints.postalCode],
                      textInputAction: TextInputAction.next,
                      validator: _required,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _city,
                      decoration: InputDecoration(labelText: l10n.fieldCity),
                      autofillHints: const [AutofillHints.addressCity],
                      validator: _required,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: _place, child: Text(l10n.placeOrder)),
          ],
        ),
      ),
    );
    final summary = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: OrderSummary(
          lines: cart.lines,
          deliveryPrice: shopDeliveryPriceOf(_delivery, cart.subtotal),
        ),
      ),
    );
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        const SizedBox(height: 16),
        ShopNote(child: Text(l10n.demoNote)),
        const SizedBox(height: 24),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: form),
              const SizedBox(width: 32),
              Expanded(flex: 2, child: summary),
            ],
          )
        else ...[
          summary,
          const SizedBox(height: 24),
          form,
        ],
      ],
    );
  }
}
