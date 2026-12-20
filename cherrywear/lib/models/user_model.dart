import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId, userName, userImage, userEmail;
  final Timestamp createdAt;
  final List<dynamic> userCart, userWish;

  const UserModel({
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.userEmail,
    required this.createdAt,
    required this.userCart,
    required this.userWish,
  });

  factory UserModel.fromMap(Map<String, dynamic> data) => UserModel(
    userId: data['userId'],
    userName: data['userName'],
    userEmail: data['userEmail'],
    userImage: data['userImage'] ?? '',
    createdAt: data['createdAt'],
    userCart: data['userCart'] ?? [],
    userWish: data['userWish'] ?? [],
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'userName': userName,
    'userEmail': userEmail,
    'userImage': userImage,
    'createdAt': createdAt,
    'userCart': userCart,
    'userWish': userWish,
  };
}
