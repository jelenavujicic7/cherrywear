import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId, userName, userImage, userEmail;
  final String? userAddress, userPhone;
  final Timestamp createdAt;
  final List<dynamic> userCart, userWish;

  static String encodePhoto(Uint8List? bytes) =>
      bytes == null ? '' : base64Encode(bytes);

  String? get imageUrl => userImage.startsWith('https://') ? userImage : null;

  Uint8List? get photo {
    if (userImage.isEmpty || imageUrl != null) return null;
    try {
      return base64Decode(userImage);
    } on FormatException {
      return null;
    }
  }

  const UserModel({
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.userEmail,
    this.userAddress,
    this.userPhone,
    required this.createdAt,
    required this.userCart,
    required this.userWish,
  });

  factory UserModel.fromMap(Map<String, dynamic> data) => UserModel(
    userId: data['userId'],
    userName: data['userName'],
    userEmail: data['userEmail'],
    userAddress: data['userAddress'],
    userPhone: data['userPhone'],
    userImage: data['userImage'] ?? '',
    createdAt: data['createdAt'],
    userCart: data['userCart'] ?? [],
    userWish: data['userWish'] ?? [],
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'userName': userName,
    'userEmail': userEmail,
    if (userAddress != null) 'userAddress': userAddress,
    if (userPhone != null) 'userPhone': userPhone,
    'userImage': userImage,
    'createdAt': createdAt,
    'userCart': userCart,
    'userWish': userWish,
  };
}
