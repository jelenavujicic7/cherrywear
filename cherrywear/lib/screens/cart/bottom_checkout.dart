import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/account_session.dart';
import '../../services/local_orders.dart';
import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';

class CartBottomSheetWidget extends StatelessWidget {
  const CartBottomSheetWidget({super.key, required this.onShowProducts});
  final VoidCallback onShowProducts;

  String _price(num amount) {
    final formatted = amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (match) => '${match[1]}.',
        );
    return '$formatted RSD';
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final products = context.watch<ProductsProvider>();
    final subtotal = cart.getTotal(productsProvider: products);
    final shipping = CartProvider.shippingFor(subtotal);
    final shippingLabel = shipping == 0 ? 'Besplatna' : _price(shipping);
    final total = _price(subtotal + shipping);
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 4,
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton(
                    onPressed: onShowProducts,
                    child: const Text('Nastavi kupovinu'),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [const Text('Proizvodi'), Text(_price(subtotal))],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [const Text('Poštarina'), Text(shippingLabel)],
                  ),
                  Text(
                    'Besplatna poštarina za porudžbine preko ${_price(CartProvider.freeShippingThreshold)}.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ukupno'),
                      Text(
                        total,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (context) => SafeArea(
                        child: ListView(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          children: [
                            Text(
                              'Pregled porudžbine',
                              style: theme.textTheme.titleLarge,
                            ),
                            for (final item in cart.getCartitems.values)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  products
                                          .findByProductId(item.productId)
                                          ?.productTitle ??
                                      'Proizvod nije dostupan',
                                ),
                                subtitle: item.size == null
                                    ? null
                                    : Text('Veličina: ${item.size}'),
                                trailing: Text('× ${item.quantity}'),
                              ),
                            const Divider(),
                            Text('Poštarina: $shippingLabel'),
                            Text(
                              'Ukupno: $total',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Porudžbina se čuva na ovom uređaju, bez slanja i naplate.',
                            ),
                            _SaveOrderButton(
                              shipping: shippingLabel,
                              total: total,
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Nazad u korpu'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: const Text('Pregled porudžbine'),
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

class _SaveOrderButton extends StatefulWidget {
  final String shipping;
  final String total;
  const _SaveOrderButton({required this.shipping, required this.total});

  @override
  State<_SaveOrderButton> createState() => _SaveOrderButtonState();
}

class _SaveOrderButtonState extends State<_SaveOrderButton> {
  bool saving = false;
  bool failed = false;

  Future<void> _save() async {
    if (saving) return;
    final session = context.read<AccountSession>();
    final email = session.user?.email;
    final cart = context.read<CartProvider>();
    final products = context.read<ProductsProvider>();
    final items = cart.getCartitems.values.toList();
    if (email == null || items.isEmpty) return;
    setState(() => saving = true);
    try {
      final lines = <String>[];
      for (final item in items) {
        final product = products.findByProductId(item.productId);
        if (product == null) throw StateError('Proizvod nije dostupan');
        final size = item.size == null ? '' : ' · ${item.size}';
        lines.add(
          '${product.productTitle}$size · ${item.quantity} × ${product.productPrice}',
        );
      }
      final saved = await LocalOrders.save(
        email,
        LocalOrder(
          created: DateTime.now(),
          items: lines,
          shipping: widget.shipping,
          total: widget.total,
        ),
      );
      if (!saved) throw StateError('Čuvanje nije uspelo');
      if (session.user?.email == email &&
          cart.getCartitems.values.length == items.length &&
          items.every((item) => cart.getCartitems[item.cartId] == item)) {
        cart.clearLocalCart();
      }
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Porudžbina je sačuvana na uređaju.')),
      );
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (failed) const Text('Čuvanje nije uspelo. Pokušaj ponovo.'),
      FilledButton(
        onPressed: saving ? null : _save,
        child: Text(saving ? 'Čuvanje…' : 'Sačuvaj porudžbinu'),
      ),
    ],
  );
}
