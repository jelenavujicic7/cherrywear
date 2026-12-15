import 'dart:typed_data';

import '../services/local_account_store.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'wishlist_provider.dart';

typedef Account = ({String name, String email});

class AccountSession extends ChangeNotifier {
  Account? _user;
  Account? get user => _user;
  final wishlist = WishlistProvider();
  Future<Uint8List?>? _photo;
  Future<Uint8List?> get photo =>
      _photo ??= LocalAccountStore.photo(_user!.email);

  Future<void> openAuth(BuildContext context, Widget screen) async {
    final account = await Navigator.of(context)
        .push<Account>(MaterialPageRoute(builder: (_) => screen));
    if (account == null || !context.mounted) return;
    await signIn(account);
  }

  Future<void> signIn(Account account) async {
    final prefs = await SharedPreferences.getInstance();
    _photo = null;
    _user = account;
    wishlist.loadForAccount(account.email, prefs);
    notifyListeners();
  }

  void updateProfile(String name, Uint8List? photo) {
    final account = _user;
    if (account == null) return;
    _photo = Future.value(photo);
    _user = (name: name, email: account.email);
    notifyListeners();
  }

  void logout() {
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
