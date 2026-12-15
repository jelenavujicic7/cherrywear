import '../../providers/account_session.dart';
import '../../screens/auth/login.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/products_provider.dart';
import '../../screens/inner_screen/product_details.dart';

class ProductWidget extends StatelessWidget {
  const ProductWidget({super.key, required this.productId});
  final String productId;
  @override
  Widget build(BuildContext context) {
    final product = context.read<ProductsProvider>().findByProductId(productId);
    if (product == null) return const SizedBox.shrink();
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          ProductDetailsScreen.routeName,
          arguments: productId,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Ink.image(
                image: ResizeImage(
                  AssetImage(product.productImage),
                  width: 640,
                ),
                fit: BoxFit.cover,
                child: Align(
                  alignment: Alignment.topRight,
                  child: _FavoriteButton(id: productId),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  ProductSummary(product: product),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductSummary extends StatelessWidget {
  const ProductSummary({super.key, required this.product});
  final ProductModel product;
  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.productPrice,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),
        const SizedBox(height: 4),
        RatingStars(rating: product.rating ?? 0),
        Text(
          product.rating == null
              ? 'Još nema recenzija'
              : '${product.rating!.toStringAsFixed(1).replaceAll(".", ",")} (${product.reviewCount} recenzija)',
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating});
  final double rating;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: ClipPath(
                clipper: const _StarClipper(),
                child: SizedBox.square(
                  dimension: 18,
                  child: ColoredBox(
                    color: const Color(0xFFD3CBD0),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor:
                          ((rating * 10).round() - i * 10).clamp(0, 10) / 10,
                      child: ColoredBox(color: color),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StarClipper extends CustomClipper<Path> {
  const _StarClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * .5, 0)
      ..lineTo(w * .65, h * .33)
      ..lineTo(w, h * .38)
      ..lineTo(w * .75, h * .63)
      ..lineTo(w * .81, h)
      ..lineTo(w * .5, h * .82)
      ..lineTo(w * .19, h)
      ..lineTo(w * .25, h * .63)
      ..lineTo(0, h * .38)
      ..lineTo(w * .35, h * .33)
      ..close();
  }

  @override
  bool shouldReclip(_StarClipper oldClipper) => false;
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.id});
  final String id;

  Future<void> _press(BuildContext context, AccountSession session) async {
    if (session.user == null) {
      final login = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Prijava je potrebna'),
          content: const Text(
            'Da biste dodali proizvod u favorite, morate da se prijavite.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Otkaži'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Prijavi se'),
            ),
          ],
        ),
      );
      if (login != true || !context.mounted) return;
      await session.openAuth(context, const LoginScreen());
      if (!context.mounted || session.user == null || session.contains(id)) {
        return;
      }
    }
    final saved = await session.toggle(id);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nije moguće sačuvati favorite.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AccountSession>();
    final selected = session.contains(id);
    return Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Theme.of(context).colorScheme.primary,
        ),
        tooltip: selected ? 'Ukloni iz favorita' : 'Dodaj u favorite',
        onPressed: session.saving ? null : () => _press(context, session),
        icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
      ),
    );
  }
}
