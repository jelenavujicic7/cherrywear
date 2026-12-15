import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/wishlist_model.dart';

class WishlistProvider with ChangeNotifier {
  final Map<String, WishlistModel> _wishlistItems = {};
  Map<String, WishlistModel> get getWishlists =>
      Map.unmodifiable(_wishlistItems);

  String? _key;
  bool _saving = false;
  bool get saving => _saving;

  void loadForAccount(String email, SharedPreferences prefs) {
    _key = 'cherrywear.favorites.${email.trim().toLowerCase()}';
    _replace(prefs.getStringList(_key!) ?? []);
    notifyListeners();
  }

  void detachAccount() {
    _key = null;
    _replace([]);
    notifyListeners();
  }

  void _replace(Iterable<String> ids) {
    final next = ids.toSet();
    _wishlistItems.removeWhere((id, _) => !next.contains(id));
    for (final id in next) {
      _wishlistItems.putIfAbsent(
        id,
        () => WishlistModel(wishlistId: id, productId: id),
      );
    }
  }

  bool isProdinWishlist({required String productId}) =>
      _wishlistItems.containsKey(productId);

  Future<bool> addOrRemoveFromWishlist({required String productId}) {
    final ids = _wishlistItems.keys.toSet();
    if (!ids.add(productId)) ids.remove(productId);
    return _save(ids.toList());
  }

  Future<bool> clearLocalWishlist() => _save([]);

  Future<bool> _save(List<String> ids) async {
    final key = _key;
    if (key == null || _saving) return false;
    _saving = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setStringList(key, ids);
      if (saved && key == _key) _replace(ids);
      return saved;
    } on Exception {
      return false;
    } finally {
      _saving = false;
      if (hasListeners) notifyListeners();
    }
  }
}
