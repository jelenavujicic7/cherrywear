import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

enum Role { customer, admin, owner }

class UserProvider with ChangeNotifier {
  Role _role = Role.customer;
  Role get role => _role;

  Future<Role> _fetchRole(String uid) async {
    final db = FirebaseFirestore.instance;
    const server = GetOptions(source: Source.server);
    if ((await db.collection('owners').doc(uid).get(server)).exists) {
      return Role.owner;
    }
    if ((await db.collection('admins').doc(uid).get(server)).exists) {
      return Role.admin;
    }
    return Role.customer;
  }

  UserModel? _userModel;
  UserModel? get getUserModel => _userModel;

  Future<UserModel?> fetchUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _role = Role.customer;
      _userModel = null;
      return null;
    }
    final resolvedRole = await _fetchRole(user.uid);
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
    if (FirebaseAuth.instance.currentUser?.uid != user.uid) return null;
    _role = resolvedRole;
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
    _role = Role.customer;
    _userModel = null;
    notifyListeners();
  }
}
