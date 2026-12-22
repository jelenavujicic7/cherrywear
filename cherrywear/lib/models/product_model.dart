import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';

ImageProvider shopImage(String source) => source.startsWith('assets/')
    ? AssetImage(source)
    : source.startsWith('https://')
    ? NetworkImage(source)
    : MemoryImage(base64Decode(source));

class ProductModel {
  static const sizes = ['S', 'M', 'L'];
  static const setsCategory = 'Kompleti';
  bool get hasSizes => productCategory == setsCategory;
  final Map<String, int>? stockBySize;

  static Map<String, int> splitStock(int total) => {
    for (var i = 0; i < sizes.length; i++)
      sizes[i]: total ~/ 3 + (i < total % 3 ? 1 : 0),
  };

  static int totalStock(Map<String, int> counts) {
    if (counts.length != sizes.length ||
        sizes.any((size) => (counts[size] ?? -1) < 0)) {
      throw ArgumentError('Unesite količine za S, M i L.');
    }
    return counts.values.reduce((a, b) => a + b);
  }

  factory ProductModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => ProductModel.fromData(doc.id, doc.data()!);

  factory ProductModel.fromData(String id, Map<String, dynamic> data) {
    final gallery = List<String>.from(data['images'] ?? []);
    final cover = data['productImage'] as String? ?? '';
    if (cover.isNotEmpty) {
      gallery.remove(cover);
      gallery.insert(0, cover);
    }
    if (gallery.isEmpty) {
      throw const FormatException('Nedostaje slika proizvoda.');
    }
    return ProductModel(
      productId: id,
      productTitle: data['productTitle'],
      productCategory: data['productCategory'],
      productPrice: data['productPrice'].toString(),
      productDescription: data['productDescription'] ?? '',
      productQuantity: (data['stock'] ?? data['productQuantity'] ?? 99)
          .toString(),
      createdAt: data['createdAt'],
      stockUpdatedAt: data['stockUpdatedAt'],
      stockBySize: data['stockBySize'] == null
          ? null
          : Map<String, int>.from(data['stockBySize']),
      catalogOrder: data['catalogOrder'] ?? 0,
      images: gallery,
      rating: (data['rating'] as num?)?.toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
    );
  }

  Map<String, dynamic> editableFields() => {
    'productTitle': productTitle,
    'productCategory': productCategory,
    'productPrice': productPrice,
    'productDescription': productDescription,
    'productImage': productImage,
    'images': images.skip(1).toList(),
  };

  Map<String, dynamic> newDocument(int stock, {Map<String, int>? sizesStock}) =>
      {
        if (hasSizes) 'stockBySize': sizesStock ?? splitStock(stock),
        ...editableFields(),
        'productId': productId,
        'createdAt': FieldValue.serverTimestamp(),
        'stock': stock,
        'productQuantity': stock.toString(),
        'reviewCount': 0,
      };

  Map<String, dynamic> toJson() => {
    'id': productId,
    'title': productTitle,
    'category': productCategory,
    'price': productPrice,
    'images': images,
    'rating': rating,
    'reviews': reviewCount,
    'description': productDescription,
    'quantity': productQuantity,
  };

  factory ProductModel.fromJson(Map<String, dynamic> data) => ProductModel(
    productId: data['id'],
    productTitle: data['title'],
    productCategory: data['category'],
    productPrice: data['price'],
    images: List<String>.from(data['images']),
    rating: (data['rating'] as num?)?.toDouble(),
    reviewCount: data['reviews'],
    productDescription: data['description'] ?? '',
    productQuantity: data['quantity'] ?? '99',
  );

  final String productId, productTitle, productCategory, productPrice;
  final String productDescription, productQuantity;
  final Timestamp? createdAt, stockUpdatedAt;
  final int catalogOrder;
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
    this.productDescription = '',
    this.productQuantity = '99',
    this.createdAt,
    this.stockUpdatedAt,
    this.stockBySize,
    this.catalogOrder = 0,
    this.rating,
    this.reviewCount = 0,
  });
}
