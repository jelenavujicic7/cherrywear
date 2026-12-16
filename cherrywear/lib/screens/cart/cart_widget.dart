import '../../models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cherrywear/models/cart_model.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/screens/cart/quantity_btm_sheet.dart';
import 'package:cherrywear/widgets/products/heart_btn.dart';
import 'package:cherrywear/widgets/subtitle_text.dart';
import 'package:cherrywear/widgets/title_text.dart';

class CartWidget extends StatelessWidget {
  const CartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final cartModel = Provider.of<CartModel>(context);
    final productsProvider = Provider.of<ProductsProvider>(context);
    final getCurrProduct = productsProvider.findByProductId(
      cartModel.productId,
    );
    final cartProvider = context.read<CartProvider>();
    final removeButton = IconButton(
      tooltip: 'Ukloni iz korpe',
      onPressed: () {
        cartProvider.removeOneItem(
          productId: cartModel.productId,
          size: cartModel.size,
        );
      },
      icon: Icon(Icons.clear, color: Theme.of(context).colorScheme.primary),
    );
    return getCurrProduct == null
        ? ListTile(
            title: const Text('Proizvod nije dostupan'),
            subtitle: Text(cartModel.productId),
            trailing: removeButton,
          )
        : FittedBox(
            child: IntrinsicWidth(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.0),
                      child: Image(
                        image: shopImage(getCurrProduct.productImage),
                        height: size.height * 0.2,
                        width: size.height * 0.2,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 10),
                    IntrinsicWidth(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: size.width * 0.6,
                                child: TitlesTextWidget(
                                  label: getCurrProduct.productTitle,
                                  maxLines: 2,
                                ),
                              ),
                              Column(
                                children: [
                                  removeButton,
                                  HeartButtonWidget(
                                    productId: getCurrProduct.productId,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (cartModel.size != null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: DropdownButton<String>(
                                value: cartModel.size,
                                selectedItemBuilder: (_) => [
                                  for (final size in ProductsProvider.setSizes)
                                    Center(child: Text('Veličina: $size')),
                                ],
                                items: [
                                  for (final size in ProductsProvider.setSizes)
                                    DropdownMenuItem(
                                      value: size,
                                      child: Text(size),
                                    ),
                                ],
                                onChanged: (size) {
                                  if (size != null &&
                                      !cartProvider.changeSize(
                                        cartModel,
                                        size,
                                      )) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Najviše 99 komada po veličini.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SubtitleTextWidget(
                                label: getCurrProduct.productPrice,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const Spacer(),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await showModalBottomSheet(
                                    backgroundColor: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(30),
                                        topRight: Radius.circular(30),
                                      ),
                                    ),
                                    context: context,
                                    builder: (context) {
                                      return QuantityBottomSheetWidget(
                                        cartModel: cartModel,
                                      );
                                    },
                                  );
                                },
                                icon: const Icon(Icons.arrow_right),
                                label: Text("${cartModel.quantity}"),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(width: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
  }
}
