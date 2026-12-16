import 'dart:convert';

import 'package:flutter/widgets.dart';

ImageProvider shopImage(String source) => source.startsWith('assets/')
    ? AssetImage(source)
    : MemoryImage(base64Decode(source));

class ProductModel {
  Map<String, dynamic> toJson() => {
    'id': productId,
    'title': productTitle,
    'category': productCategory,
    'price': productPrice,
    'images': images,
    'rating': rating,
    'reviews': reviewCount,
  };

  factory ProductModel.fromJson(Map<String, dynamic> data) => ProductModel(
    productId: data['id'],
    productTitle: data['title'],
    productCategory: data['category'],
    productPrice: data['price'],
    images: List<String>.from(data['images']),
    rating: (data['rating'] as num?)?.toDouble(),
    reviewCount: data['reviews'],
  );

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
