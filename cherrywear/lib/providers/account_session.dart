import 'dart:typed_data';

import '../services/local_account_store.dart';
import '../models/user_model.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'wishlist_provider.dart';
import 'user_provider.dart';
export 'user_provider.dart' show Role;

typedef Account = ({String name, String email});

class AccountSession extends ChangeNotifier {
  AccountSession([this._users]);
  final UserProvider? _users;
  Role _role = Role.customer;
  Role get role => _role;
  bool get canEditProducts => _role != Role.customer;
  bool get canDeleteBanners => _role == Role.admin || _role == Role.owner;

  Account? _user;
  Account? get user => _user;
  UserModel? get profile => _user == null ? null : _users?.getUserModel;
  final wishlist = WishlistProvider();
  Future<({String address, String phone})> contact(String email) async {
    final model = _users?.getUserModel;
    if (model == null || model.userEmail != email) {
      return LocalAccountStore.contact(email);
    }
    if (model.userAddress == null && model.userPhone == null) {
      return LocalAccountStore.contact(email);
    }
    return (address: model.userAddress ?? '', phone: model.userPhone ?? '');
  }

  Future<Uint8List?>? _photo;
  Future<Uint8List?> get photo => _photo ??= _loadPhoto();

  Future<Uint8List?> _loadPhoto() async {
    final model = _users?.getUserModel;
    if (model != null &&
        model.userEmail == _user!.email &&
        (model.userAddress != null ||
            model.userPhone != null ||
            model.userImage.isNotEmpty)) {
      return model.photo;
    }
    return LocalAccountStore.photo(_user!.email);
  }

  Future<void> openAuth(BuildContext context, Widget screen) async {
    final account = await Navigator.of(context)
        .push<Object>(MaterialPageRoute<Object>(builder: (_) => screen));
    if (account == null || !context.mounted) return;
    if (account is Account) {
      await signIn(account);
    }
  }

  Future<void> signIn(Account account) async {
    final prefs = await SharedPreferences.getInstance();
    _role = _users?.role ?? Role.customer;
    _photo = null;
    _user = account;
    final model = profile;
    if (model != null) {
      wishlist.fetchWishlist(model.userId, model.userWish);
    } else {
      wishlist.loadForAccount(account.email, prefs);
    }
    notifyListeners();
  }

  Future<void> saveProfile({
    required String name,
    required String address,
    required String phone,
    required Uint8List? photo,
    required bool photoChanged,
  }) async {
    final account = _user;
    if (account == null) throw StateError('Nalog nije prijavljen.');
    if (_users != null) {
      await _users.updateUserInfo(
        photoChanged: photoChanged,
        name: name,
        address: address,
        phone: phone,
        photo: photo,
      );
    } else {
      await LocalAccountStore.save(
        email: account.email,
        name: name,
        address: address,
        phone: phone,
        photo: photo,
      );
    }
    if (_user != account) return;
    _photo = Future.value(photo);
    _user = (name: name, email: account.email);
    notifyListeners();
  }

  Future<void> logout() async {
    if (_users != null) await _users.signOut();
    _role = Role.customer;
    _user = null;
    _photo = null;
    wishlist.detachAccount();
    notifyListeners();
  }

  @override
  void dispose() {
    wishlist.dispose();
    super.dispose();
  }
}
