import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
