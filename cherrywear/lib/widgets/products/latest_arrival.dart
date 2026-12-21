import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/products_provider.dart';
import 'product_widget.dart';

class LatestArrivalProductsWidget extends StatelessWidget {
  const LatestArrivalProductsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>().latestProducts;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final product in products)
          Expanded(
            child: ProductWidget(productId: product.productId, compact: true),
          ),
        for (var i = products.length; i < 3; i++) const Spacer(),
      ],
    );
  }
}
