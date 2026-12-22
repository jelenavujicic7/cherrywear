import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cherrywear/models/cart_model.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/providers/products_provider.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({super.key, required this.cartModel});

  final CartModel cartModel;

  @override
  Widget build(BuildContext context) {
    final quantity = cartModel.quantity;
    final cart = context.watch<CartProvider>();
    final stock = context.watch<ProductsProvider>().stock(
      cartModel.productId,
      size: cartModel.size,
    );
    Future<void> changeQuantity(int value) async {
      final messenger = ScaffoldMessenger.of(context);
      final saved = await cart.updateQty(
        productId: cartModel.productId,
        size: cartModel.size,
        qty: value,
        stock: stock,
        previous: quantity,
      );
      if (!saved && messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Količina nije promenjena. Pokušaj ponovo.'),
          ),
        );
      }
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F3),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Smanji količinu',
            icon: const Icon(Icons.remove, size: 18),
            onPressed: !cart.saving && quantity > 1
                ? () => changeQuantity(quantity - 1)
                : null,
          ),
          Text(
            '$quantity',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          IconButton(
            tooltip: 'Povećaj količinu',
            icon: const Icon(Icons.add, size: 18),
            onPressed: !cart.saving && quantity < 99 && quantity < stock
                ? () => changeQuantity(quantity + 1)
                : null,
          ),
        ],
      ),
    );
  }
}
