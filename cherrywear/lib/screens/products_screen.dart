import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../widgets/products/product_widget.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String category = 'Sve';
  @override
  Widget build(BuildContext context) {
    final provider = context.read<ProductsProvider>();
    final products = category == 'Sve'
        ? provider.getProducts
        : provider.findByCategory(categoryName: category);
    return Scaffold(
      appBar: AppBar(title: const Text('Proizvodi')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: CustomScrollView(
              key: ValueKey(category),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final name in [
                          'Sve',
                          ProductsProvider.setsCategory,
                          'Futrole',
                        ])
                          ChoiceChip(
                            label: Text(name),
                            selected: category == name,
                            showCheckmark: false,
                            selectedColor: Theme.of(context)
                                .colorScheme
                                .primary,
                            labelStyle: TextStyle(
                              color: category == name
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.primary,
                            ),
                            onSelected: (_) => setState(() => category = name),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.crossAxisExtent;
                      final columns = width >= 640
                          ? 3
                          : width >= 260
                          ? 2
                          : 1;
                      final tileWidth = (width - 12 * (columns - 1)) / columns;
                      return SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                          mainAxisExtent:
                              tileWidth * 1.35 +
                              100 * MediaQuery.textScalerOf(context).scale(1),
                        ),
                        itemCount: products.length,
                        itemBuilder: (_, index) =>
                            ProductWidget(productId: products[index].productId),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
