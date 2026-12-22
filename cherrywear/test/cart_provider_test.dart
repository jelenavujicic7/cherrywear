import 'package:cherrywear/providers/account_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Promena veličine, zalihe i zaštita novijih izmena korpe', () async {
    SharedPreferences.setMockInitialValues({});
    final session = AccountSession();
    final cart = CartProvider(session);
    await session.signIn((name: 'Ana', email: 'ana@example.com'));
    await cart.addProductToCart(productId: 'sive', size: 'M', qty: 2);
    final original = cart.getCartitems;
    expect(
      await cart.addProductToCart(productId: 'sive', size: 'L', stock: 1),
      isTrue,
    );
    expect(
      await cart.updateQty(productId: 'sive', size: 'L', qty: 2, stock: 1),
      isFalse,
    );
    expect(
      await cart.changeSize(original.values.single, 'L', stock: 2),
      isFalse,
    );
    expect(
      await cart.changeSize(original.values.single, 'L', stock: 3),
      isTrue,
    );
    expect(cart.getCartitems.values.single.quantity, 3);
    expect(await cart.clearCartFromFirebase(expected: original), isFalse);
    expect(cart.getQty(), 3);
    expect(await cart.clearCartFromFirebase(), isTrue);
    expect(cart.getQty(), 0);
    await cart.addProductToCart(productId: 'zebra');
    await session.signIn((name: 'Eva', email: 'eva@example.com'));
    expect(cart.getCartitems, isEmpty);
    cart.dispose();
    session.dispose();
  });
  test('Korpa razdvaja veličine i sabira komade i cene', () async {
    SharedPreferences.setMockInitialValues({});
    final session = AccountSession();
    final cart = CartProvider(session);
    expect(() => cart.addProductToCart(productId: 'zebra'), throwsStateError);
    await session.signIn((name: 'Ana', email: 'ana@example.com'));
    cart.addProductToCart(productId: 'sive', size: 'M', qty: 2);
    cart.addProductToCart(productId: 'sive', size: 'M');
    cart.addProductToCart(productId: 'sive', size: 'L');
    cart.addProductToCart(productId: 'zebra');
    expect(cart.getCartitems.length, 3);
    expect(cart.getQty(), 5);
    expect(
      cart.getTotal(productsProvider: ProductsProvider()),
      4 * 5500 + 2999,
    );
    cart.updateQty(productId: 'sive', size: 'M', qty: 1);
    cart.removeOneItem(productId: 'sive', size: 'L');
    expect(cart.isProdinCart(productId: 'sive', size: 'M'), isTrue);
    expect(cart.getQty(), 2);
    expect(
      () => cart.addProductToCart(productId: 'zebra', qty: 99),
      throwsRangeError,
    );
    session.logout();
    expect(cart.getQty(), 0);
  });
}
