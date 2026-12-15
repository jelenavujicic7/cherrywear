import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'wishlist_provider.dart';

typedef Account = ({String name, String email});

class AccountSession extends ChangeNotifier {
  Account? _user;
  Account? get user => _user;
  final wishlist = WishlistProvider();

  Future<void> openAuth(BuildContext context, Widget screen) async {
    final account = await Navigator.of(context)
        .push<Account>(MaterialPageRoute(builder: (_) => screen));
    if (account == null || !context.mounted) return;
    await signIn(account);
  }

  Future<void> signIn(Account account) async {
    final prefs = await SharedPreferences.getInstance();
    _user = account;
    wishlist.loadForAccount(account.email, prefs);
    notifyListeners();
  }

  void updateName(String name) {
    final account = _user;
    if (account == null || account.name == name) return;
    _user = (name: name, email: account.email);
    notifyListeners();
  }

  void logout() {
    _user = null;
    wishlist.detachAccount();
    notifyListeners();
  }

  @override
  void dispose() {
    wishlist.dispose();
    super.dispose();
  }
}
