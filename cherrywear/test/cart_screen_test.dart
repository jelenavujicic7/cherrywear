import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/screens/cart/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Poštarina je besplatna tek preko 6.000 RSD', () {
    expect(CartProvider.shippingFor(5500), 300);
    expect(CartProvider.shippingFor(6000), 300);
    expect(CartProvider.shippingFor(6001), 0);
  });

  testWidgets('Pregled i pražnjenje korpe', (tester) async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final session = AccountSession();
    await session.signIn((name: 'Ana', email: 'ana@example.com'));
    final cart = CartProvider(session);
    cart.addProductToCart(productId: 'sive', size: 'M', qty: 2);
    var opened = false;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: session),
          ChangeNotifierProvider.value(value: cart),
          ChangeNotifierProvider(create: (_) => ProductsProvider()),
        ],
        child: MaterialApp(
          home: CartScreen(onShowProducts: () => opened = true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Korpa (2)'), findsOneWidget);
    expect(find.text('Besplatna'), findsOneWidget);
    await tester.tap(find.text('Nastavi kupovinu'));
    expect(opened, isTrue);
    opened = false;
    await tester.tap(find.text('Veličina: M'));
    await tester.pumpAndSettle();
    expect(find.textContaining('33 na stanju'), findsNothing);
    await tester.tap(find.text('L').last);
    await tester.pumpAndSettle();
    expect(cart.getCartitems.values.single.size, 'L');
    expect(cart.getQty(), 2);
    await tester.tap(find.byTooltip('Povećaj količinu'));
    await tester.pumpAndSettle();
    expect(cart.getQty(), 3);
    await tester.tap(find.byTooltip('Smanji količinu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Smanji količinu'));
    await tester.pumpAndSettle();
    expect(find.text('300 RSD'), findsOneWidget);
    expect(find.text('5.800 RSD'), findsOneWidget);
    await tester.tap(find.text('Nastavi na checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Ukupno: 5.800 RSD'), findsOneWidget);
    await tester.ensureVisible(find.text('Nazad u korpu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nazad u korpu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Isprazni korpu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Odustani'));
    await tester.pumpAndSettle();
    expect(cart.getQty(), 1);
    await tester.tap(find.byTooltip('Isprazni korpu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Isprazni'));
    await tester.pumpAndSettle();
    expect(find.text('Korpa je prazna'), findsOneWidget);
    await tester.tap(find.text('Pogledaj proizvode'));
    expect(opened, isTrue);
  });
}
