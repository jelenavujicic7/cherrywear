import 'package:flutter/material.dart';

class WishlistModel with ChangeNotifier {
  final String wishlistId;
  final String productId;

  WishlistModel({required this.wishlistId, required this.productId});

  Map<String, dynamic> toMap() => {
    'wishlistId': wishlistId,
    'productId': productId,
  };

  factory WishlistModel.fromMap(Map<String, dynamic> data) => WishlistModel(
    wishlistId: data['wishlistId'],
    productId: data['productId'],
  );
}
