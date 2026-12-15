import '../models/product_model.dart';

class ProductsProvider {
  static const setsCategory = 'Kompleti';
  static const setSizes = ['S', 'M', 'L'];
  final _selections = <String, ({String? size, int quantity})>{};

  ({String? size, int quantity}) selectionFor(String id) =>
      _selections[id] ?? (size: null, quantity: 1);

  void updateSelection(String id, {String? size, int? quantity}) {
    final previous = selectionFor(id);
    _selections[id] = (
      size: size ?? previous.size,
      quantity: quantity ?? previous.quantity,
    );
  }

  
  static const _products = [
    ProductModel(
      productId: 'sive',
      productTitle: 'Sivi komplet',
      productCategory: setsCategory,
      productPrice: '5.500 RSD',
      rating: 4.5,
      reviewCount: 25,
      images: [
        'assets/products/helanke/sive_napred.jpeg',
        'assets/products/helanke/sive_profil.jpeg',
        'assets/products/helanke/sive_pozadi.jpeg',
        'assets/products/helanke/sive_detalj.jpeg',
      ],
    ),
    ProductModel(
      productId: 'crne',
      productTitle: 'Crni komplet',
      productCategory: setsCategory,
      productPrice: '5.100 RSD',
      rating: 4.8,
      reviewCount: 35,
      images: [
        'assets/products/helanke/crne_napred.jpeg',
        'assets/products/helanke/crne_detalj.jpeg',
      ],
    ),
    ProductModel(
      productId: 'lila',
      productTitle: 'Lila komplet',
      productCategory: setsCategory,
      productPrice: '5.750 RSD',

      images: [
        'assets/products/helanke/lila_napred.jpeg',
        'assets/products/helanke/lila_detalj.jpeg',
      ],
    ),
    ProductModel(
      productId: 'zebra',
      productTitle: 'Futrola Zebra',
      productCategory: 'Futrole',
      productPrice: '2.999 RSD',
      rating: 4.9,
      reviewCount: 12,
      images: ['assets/products/futrole/zebra_odozgo.jpeg'],
    ),
    ProductModel(
      productId: 'kroko',
      productTitle: 'Futrola Kroko',
      productCategory: 'Futrole',
      productPrice: '2.699 RSD',
      rating: 4.7,
      reviewCount: 8,
      images: ['assets/products/futrole/kroko_odozgo.jpeg'],
    ),
    ProductModel(
      productId: 'braon_bela',
      productTitle: 'Braon-bela futrola',
      productCategory: 'Futrole',
      productPrice: '3.200 RSD',
      rating: 5,
      reviewCount: 6,
      images: [
        'assets/products/futrole/braon_bela_odozgo.jpeg',
        'assets/products/futrole/braon_bela_iz_ugla.jpeg',
      ],
    ),
  ];
  List<ProductModel> get getProducts => _products;
  ProductModel? findByProductId(String productId) {
    return getProducts
        .where((element) => element.productId == productId)
        .firstOrNull;
  }

  List<ProductModel> findByCategory({required String categoryName}) {
    return getProducts
        .where(
          (element) =>
              element.productCategory.toLowerCase() ==
              categoryName.toLowerCase(),
        )
        .toList();
  }
}
