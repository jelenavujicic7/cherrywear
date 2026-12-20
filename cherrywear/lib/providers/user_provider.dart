import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _userModel;
  UserModel? get getUserModel => _userModel;

  Future<UserModel?> fetchUserInfo({String? registrationName}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final data = registrationName == null ? (await ref.get()).data() : null;
    var model = data != null
        ? UserModel.fromMap(data)
        : UserModel(
            userId: user.uid,
            userName:
                registrationName ??
                user.displayName ??
                user.email!.split('@').first,
            userEmail: user.email!,
            userImage: '',
            createdAt: Timestamp.now(),
            userCart: [],
            userWish: [],
          );
    if (registrationName != null) {
      await ref.set(model.toMap());
    } else if (data == null) {
      // Recover a registration interrupted between Auth and Firestore.
      model = await FirebaseFirestore.instance.runTransaction<UserModel>((
        transaction,
      ) async {
        final existing = await transaction.get(ref);
        if (existing.exists) return UserModel.fromMap(existing.data()!);
        transaction.set(ref, model.toMap());
        return model;
      });
    }
    _userModel = model;
    notifyListeners();
    return model;
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    _userModel = null;
    notifyListeners();
  }
}
