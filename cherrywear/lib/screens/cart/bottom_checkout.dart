import '../../services/pricing.dart' show ClubPrice;
import '../../providers/order_provider.dart';
import '../../services/local_orders.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/account_session.dart';
import 'checkout_screen.dart';
import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';

class CartBottomSheetWidget extends StatelessWidget {
  const CartBottomSheetWidget({super.key, required this.onShowProducts});
  final VoidCallback onShowProducts;

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AccountSession>().user?.email;
    if (email == null) return const SizedBox.shrink();
    return StreamBuilder<int>(
      key: ValueKey(email),
      stream:
          context.read<OrderProvider?>()?.orderCount() ??
          LocalOrders.count(email).asStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Učitavanje pogodnosti nije uspelo.');
        }
        if (!snapshot.hasData) return const LinearProgressIndicator();
        return _summary(context, snapshot.requireData);
      },
    );
  }

  Widget _summary(BuildContext context, int count) {
    final cart = context.watch<CartProvider>();
    final products = context.watch<ProductsProvider>();
    final subtotal = cart.getTotal(productsProvider: products);
    final price = ClubPrice(subtotal, count);
    final shipping = price.shipping;
    final shippingLabel = shipping == 0 ? 'Besplatna' : formatRsd(shipping);
    final total = price.total;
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
                    children: [
                      const Text('Proizvodi'),
                      Text(formatRsd(subtotal)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [const Text('Poštarina'), Text(shippingLabel)],
                  ),
                  Text(
                    price.level > 0
                        ? price.benefit
                        : 'Besplatna poštarina za porudžbine preko ${formatRsd(CartProvider.freeShippingThreshold)}.',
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
                        formatRsd(total),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed:
                        cart.saving ||
                            cart.getCartitems.values.any(
                              (item) =>
                                  item.quantity >
                                  products.stock(
                                    item.productId,
                                    size: item.size,
                                  ),
                            )
                        ? null
                        : () {
                            final user = context.read<AccountSession>().user;
                            if (user == null) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => CheckoutScreen(
                                  user: user,
                                  shipping: shippingLabel,
                                  benefit: price.level > 0
                                      ? price.benefit
                                      : null,
                                  total: total,
                                ),
                              ),
                            );
                          },
                    child: const Text('Nastavi na checkout'),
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
