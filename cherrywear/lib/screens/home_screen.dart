import 'dart:math';

import '../widgets/banner_strip.dart';
import '../widgets/products/latest_arrival.dart';

import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../providers/viewed_recently_provider.dart';
import 'inner_screen/product_details.dart';

import 'package:flutter/material.dart';
import 'package:cherrywear/services/assets_manager.dart';
import 'package:cherrywear/widgets/subtitle_text.dart';
import 'package:cherrywear/widgets/title_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSelectCategory});

  final ValueChanged<String> onSelectCategory;

  void _surpriseMe(BuildContext context) {
    final store = context.read<ProductsProvider>();
    final available = store.getProducts
        .where((product) => store.stock(product.productId) > 0)
        .toList();
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trenutno nema proizvoda na stanju.')),
      );
      return;
    }
    final product = available[Random().nextInt(available.length)];
    context.read<ViewedProdProvider>().addOrRemoveFromViewedProd(
      productId: product.productId,
    );
    Navigator.pushNamed(
      context,
      ProductDetailsScreen.routeName,
      arguments: product.productId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final store = context.watch<ProductsProvider>();
    final hasBags = store.findByCategory(categoryName: 'Neseseri').isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Otvori meni',
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: Icon(Icons.menu_rounded, color: primary),
        ),
        title: Row(
          children: [
            Image.asset(AssetsManager.logo, height: 36),
            const SizedBox(width: 8),
            const Text('Cherrywear'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BannerStrip(),
                if (store.getProducts.isNotEmpty) ...[
                  const LatestArrivalProductsWidget(),
                  const SizedBox(height: 24),
                ] else
                  const Text('Trenutno nema proizvoda u ponudi.'),
                TitlesTextWidget(
                  label: 'Jedan komplet, više kombinacija',
                  fontSize: 24,
                  color: primary,
                ),
                const SizedBox(height: 10),
                const SubtitleTextWidget(
                  label:
                      'Za trening spoji top i helanke u istoj boji, a za kafu u gradu '
                      'preko njih prebaci široku belu košulju. Ako voliš da mešaš boje, '
                      'probaj lila top uz sive helanke.',
                  fontSize: 16,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          AssetsManager.activewear,
                          semanticLabel: 'Višnja u sivom Cherrywear kompletu',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitlesTextWidget(
                            label: 'Upoznaj Višnju',
                            color: primary,
                          ),
                          const SizedBox(height: 8),
                          const SubtitleTextWidget(
                            label:
                                'Višnja ima 21 godinu i studira stomatologiju. '
                                'Na fakultetu vežba preciznost, a kad bira boje i krojeve '
                                'za CherryWear, pušta mašti na volju. U oba sveta najviše '
                                'je raduje osmeh koji izmami.',
                            fontSize: 15,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                PopupMenuButton<String>(
                  tooltip: 'Izaberi kategoriju',
                  position: PopupMenuPosition.under,
                  onSelected: onSelectCategory,
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'Sve',
                      child: Text('Svi proizvodi'),
                    ),
                    for (final category in store.categories)
                      PopupMenuItem(value: category, child: Text(category)),
                  ],
                  child: Ink(
                    decoration: ShapeDecoration(
                      color: primary,
                      shape: const StadiumBorder(),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Istraži kolekciju',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: primary),
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () => _surpriseMe(context),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                    label: const Text('Iznenadi me'),
                  ),
                ),
                const SizedBox(height: 28),
                TitlesTextWidget(
                  label: hasBags ? 'U ponudi' : 'Uskoro u ponudi',
                  color: primary,
                ),
                const SizedBox(height: 6),
                const SubtitleTextWidget(label: 'Cherrywear neseseri'),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    AssetsManager.neseseri,
                    width: double.infinity,
                    semanticLabel: 'Neseseri u različitim dezenima',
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
