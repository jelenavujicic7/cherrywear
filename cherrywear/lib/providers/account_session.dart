import 'dart:typed_data';

import '../services/staff_accounts.dart';

import '../services/local_account_store.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'wishlist_provider.dart';
import 'user_provider.dart';

typedef Account = ({String name, String email});

enum Role { customer, admin, owner }

class AccountSession extends ChangeNotifier {
  AccountSession([this._users]);
  final UserProvider? _users;
  Role _role = Role.customer;
  Role get role => _role;
  bool get canEditProducts => _role != Role.customer;
  bool get canDeleteBanners => _role == Role.admin || _role == Role.owner;

  Future<void> signInStaff(StaffAccount staff) => _start((
    name: staff.name,
    email: staff.email,
  ), staff.email == StaffAccount.adminEmail ? Role.admin : Role.owner);

  Account? _user;
  Account? get user => _user;
  final wishlist = WishlistProvider();
  Future<Uint8List?>? _photo;
  Future<Uint8List?> get photo =>
      _photo ??= LocalAccountStore.photo(_user!.email);

  Future<void> openAuth(BuildContext context, Widget screen) async {
    final account = await Navigator.of(context)
        .push<Object>(MaterialPageRoute<Object>(builder: (_) => screen));
    if (account == null || !context.mounted) return;
    if (account is StaffAccount) {
      await signInStaff(account);
    } else if (account is Account) {
      await signIn(account);
    }
  }

  Future<void> signIn(Account account) => _start(account, Role.customer);

  Future<void> _start(Account account, Role role) async {
    final prefs = await SharedPreferences.getInstance();
    _role = role;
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
