import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/products_provider.dart';

class BannerStrip extends StatelessWidget {
  const BannerStrip({super.key});
  @override
  Widget build(BuildContext context) {
    final images = context.watch<ProductsProvider>().banners;
    if (images.isEmpty) return const SizedBox.shrink();
    return _Slides(key: ValueKey(images.length), images: images);
  }
}

class _Slides extends StatefulWidget {
  const _Slides({super.key, required this.images});
  final List<String> images;
  @override
  State<_Slides> createState() => _SlidesState();
}

class _SlidesState extends State<_Slides> {
  final controller = PageController();
  Timer? timer;
  int page = 0;
  @override
  void initState() {
    super.initState();
    if (widget.images.length > 1) {
      timer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (controller.hasClients &&
            ModalRoute.of(context)?.isCurrent == true &&
            !controller.position.isScrollingNotifier.value) {
          controller.animateToPage(
            (page + 1) % widget.images.length,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 2.3,
        child: PageView.builder(
          controller: controller,
          itemCount: widget.images.length,
          onPageChanged: (i) => page = i,
          itemBuilder: (_, i) => Image(
            image: shopImage(widget.images[i]),
            fit: BoxFit.contain,
            semanticLabel: 'Baner ${i + 1} od ${widget.images.length}',
          ),
        ),
      ),
    ),
  );
}
