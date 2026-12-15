import 'package:flutter/material.dart';

import 'product_widget.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.productIds});
  final List<String> productIds;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 284 ? 1 : 2;
            final width =
                (constraints.maxWidth - 24 - 12 * (columns - 1)) / columns;
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent:
                    width * 1.35 +
                    100 * MediaQuery.textScalerOf(context).scale(1),
              ),
              itemCount: productIds.length,
              itemBuilder: (_, index) => ProductWidget(
                key: ValueKey(productIds[index]),
                productId: productIds[index],
              ),
            );
          },
        ),
      ),
    ),
  );
}
