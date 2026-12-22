import 'package:flutter/material.dart';
import 'package:cherrywear/services/local_account_store.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:cherrywear/main.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/screens/root_screen.dart';
import 'package:cherrywear/services/local_orders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Loyalty kartica broji lokalne porudžbine po nalogu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    final context = tester.element(find.byType(RootScreen));
    final session = context.read<AccountSession>();
    const email = 'ana@example.com';
    await session.signIn((name: 'Ana', email: email));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Otvori meni'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 porudžbina'), findsOneWidget);
    for (var i = 1; i <= 11; i++) {
      final order = LocalOrder(
        created: DateTime.now(),
        items: ['Komplet'],
        quantities: {'sive:M': 2},
        shipping: 'Besplatna',
        total: '11.000 RSD',
      );
      await context.read<ProductsProvider>().placeOrder(email, order);
      await tester.pumpAndSettle();
      if (i == 5) {
        expect(find.text('Cherry Lover'), findsOneWidget);
        expect(find.text('5/11 porudžbina'), findsOneWidget);
        await tester.tap(find.text('Pogledaj pogodnosti'));
        await tester.pumpAndSettle();
        final firstCard = find.byType(Card).first;
        expect(
          find.descendant(of: firstCard, matching: find.text('Cherry Lover')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: firstCard, matching: find.text('Tvoj nivo')),
          findsOneWidget,
        );
        expect(
          tester.widget<Card>(find.widgetWithText(Card, 'Cherry Lover')).color,
          const Color(0xFFFFDFE8),
        );
        expect(
          tester
              .widget<Card>(find.widgetWithText(Card, 'Cherry Blossom'))
              .color,
          Colors.white,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Otvori meni'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('Cherry Queen'), findsOneWidget);
    expect(find.text('Ukupno porudžbina: 11'), findsOneWidget);
    await session.signIn((name: 'Eva', email: 'eva@example.com'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 porudžbina'), findsOneWidget);
  });

  testWidgets('Iz potvrde o dodavanju otvara se korpa', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    final context = tester.element(find.byType(RootScreen));
    await context.read<AccountSession>().signIn((
      name: 'Ana',
      email: 'ana@example.com',
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pretraga'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sivi komplet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sivi komplet'));
    await tester.pumpAndSettle();
    for (final label in ['M', 'Dodaj u korpu', 'Idi u korpu']) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
    expect(find.text('Sivi komplet'), findsOneWidget);
    expect(find.text('Nastavi na checkout'), findsOneWidget);
  });

  test('Prikaz načina plaćanja iz starijih porudžbina', () {
    for (final method in ['Kartica', 'PayPal']) {
      final old = LocalOrder(
        created: DateTime(2026),
        items: [],
        shipping: '300 RSD',
        total: '5800 RSD',
        payment: '$method (demo)',
      );
      expect(LocalOrder.decode(old.encode()).payment, method);
    }
  });
  for (final usePayPal in [true, false]) {
    testWidgets('Čuvanje porudžbine i prikaz u meniju, PayPal: $usePayPal', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      await LocalAccountStore.save(
        email: 'ana@example.com',
        name: 'Ana Ilić',
        phone: '0641234567',
        address: 'Ulica 1',
      );
      await tester.pumpWidget(const MyApp());
      final context = tester.element(find.byType(RootScreen));
      await context.read<AccountSession>().signIn((
        name: 'Ana Ilić',
        email: 'ana@example.com',
      ));
      final cart = context.read<CartProvider>();
      cart.addProductToCart(productId: 'sive', size: 'M');
      await tester.pumpAndSettle();
      Future<void> tap(String text) async {
        await tester.pumpAndSettle();
        await Scrollable.ensureVisible(
          tester.element(find.text(text)),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }

      await tap('Korpa');
      await tap('Nastavi na checkout');
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('Ilić'), findsOneWidget);
      expect(find.text('0641234567'), findsOneWidget);
      expect(find.text('Ulica 1'), findsOneWidget);
      await tap('Sačuvaj porudžbinu');
      expect(cart.getQty(), 1);
      expect(find.text('Unesi 5 cifara.'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(3), 'Ulica 2');
      await tester.enterText(fields.at(4), 'Beograd');
      await tester.enterText(fields.at(5), '11000');
      expect(find.text('Kartica'), findsNothing);
      if (usePayPal) await tap('PayPal');
      expect(fields, findsNWidgets(6));
      await tap('Želim poklon pakovanje');
      expect(find.text('Ukupno: 6.000 RSD'), findsOneWidget);
      await tester.enterText(fields.last, 'Srećan rođendan!');
      if (!usePayPal) {
        await tap('Želim poklon pakovanje');
        expect(find.text('Ukupno: 5.800 RSD'), findsOneWidget);
      }
      await tap('Sačuvaj porudžbinu');
      final order = (await LocalOrders.load('ana@example.com')).single;
      expect(order.status, 'U obradi');
      expect(order.delivery, contains('Ulica 2'));
      expect(order.payment, usePayPal ? 'PayPal' : 'Gotovina pouzećem');
      expect(
        (await LocalAccountStore.contact('ana@example.com')).address,
        'Ulica 1',
      );
      expect(cart.getQty(), 0);
      expect(await LocalOrders.load('eva@example.com'), isEmpty);
      expect(
        (await LocalOrders.load('ana@example.com')).single.total,
        usePayPal ? '6.000 RSD' : '5.800 RSD',
      );
      await tester.tap(find.byTooltip('Otvori meni'));
      await tester.pumpAndSettle();
      expect(find.text('Adrese'), findsNothing);
      await tap('Istorija porudžbina');
      await tap('Porudžbina #1');
      expect(find.text('Sivi komplet · M · 1 × 5.500 RSD'), findsOneWidget);
      expect(find.text('Poštarina: 300 RSD'), findsOneWidget);
      expect(
        find.text('Poklon pakovanje: 200 RSD'),
        usePayPal ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Poruka za primaoca: Srećan rođendan!'),
        usePayPal ? findsOneWidget : findsNothing,
      );
    });
  }
}
