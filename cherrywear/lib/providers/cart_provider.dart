import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide sum;
import 'package:flutter/foundation.dart';

import '../models/cart_model.dart';
import 'account_session.dart';
import 'products_provider.dart';

class CartProvider with ChangeNotifier {
  CartProvider(this._session) {
    _session.addListener(_onAccountChanged);
    _onAccountChanged();
  }

  final AccountSession _session;
  String? _email;
  DocumentReference<Map<String, dynamic>>? _userDoc;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  bool _saving = false;
  bool get saving => _saving;

  void _onAccountChanged() {
    final profile = _session.profile;
    if (_email == _session.user?.email && _userDoc?.id == profile?.userId) {
      return;
    }
    _subscription?.cancel();
    _userDoc = null;
    _saving = false;
    _email = _session.user?.email;
    if (profile == null) {
      clearLocalCart();
    } else {
      fetchCart(profile.userId, profile.userCart);
    }
  }

  void fetchCart(String uid, List<dynamic> initial) {
    final doc = FirebaseFirestore.instance.collection('users').doc(uid);
    _userDoc = doc;
    void load(List<dynamic> rows) {
      if (!identical(doc, _userDoc)) return;
      final next = _parse(rows);
      if (_same(_cartItems, next)) return;
      _cartItems
        ..clear()
        ..addAll(next);
      notifyListeners();
    }

    load(initial);
    _subscription = doc.snapshots().listen((snapshot) {
      load(snapshot.data()?['userCart'] ?? []);
    }, onError: (Object error) => load([]));
  }

  Map<String, CartModel> _parse(List<dynamic> rows) {
    final result = <String, CartModel>{};
    for (final row in rows.whereType<Map>()) {
      final quantity = row['quantity'];
      if (quantity is! int ||
          quantity < 1 ||
          quantity > 99 ||
          row['productId'] is! String ||
          row['cartId'] is! String ||
          (row['size'] != null &&
              !ProductsProvider.setSizes.contains(row['size']))) {
        continue;
      }
      final item = CartModel.fromMap(Map<String, dynamic>.from(row));
      result[_key(item.productId, item.size)] = item;
    }
    return result;
  }

  bool _same(Map<String, CartModel> a, Map<String, CartModel> b) =>
      a.length == b.length &&
      a.keys.every(
        (key) =>
            b[key]?.quantity == a[key]!.quantity &&
            b[key]?.cartId == a[key]!.cartId,
      );

  Future<bool> _change(bool Function(Map<String, CartModel>) edit) {
    final doc = _userDoc;
    if (doc != null) return _writeCart(doc, edit);
    final changed = edit(_cartItems);
    if (changed) notifyListeners();
    return Future.value(changed);
  }

  Future<bool> _writeCart(
    DocumentReference<Map<String, dynamic>> doc,
    bool Function(Map<String, CartModel>) edit,
  ) async {
    if (_saving) return false;
    _saving = true;
    notifyListeners();
    try {
      final saved = await FirebaseFirestore.instance.runTransaction<bool>((
        tx,
      ) async {
        final snapshot = await tx.get(doc);
        if (!identical(doc, _userDoc) || !snapshot.exists) return false;
        final items = _parse(snapshot.get('userCart'));
        if (!edit(items)) return false;
        tx.update(doc, {
          'userCart': items.values.map((e) => e.toMap()).toList(),
        });
        return true;
      });
      return saved && identical(doc, _userDoc);
    } on FirebaseException {
      return false;
    } finally {
      if (identical(doc, _userDoc)) {
        _saving = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _userDoc = null;
    _subscription?.cancel();
    _session.removeListener(_onAccountChanged);
    super.dispose();
  }

  final Map<String, CartModel> _cartItems = {};
  Map<String, CartModel> get getCartitems => Map.unmodifiable(_cartItems);

  String _key(String productId, String? size) =>
      size == null ? productId : '$productId:$size';

  Future<bool> addProductToCart({
    required String productId,
    String? size,
    int qty = 1,
    int? stock,
  }) {
    final id = _key(productId, size);
    if (_session.user == null) throw StateError('Prijava je potrebna.');
    return _change((items) {
      final total = (items[id]?.quantity ?? 0) + qty;
      if (qty < 1 || total > 99) throw RangeError.range(total, 1, 99);
      if (stock != null && total > stock) return false;
      items[id] = CartModel(
        cartId: id,
        productId: productId,
        size: size,
        quantity: total,
      );
      return true;
    });
  }

  bool isProdinCart({required String productId, String? size}) => size == null
      ? _cartItems.values.any((item) => item.productId == productId)
      : _cartItems.containsKey(_key(productId, size));

  double getTotal({required ProductsProvider productsProvider}) {
    double total = 0;
    for (final item in _cartItems.values) {
      final product = productsProvider.findByProductId(item.productId);
      if (product == null) continue;
      final price = product.productPrice
          .replaceAll('.', '')
          .replaceAll(' RSD', '');
      total += double.parse(price) * item.quantity;
    }
    return total;
  }

  static const freeShippingThreshold = 6000;
  static int shippingFor(num subtotal) =>
      subtotal > freeShippingThreshold || subtotal == 0 ? 0 : 300;

  Future<bool> changeSize(CartModel item, String size, {int? stock}) =>
      _change((items) {
        if (item.size == size) return true;
        final old = _key(item.productId, item.size);
        if (items[old]?.quantity != item.quantity) return false;
        final id = _key(item.productId, size);
        final quantity = item.quantity + (items[id]?.quantity ?? 0);
        if (!ProductsProvider.setSizes.contains(size) ||
            quantity > 99 ||
            (stock != null && quantity > stock)) {
          return false;
        }
        items.remove(old);
        items[id] = CartModel(
          cartId: id,
          productId: item.productId,
          size: size,
          quantity: quantity,
        );
        return true;
      });

  int getQty() => _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  Future<bool> updateQty({
    required String productId,
    String? size,
    required int qty,
    int? stock,
    int? previous,
  }) => _change((items) {
    if (qty < 1 || qty > 99) throw RangeError.range(qty, 1, 99);
    final id = _key(productId, size);
    final item = items[id];
    if (item == null || (previous != null && previous != item.quantity)) {
      return false;
    }
    if (stock != null && qty > item.quantity && qty > stock) {
      return false;
    }
    items[id] = CartModel(
      cartId: id,
      productId: productId,
      size: size,
      quantity: qty,
    );
    return true;
  });

  void clearLocalCart() {
    if (_cartItems.isEmpty) return;
    _cartItems.clear();
    notifyListeners();
  }

  Future<bool> clearCartFromFirebase({Map<String, CartModel>? expected}) =>
      _change((items) {
        if (expected != null && !_same(items, expected)) return false;
        items.clear();
        return true;
      });

  Future<bool> removeOneItem({required String productId, String? size}) =>
      _change((items) => items.remove(_key(productId, size)) != null);
}
