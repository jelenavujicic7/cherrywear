import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../widgets/products/product_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final searchTextController = TextEditingController();
  String category = 'Sve';

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ProductsProvider>();
    final categoryProducts = category == 'Sve'
        ? provider.getProducts
        : provider.findByCategory(categoryName: category);
    final query = searchTextController.text.trim().toLowerCase();
    final products = query.isEmpty
        ? categoryProducts
        : categoryProducts
              .where(
                (product) => product.productTitle.toLowerCase().contains(query),
              )
              .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Pretraga')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: TextField(
                    controller: searchTextController,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    decoration: InputDecoration(
                      hintText: 'Pretraži proizvode',
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      suffixIcon: searchTextController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Obriši pretragu',
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                setState(searchTextController.clear);
                              },
                              icon: const Icon(Icons.clear_rounded),
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    key: ValueKey((category, query)),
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
                                'Neseseri',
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
                                  onSelected: (_) =>
                                      setState(() => category = name),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        sliver: SliverLayoutBuilder(
                          builder: (context, constraints) {
                            if (category == 'Neseseri') {
                              return SliverFillRemaining(
                                hasScrollBody: false,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.favorite_border_rounded,
                                      size: 44,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Neseseri uskoro u prodaji!',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Zaviri ponovo uskoro da ne propustiš prve modele.',
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            }
                            if (products.isEmpty) {
                              return const SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(
                                    'Nema proizvoda za ovu pretragu.',
                                  ),
                                ),
                              );
                            }
                            final width = constraints.crossAxisExtent;
                            final columns = width >= 640
                                ? 3
                                : width >= 260
                                ? 2
                                : 1;
                            final tileWidth =
                                (width - 12 * (columns - 1)) / columns;
                            return SliverGrid.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 16,
                                    mainAxisExtent:
                                        tileWidth * 1.35 +
                                        100 *
                                            MediaQuery.textScalerOf(context)
                                                .scale(1),
                                  ),
                              itemCount: products.length,
                              itemBuilder: (_, index) => ProductWidget(
                                productId: products[index].productId,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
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
