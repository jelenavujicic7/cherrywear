import '../../models/product_model.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cherrywear/models/cart_model.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/screens/cart/quantity_btm_sheet.dart';
import 'package:cherrywear/widgets/products/heart_btn.dart';

class CartWidget extends StatelessWidget {
  const CartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final cartModel = Provider.of<CartModel>(context);
    final productsProvider = Provider.of<ProductsProvider>(context);
    final product = productsProvider.findByProductId(cartModel.productId);
    final cartProvider = context.watch<CartProvider>();
    int available(String? size) =>
        productsProvider.stock(cartModel.productId, size: size);
    bool fits(String size) {
      final existing = cartProvider.getCartitems.values
          .where(
            (item) =>
                item.productId == cartModel.productId &&
                item.size == size &&
                size != cartModel.size,
          )
          .fold<int>(0, (sum, item) => sum + item.quantity);
      return existing + cartModel.quantity <= available(size) &&
          existing + cartModel.quantity <= 99;
    }

    final removeButton = IconButton(
      tooltip: 'Ukloni iz korpe',
      onPressed: cartProvider.saving
          ? null
          : () async {
              final messenger = ScaffoldMessenger.of(context);
              final saved = await cartProvider.removeOneItem(
                productId: cartModel.productId,
                size: cartModel.size,
              );
              if (!saved && messenger.mounted) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Proizvod nije uklonjen. Pokušaj ponovo.'),
                  ),
                );
              }
            },
      icon: Icon(
        Icons.delete_outline_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
    if (product == null) {
      return ListTile(
        title: const Text('Proizvod nije dostupan'),
        subtitle: Text(cartModel.productId),
        trailing: removeButton,
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: const Color(0x55302328),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image(
                image: shopImage(product.productImage),
                width: 88,
                height: 132,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.productTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      HeartButtonWidget(productId: product.productId),
                    ],
                  ),
                  Text(
                    product.productPrice,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (cartModel.quantity > available(cartModel.size))
                    Text(
                      'Tražena količina nije dostupna. Promenite količinu ili uklonite stavku.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  if (cartModel.size != null)
                    DropdownButton<String>(
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      value: cartModel.size,
                      selectedItemBuilder: (_) => [
                        for (final size in ProductsProvider.setSizes)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Veličina: $size'),
                          ),
                      ],
                      items: [
                        for (final size in ProductsProvider.setSizes)
                          DropdownMenuItem(
                            value: size,
                            enabled: fits(size),
                            child: Text(
                              fits(size) ? size : '$size · Nedostupno',
                            ),
                          ),
                      ],
                      onChanged: cartProvider.saving
                          ? null
                          : (size) async {
                              final messenger = ScaffoldMessenger.of(context);
                              if (size != null &&
                                  !await cartProvider.changeSize(
                                    cartModel,
                                    size,
                                    stock: available(size),
                                  ) &&
                                  messenger.mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Veličina nije promenjena. Proveri količinu i vezu.',
                                    ),
                                  ),
                                );
                              }
                            },
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      QuantitySelector(cartModel: cartModel),
                      removeButton,
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
