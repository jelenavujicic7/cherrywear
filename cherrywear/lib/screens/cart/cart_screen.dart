import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../services/my_app_functions.dart';
import '../../widgets/empty_bag.dart';
import 'bottom_checkout.dart';
import 'cart_widget.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.onShowProducts});

  final VoidCallback onShowProducts;

  Future<void> _confirmClear(BuildContext context) =>
      MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        isError: false,
        title: 'Isprazni korpu?',
        subtitle: 'Svi proizvodi će biti uklonjeni iz korpe.',
        cancelText: 'Odustani',
        confirmText: 'Isprazni',
        fct: () async {
          final saved = await context
              .read<CartProvider>()
              .clearCartFromFirebase();
          if (!saved && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Korpa nije ispražnjena. Pokušaj ponovo.'),
              ),
            );
          }
        },
      );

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
    final cart = context.watch<CartProvider>();
    final items = cart.getCartitems.values.toList();
    final theme = Theme.of(context);
    if (items.isEmpty) {
      return Scaffold(
        appBar: menu == null ? null : AppBar(leading: menu),
        body: EmptyBagWidget(
          title: 'Korpa je prazna',
          subtitle: 'Ovde će se pojaviti proizvodi koje dodaš u korpu.',
          buttonText: 'Pogledaj proizvode',
          onPressed: onShowProducts,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: menu,
        title: Text('Korpa (${cart.getQty()})'),
        actions: [
          IconButton(
            tooltip: 'Isprazni korpu',
            onPressed: cart.saving ? null : () => _confirmClear(context),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => ChangeNotifierProvider.value(
              key: ValueKey(items[index].cartId),
              value: items[index],
              child: const CartWidget(),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CartBottomSheetWidget(
        onShowProducts: onShowProducts,
      ),
    );
  }
}
