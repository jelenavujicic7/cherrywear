import 'heart_btn.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/products_provider.dart';
import '../../providers/viewed_recently_provider.dart';
import '../../screens/inner_screen/product_details.dart';

class ProductWidget extends StatelessWidget {
  const ProductWidget({
    super.key,
    required this.productId,
    this.compact = false,
  });
  final bool compact;
  final String productId;
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductsProvider>();
    final product = provider.findByProductId(productId);
    if (product == null) return const SizedBox.shrink();
    final soldOut = provider.stock(productId) <= 0;
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x55302328),
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.read<ViewedProdProvider>().addOrRemoveFromViewedProd(
            productId: productId,
          );
          Navigator.pushNamed(
            context,
            ProductDetailsScreen.routeName,
            arguments: productId,
          );
        },
        child: compact
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 5,
                    child: Ink.image(
                      image: shopImage(product.productImage),
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        Text(
                          product.productTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Text(
                          soldOut ? 'Rasprodato' : product.productPrice,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Ink.image(
                      image: ResizeImage(
                        shopImage(product.productImage),
                        width: 640,
                      ),
                      fit: BoxFit.cover,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (soldOut ||
                              provider.latestProducts.firstOrNull?.productId ==
                                  productId)
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  soldOut ? 'Rasprodato' : 'NOVO',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ),
                          Align(
                            alignment: Alignment.topRight,
                            child: HeartButtonWidget(productId: productId),
                          ),
                        ],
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
