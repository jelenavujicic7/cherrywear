import 'package:flutter/material.dart';

class CartModel with ChangeNotifier {
  final String cartId;
  final String productId;
  final int quantity;
  final String? size;

  Map<String, dynamic> toMap() => {
    'cartId': cartId,
    'productId': productId,
    'quantity': quantity,
    if (size != null) 'size': size,
  };

  factory CartModel.fromMap(Map<String, dynamic> data) => CartModel(
    cartId: data['cartId'],
    productId: data['productId'],
    quantity: data['quantity'],
    size: data['size'],
  );

  CartModel({
    required this.cartId,
    required this.productId,
    required this.quantity,
    required this.size,
  });
}
