import 'package:flutter/foundation.dart';

import '../models/cart_model.dart';
import 'account_session.dart';
import 'products_provider.dart';

class CartProvider with ChangeNotifier {
  CartProvider(this._session) : _email = _session.user?.email {
    _session.addListener(_onAccountChanged);
  }

  final AccountSession _session;
  String? _email;

  void _onAccountChanged() {
    if (_email == _session.user?.email) return;
    _email = _session.user?.email;
    clearLocalCart();
  }

  @override
  void dispose() {
    _session.removeListener(_onAccountChanged);
    super.dispose();
  }

  final Map<String, CartModel> _cartItems = {};
  Map<String, CartModel> get getCartitems => Map.unmodifiable(_cartItems);

  String _key(String productId, String? size) =>
      size == null ? productId : '$productId:$size';

  void addProductToCart({
    required String productId,
    String? size,
    int qty = 1,
  }) {
    final id = _key(productId, size);
    if (_session.user == null) throw StateError('Prijava je potrebna.');
    final total = (_cartItems[id]?.quantity ?? 0) + qty;
    if (qty < 1 || total > 99) throw RangeError.range(total, 1, 99);
    _cartItems[id] = CartModel(
      cartId: id,
      productId: productId,
      size: size,
      quantity: total,
    );
    notifyListeners();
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

  bool changeSize(CartModel item, String size) {
    if (item.size == size) return true;
    final id = _key(item.productId, size);
    final quantity = item.quantity + (_cartItems[id]?.quantity ?? 0);
    if (quantity > 99) return false;
    _cartItems.remove(item.cartId);
    _cartItems[id] = CartModel(
      cartId: id,
      productId: item.productId,
      size: size,
      quantity: quantity,
    );
    notifyListeners();
    return true;
  }

  int getQty() => _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  void updateQty({required String productId, String? size, required int qty}) {
    if (qty < 1 || qty > 99) throw RangeError.range(qty, 1, 99);
    final id = _key(productId, size);
    final item = _cartItems[id];
    if (item == null) throw StateError('Stavka više nije u korpi.');
    if (item.quantity == qty) return;
    _cartItems[id] = CartModel(
      cartId: id,
      productId: productId,
      size: size,
      quantity: qty,
    );
    notifyListeners();
  }

  void clearLocalCart() {
    if (_cartItems.isEmpty) return;
    _cartItems.clear();
    notifyListeners();
  }

  void removeOneItem({required String productId, String? size}) {
    if (_cartItems.remove(_key(productId, size)) != null) notifyListeners();
  }
}
