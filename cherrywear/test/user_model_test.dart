import 'package:cherrywear/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Profil koristi polja sa vežbi i ne čuva lozinku', () {
    final data = <String, dynamic>{
      'userId': 'uid',
      'userName': 'Ana',
      'userEmail': 'ana@example.com',
      'userImage': '',
      'createdAt': Timestamp.now(),
      'userCart': [
        {'quantity': 2},
      ],
      'userWish': ['top'],
    };
    expect(UserModel.fromMap(data).toMap(), data);
    data.remove('userCart');
    data.remove('userWish');
    final profile = UserModel.fromMap(data);
    expect(profile.userCart, isEmpty);
    expect(profile.userWish, isEmpty);
  });
}
