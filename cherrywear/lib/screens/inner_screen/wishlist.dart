import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/account_session.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/my_app_functions.dart';
import '../../widgets/empty_bag.dart';
import '../../widgets/products/product_grid.dart';

class WishlistScreen extends StatelessWidget {
  static const routeName = '/WishlistScreen';
  const WishlistScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WishlistProvider wishlist) =>
      MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        isError: false,
        title: 'Obriši sve favorite?',
        subtitle: 'Svi proizvodi će biti uklonjeni iz favorita.',
        confirmText: 'Obriši sve',
        fct: () async {
          final saved = await wishlist.clearWishlistFromFirebase();
          if (!saved && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Brisanje favorita nije uspelo.')),
            );
          }
        },
      );

  @override
  Widget build(BuildContext context) {
    final wishlist = context.read<AccountSession>().wishlist;
    return ListenableBuilder(
      listenable: wishlist,
      builder: (context, _) {
        final items = wishlist.getWishlists.values.toList();
        return Scaffold(
          appBar: AppBar(
            title: Text('Favoriti (${items.length})'),
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Obriši sve favorite',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: wishlist.saving
                      ? null
                      : () => _confirmClear(context, wishlist),
                ),
            ],
          ),
          body: items.isEmpty
              ? EmptyBagWidget(
                  icon: Icons.favorite_border_rounded,
                  title: 'Još nemaš favorita',
                  subtitle: 'Dodirni srce na proizvodu da ga sačuvaš ovde.',
                  buttonText: 'Pogledaj proizvode',
                  onPressed: () => Navigator.pop(context, true),
                )
              : ProductGrid(
                  productIds: items.map((item) => item.productId).toList(),
                ),
        );
      },
    );
  }
}
