import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/viewed_recently_provider.dart';
import '../../services/my_app_functions.dart';
import '../../widgets/empty_bag.dart';
import '../../widgets/products/product_grid.dart';

class ViewedRecentlyScreen extends StatelessWidget {
  static const routeName = '/ViewedRecentlyScreen';
  const ViewedRecentlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<ViewedProdProvider>();
    final ids = history.getViewedProds.keys.toList().reversed.toList();
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Nedavno pregledano (${ids.length})'),
        ),
        actions: [
          if (ids.isNotEmpty)
            IconButton(
              tooltip: 'Obriši istoriju',
              icon: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () => MyAppFunctions.showErrorOrWarningDialog(
                context: context,
                isError: false,
                title: 'Obriši istoriju pregledanja?',
                subtitle: 'Svi proizvodi će biti uklonjeni iz liste nedavno pregledanih proizvoda.',
                confirmText: 'Obriši sve',
                fct: history.clearHistory,
              ),
            ),
        ],
      ),
      body: ids.isEmpty
          ? EmptyBagWidget(
              icon: Icons.history_rounded,
              title: 'Još nema pregleda',
              subtitle: 'Ovde će se pojaviti proizvodi čije detalje otvoriš.',
              buttonText: 'Pogledaj proizvode',
              onPressed: () => Navigator.pop(context, true),
            )
          : ProductGrid(productIds: ids),
    );
  }
}
