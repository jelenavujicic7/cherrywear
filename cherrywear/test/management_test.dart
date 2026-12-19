import 'package:cherrywear/main.dart';
import 'package:cherrywear/models/product_model.dart';
import 'package:cherrywear/services/staff_accounts.dart';
import 'package:flutter/material.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/services/local_orders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  test('Ovlašćenja, stanje nakon kupovine i čuvanje statusa', () async {
    final prefs = await SharedPreferences.getInstance();
    final session = AccountSession();
    final store = ProductsProvider(session, prefs);
    const item = ProductModel(
      productId: 'nov',
      productTitle: 'Top',
      productCategory: 'Kompleti',
      productPrice: '500 RSD',
      images: ['assets/user/logo.png'],
    );
    await expectLater(store.saveProduct(item), throwsStateError);
    await session.signInStaff(
      StaffAccount.authenticate(StaffAccount.adminEmail, 'Admin!26')!,
    );
    await store.saveProduct(item);
    expect(store.stock('nov'), 0);
    await store.addBanner(item.productImage);
    await store.addBanner(item.productImage);
    await expectLater(store.deleteProduct('nov'), throwsStateError);
    await expectLater(store.setStock('nov', 2), throwsStateError);
    await expectLater(LocalOrders.all(session), throwsStateError);
    await session.signInStaff(
      StaffAccount.authenticate(StaffAccount.ownerEmail, 'Vlasnik!26')!,
    );
    await expectLater(store.addBanner(item.productImage), throwsStateError);
    await store.deleteBanner(0);
    await store.setStock('nov', 3);
    await store.saveProduct(item);
    expect(store.stock('nov'), 3);
    const email = 'ana@example.com';
    await session.signIn((name: 'Ana', email: email));
    expect(session.canEditProducts, isFalse);
    final order = LocalOrder(
      created: DateTime.now(),
      items: ['Top'],
      shipping: '300',
      total: '1300',
      quantities: {'nov': 2},
    );
    expect(await store.placeOrder(email, order), isTrue);
    expect(await store.placeOrder(email, order), isFalse);
    final restored = ProductsProvider(session, prefs);
    expect(restored.stock('nov'), 1);
    expect(restored.banners.single, item.productImage);
    await session.signInStaff(
      StaffAccount.authenticate(StaffAccount.adminEmail, 'Admin!26')!,
    );
    await restored.deleteBanner(0);
    await expectLater(
      LocalOrders.changeStatus(session, email, order.created, 'Poslata'),
      throwsStateError,
    );
    await session.signInStaff(
      StaffAccount.authenticate(StaffAccount.ownerEmail, 'Vlasnik!26')!,
    );
    await LocalOrders.changeStatus(session, email, order.created, 'Poslata');
    expect((await LocalOrders.load(email)).single.status, 'Poslata');
    await restored.deleteProduct('nov');
    expect(restored.findByProductId('nov'), isNull);
    session.logout();
    await expectLater(restored.addBanner('x'), throwsStateError);
  });
  for (final role in ['admin', 'vlasnik']) {
    testWidgets('Meni za demo nalog $role', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.tap(find.byTooltip('Otvori meni'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prijavi se'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(
        fields.first,
        ' ${role.toUpperCase()}@cherrywear.rs ',
      );
      await tester.enterText(fields.last, 'pogrešna');
      await tester.tap(find.text('Prijavi se'));
      await tester.pumpAndSettle();
      expect(find.text('Pogrešan e-mail ili lozinka.'), findsOneWidget);
      await tester.enterText(
        fields.last,
        role == 'admin' ? 'Admin!26' : 'Vlasnik!26',
      );
      await tester.tap(find.text('Prijavi se'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Otvori meni'));
      await tester.pumpAndSettle();
      expect(find.text('Upravljanje banerima'), findsOneWidget);
      expect(
        find.text('Sve porudžbine'),
        role == 'vlasnik' ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('Upravljanje banerima'));
      await tester.pumpAndSettle();
      expect(find.text('Dodaj baner'), role == 'admin' ? findsOneWidget : findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Otvori meni'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Upravljanje proizvodima'));
      await tester.pumpAndSettle();
      expect(find.text('Dodaj proizvod'), findsOneWidget);
      expect(
        find.byTooltip('Obriši proizvod'),
        role == 'vlasnik' ? findsWidgets : findsNothing,
      );
    });
  }
}
