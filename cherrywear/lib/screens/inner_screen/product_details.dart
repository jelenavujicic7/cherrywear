import '../root_screen.dart';
import '../../widgets/require_login.dart';

import '../../models/product_model.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';
import '../../widgets/products/product_widget.dart';
import '../../widgets/products/size_guide.dart';

class ProductDetailsScreen extends StatefulWidget {
  static const routeName = '/ProductDetailsScreen';
  const ProductDetailsScreen({super.key});
  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final controller = PageController();
  int current = 0;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)!.settings.arguments as String;
    final product = context.watch<ProductsProvider>().findByProductId(id);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Proizvod nije pronađen')),
      );
    }
    final images = product.images;
    return Scaffold(
      appBar: AppBar(title: Text(product.productTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.56,
                      child: PageView.builder(
                        controller: controller,
                        itemCount: images.length,
                        onPageChanged: (i) => setState(() => current = i),
                        itemBuilder: (_, i) => Image(
                          image: shopImage(images[i]),
                          fit: BoxFit.contain,
                          semanticLabel:
                              '${product.productTitle}, slika ${i + 1} od ${images.length}',
                        ),
                      ),
                    ),
                  ),
                  if (images.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (int i = 0; i < images.length; i++)
                            Semantics(
                              button: true,
                              selected: i == current,
                              label: 'Slika ${i + 1}',
                              child: GestureDetector(
                                onTap: () => controller.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      width: 2,
                                      color: i == current
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image(
                                      image: ResizeImage(
                                        shopImage(images[i]),
                                        width: 160,
                                      ),
                                      width: 48,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  ProductSummary(product: product),
                  if (product.productCategory !=
                          ProductsProvider.setsCategory &&
                      (product.productCategory == 'Futrole' ||
                          product.productDescription.isNotEmpty)) ...[
                    const Divider(height: 32),
                    Text(
                      product.productCategory == 'Futrole'
                          ? 'O futroli'
                          : 'Opis proizvoda',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.productDescription.isNotEmpty
                          ? product.productDescription
                          : 'Ova futrola od prave kože čuva tvoju omiljenu knjigu ili planer. '
                                'Ako voliš da sve ima svoje mesto, u njoj ćeš lako držati na okupu i beleške i obeleživače. '
                                'Lep je poklon za nekoga ko uživa u čitanju ili planiranju dana.',
                      style: const TextStyle(height: 1.5),
                    ),
                  ],
                  _ProductOptions(
                    id: id,
                    isSet:
                        product.productCategory ==
                        ProductsProvider.setsCategory,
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

class _ProductOptions extends StatefulWidget {
  const _ProductOptions({required this.id, required this.isSet});
  final bool isSet;
  final String id;

  @override
  State<_ProductOptions> createState() => _ProductOptionsState();
}

class _ProductOptionsState extends State<_ProductOptions> {
  bool _showSizeError = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductsProvider>();

    final description =
        provider.findByProductId(widget.id)?.productDescription ?? '';
    final selection = provider.selectionFor(widget.id);
    final stock = provider.stock(widget.id, size: selection.size);
    final theme = Theme.of(context);
    final heading = theme.textTheme.titleMedium;
    final primary = theme.colorScheme.primary;
    void changeQuantity(int delta) => setState(() {
      provider.updateSelection(widget.id, quantity: selection.quantity + delta);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isSet) ...[
          const Divider(height: 32),
          Text('O kompletu', style: heading),
          const SizedBox(height: 6),
          Text(
            description.isNotEmpty
                ? description
                : 'Sportski top i helanke sa preklopom u struku čine ovaj dvodelni komplet. '
                      'Rastegljivi materijal Vita Zodiaco prati tvoje pokrete, od prvog čučnja do poslednjeg istezanja.',
            style: const TextStyle(height: 1.5),
          ),
          const SizedBox(height: 8),
          const Text('Sastav: poliamid i elastan'),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text('Izaberi veličinu', style: heading),
              TextButton.icon(
                icon: const Icon(Icons.straighten_rounded, size: 20),
                label: const Text('Vodič za veličine'),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: theme.colorScheme.surface,
                  builder: (_) => SizeGuide(selectedSize: selection.size),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: [
              for (final size in ProductsProvider.setSizes)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChoiceChip(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(12),
                      showCheckmark: false,
                      selectedColor: primary,
                      selected: selection.size == size,
                      label: Text(
                        size,
                        style: TextStyle(
                          color: selection.size == size
                              ? Colors.white
                              : primary,
                        ),
                      ),
                      onSelected: provider.stock(widget.id, size: size) == 0
                          ? null
                          : (_) => setState(() {
                              provider.updateSelection(
                                widget.id,
                                size: size,
                                quantity: selection.quantity.clamp(
                                  1,
                                  provider.stock(widget.id, size: size),
                                ),
                              );
                              _showSizeError = false;
                            }),
                    ),
                    Text(
                      provider.stock(widget.id, size: size) == 0
                          ? 'Rasprodato'
                          : '${provider.stock(widget.id, size: size)} kom.',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
            ],
          ),
          if (_showSizeError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  'Izaberi veličinu kompleta.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ),
        ],
        const SizedBox(height: 16),
        Text(
          stock > 0
              ? (widget.isSet && selection.size == null
                    ? 'Ukupno: $stock'
                    : 'Dostupno: $stock')
              : 'Rasprodato',
          style: theme.textTheme.labelLarge?.copyWith(color: primary),
        ),
        const SizedBox(height: 8),
        Text('Količina', style: heading),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Smanji količinu',
                color: primary,
                onPressed: selection.quantity > 1
                    ? () => changeQuantity(-1)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text('${selection.quantity}', style: heading),
                ),
              ),
              IconButton(
                tooltip: 'Povećaj količinu',
                color: primary,
                onPressed: selection.quantity < 99 && selection.quantity < stock
                    ? () => changeQuantity(1)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: stock <= 0 || context.watch<CartProvider>().saving
                ? null
                : () async {
                    if (widget.isSet && selection.size == null) {
                      setState(() => _showSizeError = true);
                      return;
                    }
                    final loggedIn = await requireLogin(
                      context,
                      'Da biste dodali proizvod u korpu, morate da se prijavite.',
                    );
                    if (!context.mounted || !loggedIn) return;
                    final messenger = ScaffoldMessenger.of(context);
                    messenger.hideCurrentSnackBar();
                    try {
                      final cart = context.read<CartProvider>();
                      final already = cart.getCartitems.values
                          .where(
                            (item) =>
                                item.productId == widget.id &&
                                item.size == selection.size,
                          )
                          .fold<int>(0, (n, item) => n + item.quantity);
                      if (already + selection.quantity > stock) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Na stanju: $stock. U korpi: $already.',
                            ),
                          ),
                        );
                        return;
                      }
                      final saved = await cart.addProductToCart(
                        stock: stock,
                        productId: widget.id,
                        size: selection.size,
                        qty: selection.quantity,
                      );
                      if (!context.mounted) return;
                      if (!saved) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Proizvod nije dodat. Proveri zalihe i vezu.',
                            ),
                          ),
                        );
                        return;
                      }
                    } on RangeError {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Najviše 99 komada po stavci.'),
                        ),
                      );
                      return;
                    }
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Dodato u korpu.'),
                        action: SnackBarAction(
                          label: 'Idi u korpu',
                          onPressed: RootScreen.openCart,
                        ),
                      ),
                    );
                  },
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text(stock <= 0 ? 'Nema na stanju' : 'Dodaj u korpu'),
          ),
        ),
      ],
    );
  }
}
