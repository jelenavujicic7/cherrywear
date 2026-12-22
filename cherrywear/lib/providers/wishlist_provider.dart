import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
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
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  DocumentReference<Map<String, dynamic>>? _userDoc;

  void fetchWishlist(String uid, List<dynamic> initial) {
    _subscription?.cancel();
    _key = null;
    _saving = false;
    final doc = FirebaseFirestore.instance.collection('users').doc(uid);
    _userDoc = doc;
    void load(List<dynamic> rows) {
      if (!identical(doc, _userDoc)) return;
      _wishlistItems.clear();
      for (final row in rows.whereType<Map>()) {
        if (row['productId'] is! String || row['wishlistId'] is! String) {
          continue;
        }
        final item = WishlistModel.fromMap(Map<String, dynamic>.from(row));
        _wishlistItems[item.productId] = item;
      }
      notifyListeners();
    }

    load(initial);
    _subscription = doc.snapshots().listen((snapshot) {
      load(snapshot.data()?['userWish'] ?? []);
    }, onError: (Object error) => load([]));
  }

  void _disconnect() {
    _userDoc = null;
    _subscription?.cancel();
    _subscription = null;
    _saving = false;
  }

  @override
  void dispose() {
    _disconnect();
    super.dispose();
  }

  void loadForAccount(String email, SharedPreferences prefs) {
    _disconnect();
    _key = 'cherrywear.favorites.${email.trim().toLowerCase()}';
    _replace(prefs.getStringList(_key!) ?? []);
    notifyListeners();
  }

  void detachAccount() {
    _disconnect();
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
    if (_userDoc != null) {
      final existing = _wishlistItems[productId];
      final item =
          existing ??
          WishlistModel(wishlistId: productId, productId: productId);
      return _updateWishlist(
        existing == null
            ? FieldValue.arrayUnion([item.toMap()])
            : FieldValue.arrayRemove([item.toMap()]),
      );
    }
    final ids = _wishlistItems.keys.toSet();
    if (!ids.add(productId)) ids.remove(productId);
    return _save(ids.toList());
  }

  Future<bool> clearWishlistFromFirebase() =>
      _userDoc == null ? _save([]) : _updateWishlist([]);

  Future<bool> clearLocalWishlist() => _save([]);

  Future<bool> _updateWishlist(Object value) async {
    final doc = _userDoc;
    if (doc == null || _saving) return false;
    _saving = true;
    notifyListeners();
    try {
      await doc.update({'userWish': value});
      return identical(doc, _userDoc);
    } on FirebaseException {
      return false;
    } finally {
      if (identical(doc, _userDoc)) {
        _saving = false;
        notifyListeners();
      }
    }
  }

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
