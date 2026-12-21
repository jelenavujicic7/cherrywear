import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';

ImageProvider shopImage(String source) => source.startsWith('assets/')
    ? AssetImage(source)
    : source.startsWith('https://')
    ? NetworkImage(source)
    : MemoryImage(base64Decode(source));

class ProductModel {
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

  Map<String, dynamic> newDocument(int stock) => {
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
    this.catalogOrder = 0,
    this.rating,
    this.reviewCount = 0,
  });
}
