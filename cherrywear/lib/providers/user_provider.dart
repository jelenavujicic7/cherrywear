import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _userModel;
  UserModel? get getUserModel => _userModel;

  Future<UserModel?> fetchUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final userDoc = await ref.get();
    final data = userDoc.data();
    if (FirebaseAuth.instance.currentUser?.uid != user.uid) return null;
    if (data != null) {
      _userModel = UserModel.fromMap(data);
    } else {
      // Recover a registration interrupted between Auth and Firestore.
      final model = UserModel(
        userId: user.uid,
        userName: user.displayName ?? user.email!.split('@').first,
        userEmail: user.email!,
        userImage: '',
        createdAt: Timestamp.now(),
        userCart: [],
        userWish: [],
      );
      _userModel = await FirebaseFirestore.instance.runTransaction<UserModel>((
        transaction,
      ) async {
        final existing = await transaction.get(ref);
        if (existing.exists) return UserModel.fromMap(existing.data()!);
        transaction.set(ref, model.toMap());
        return model;
      });
    }
    notifyListeners();
    return _userModel;
  }

  Future<void> updateUserInfo({
    required String name,
    required String address,
    required String phone,
    required Uint8List? photo,
    required bool photoChanged,
  }) async {
    final model = _userModel;
    if (model == null ||
        model.userId != FirebaseAuth.instance.currentUser?.uid) {
      throw StateError('Nalog nije prijavljen.');
    }
    final changes = {
      'userName': name,
      'userAddress': address,
      'userPhone': phone,
      if (photoChanged || (model.userImage.isEmpty && photo != null))
        'userImage': UserModel.encodePhoto(photo),
    };
    await FirebaseFirestore.instance
        .collection('users')
        .doc(model.userId)
        .update(changes);
    if (_userModel?.userId != model.userId) return;
    _userModel = UserModel.fromMap({..._userModel!.toMap(), ...changes});
    notifyListeners();
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    _userModel = null;
    notifyListeners();
  }
}
