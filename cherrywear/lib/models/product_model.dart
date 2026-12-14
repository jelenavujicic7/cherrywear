class ProductModel {
  final String productId, productTitle, productCategory, productPrice;
  final List<String> images;
  final double? rating;
  final int reviewCount;
  String get productImage => images.first;

  const ProductModel({
    required this.productId,
    required this.productTitle,
    required this.productCategory,
    required this.productPrice,
    required this.images,
    this.rating,
    this.reviewCount = 0,
  });
}
