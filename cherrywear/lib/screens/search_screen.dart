import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../widgets/products/product_widget.dart';

enum _PriceSort { ascending, descending }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialCategory = 'Sve'});
  final String initialCategory;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final searchTextController = TextEditingController();
  late String category = widget.initialCategory;
  _PriceSort? priceSort;

  int _price(String value) =>
      int.parse(value.replaceAll('.', '').replaceAll(' RSD', ''));

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold.maybeOf(context);
    final menu = scaffold != null && scaffold.hasDrawer
        ? IconButton(
            tooltip: 'Otvori meni',
            icon: const Icon(Icons.menu_rounded),
            onPressed: scaffold.openDrawer,
          )
        : null;
    final provider = context.watch<ProductsProvider>();
    final categoryProducts = category == 'Sve'
        ? provider.getProducts
        : provider.findByCategory(categoryName: category);
    final query = searchTextController.text.trim().toLowerCase();
    final products = categoryProducts
        .where((product) => product.productTitle.toLowerCase().contains(query))
        .toList();

    if (priceSort != null) {
      products.sort((a, b) {
        final comparison = _price(a.productPrice)
            .compareTo(_price(b.productPrice));
        return priceSort == _PriceSort.ascending ? comparison : -comparison;
      });
    }

    return Scaffold(
      appBar: AppBar(
        leading: menu,
        title: const Text('Pretraga'),
        actions: [
          PopupMenuButton<_PriceSort>(
            tooltip: 'Sortiraj po ceni',
            initialValue: priceSort,
            onSelected: (value) => setState(() => priceSort = value),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _PriceSort.ascending,
                child: Text('Cena rastuće'),
              ),
              PopupMenuItem(
                value: _PriceSort.descending,
                child: Text('Cena opadajuće'),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Text('Cena'),
                  const SizedBox(width: 4),
                  Icon(switch (priceSort) {
                    null => Icons.swap_vert_rounded,
                    _PriceSort.ascending => Icons.arrow_upward_rounded,
                    _PriceSort.descending => Icons.arrow_downward_rounded,
                  }, color: Theme.of(context).colorScheme.primary),
                ],
              ),
            ),
          ),
        ],
      ),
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
                    key: ValueKey((category, query, priceSort)),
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
                            if (category == 'Neseseri' && categoryProducts.isEmpty) {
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
