import 'dart:typed_data';

import 'package:cherrywear/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Profil sa vežbi prikazuje URL slike bez Base64 dekodiranja', () {
    const url = 'https://example.org/avatar.png';
    final model = UserModel.fromMap({
      'userId': 'uid',
      'userName': 'Ana',
      'userEmail': 'ana@example.com',
      'userImage': url,
      'createdAt': Timestamp.now(),
    });
    expect(model.imageUrl, url);
    expect(model.photo, isNull);
    expect(model.toMap()['userImage'], url);
  });
  test('Adresa, telefon i slika ostaju sačuvani nakon učitavanja', () {
    final bytes = Uint8List.fromList([137, 80, 78, 71]);
    final model = UserModel.fromMap({
      'userId': 'uid',
      'userName': 'Ana',
      'userEmail': 'ana@example.com',
      'userAddress': 'Test 1',
      'userPhone': '0612345678',
      'userImage': UserModel.encodePhoto(bytes),
      'createdAt': Timestamp.now(),
    });
    final loaded = UserModel.fromMap(model.toMap());
    expect(loaded.photo, bytes);
    expect(loaded.userPhone, '0612345678');
    expect(loaded.userAddress, 'Test 1');
    expect(
      UserModel.fromMap({
        ...model.toMap(),
        'userImage': UserModel.encodePhoto(null),
      }).photo,
      isNull,
    );
  });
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
