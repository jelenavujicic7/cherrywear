import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Account = ({String name, String email});

class AccountSession extends ChangeNotifier {
  Account? _user;
  Account? get user => _user;
  Set<String> _favorites = {};
  bool contains(String id) => _favorites.contains(id);
  bool _saving = false;
  bool get saving => _saving;
  String _key(Account account) =>
      'cherrywear.favorites.${account.email.trim().toLowerCase()}';

  Future<void> openAuth(BuildContext context, Widget screen) async {
    final account = await Navigator.of(context)
        .push<Account>(MaterialPageRoute(builder: (_) => screen));
    if (account == null || !context.mounted) return;
    await signIn(account);
  }

  Future<void> signIn(Account account) async {
    final prefs = await SharedPreferences.getInstance();
    _favorites = prefs.getStringList(_key(account))?.toSet() ?? {};
    _user = account;
    notifyListeners();
  }

  void logout() {
    _user = null;
    _favorites = {};
    notifyListeners();
  }

  Future<bool> toggle(String id) async {
    final account = _user;
    if (account == null || _saving) return false;
    _saving = true;
    notifyListeners();
    try {
      final next = {..._favorites};
      if (!next.add(id)) next.remove(id);
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setStringList(_key(account), next.toList());
      if (saved && _user == account) _favorites = next;
      return saved;
    } on Exception {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
