import 'package:cherrywear/main.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/screens/root_screen.dart';
import 'package:cherrywear/services/local_orders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Čuvanje porudžbine i prikaz u meniju', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    final context = tester.element(find.byType(RootScreen));
    await context.read<AccountSession>().signIn((
      name: 'Ana',
      email: 'ana@example.com',
    ));
    final cart = context.read<CartProvider>();
    cart.addProductToCart(productId: 'sive', size: 'M');
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Korpa');
    await tap('Pregled porudžbine');
    await tap('Sačuvaj porudžbinu');
    expect(cart.getQty(), 0);
    expect(await LocalOrders.load('eva@example.com'), isEmpty);
    expect(
      (await LocalOrders.load('ana@example.com')).single.total,
      '5.800 RSD',
    );
    await tester.tap(find.byTooltip('Otvori meni'));
    await tester.pumpAndSettle();
    expect(find.text('Adrese'), findsNothing);
    await tap('Istorija porudžbina');
    await tap('Porudžbina #1');
    expect(find.text('Sivi komplet · M · 1 × 5.500 RSD'), findsOneWidget);
    expect(find.text('Poštarina: 300 RSD'), findsOneWidget);
  });
}
