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
    final cartProvider = context.read<CartProvider>();
    final removeButton = IconButton(
      tooltip: 'Ukloni iz korpe',
      onPressed: () {
        cartProvider.removeOneItem(
          productId: cartModel.productId,
          size: cartModel.size,
        );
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
                          DropdownMenuItem(value: size, child: Text(size)),
                      ],
                      onChanged: (size) {
                        if (size != null &&
                            !cartProvider.changeSize(cartModel, size)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Najviše 99 komada po veličini.'),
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
