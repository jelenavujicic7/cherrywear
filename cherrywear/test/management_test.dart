import 'package:cherrywear/main.dart';
import 'package:cherrywear/widgets/loyalty_card.dart';
import 'package:cherrywear/models/product_model.dart';
import 'package:cherrywear/providers/user_provider.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/services/local_orders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _TestUsers extends UserProvider {
  @override
  Role role = Role.customer;

  @override
  Future<void> signOut() async {
    role = Role.customer;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  test('Ovlašćenja, stanje nakon kupovine i čuvanje statusa', () async {
    final prefs = await SharedPreferences.getInstance();
    final users = _TestUsers();
    final session = AccountSession(users);
    Future<void> login(Role role) async {
      users.role = role;
      await session.signIn((
        name: role.name,
        email: '${role.name}@example.com',
      ));
    }

    final store = ProductsProvider(session, prefs);
    const item = ProductModel(
      productId: 'nov',
      productTitle: 'Top',
      productCategory: 'Kompleti',
      productPrice: '500 RSD',
      images: ['assets/user/logo.png'],
    );
    await expectLater(store.saveProduct(item), throwsStateError);
    await login(Role.admin);
    await expectLater(
      store.saveProduct(item, initialStock: 5),
      throwsStateError,
    );
    await store.saveProduct(item);
    expect(store.stock('nov'), 0);
    await store.addBanner(item.productImage);
    await store.addBanner(item.productImage);
    await expectLater(store.deleteProduct('nov'), throwsStateError);
    await expectLater(store.setStock('nov', 2), throwsStateError);
    await expectLater(
      store.setSizeStock('nov', {'S': 1, 'M': 2, 'L': 0}),
      throwsStateError,
    );
    await expectLater(LocalOrders.all(session), throwsStateError);
    await login(Role.owner);
    await expectLater(store.setStock('nov', -1), throwsStateError);
    await expectLater(store.addBanner(item.productImage), throwsStateError);
    await store.deleteBanner(0);
    await store.setSizeStock('nov', {'S': 1, 'M': 2, 'L': 0});
    await store.saveProduct(item);
    expect(store.stock('nov'), 3);
    const email = 'ana@example.com';
    users.role = Role.customer;
    await session.signIn((name: 'Ana', email: email));
    expect(session.canEditProducts, isFalse);
    final order = LocalOrder(
      created: DateTime.now(),
      items: ['Top'],
      shipping: '300',
      total: '1300',
      quantities: {'nov:M': 2},
    );
    expect(await store.placeOrder(email, order), isTrue);
    expect(await store.placeOrder(email, order), isFalse);
    final restored = ProductsProvider(session, prefs);
    expect(restored.stock('nov'), 1);
    expect(restored.stock('nov', size: 'M'), 0);
    expect(restored.stock('nov', size: 'S'), 1);
    expect(restored.stock('nov', size: 'L'), 0);
    expect(restored.banners.single, item.productImage);
    await login(Role.admin);
    await restored.deleteBanner(0);
    await expectLater(
      LocalOrders.changeStatus(session, email, order.created, 'Poslata'),
      throwsStateError,
    );
    await login(Role.owner);
    await LocalOrders.changeStatus(session, email, order.created, 'Poslata');
    expect((await LocalOrders.load(email)).single.status, 'Poslata');
    await restored.deleteProduct('nov');
    expect(restored.findByProductId('nov'), isNull);
    await session.logout();
    await expectLater(restored.addBanner('x'), throwsStateError);
  });
  for (final role in ['admin', 'vlasnik']) {
    testWidgets('Meni za ulogu $role', (tester) async {
      final users = _TestUsers()
        ..role = role == 'admin' ? Role.admin : Role.owner;
      final session = AccountSession(users);
      await session.signIn((name: role, email: 'staff@example.com'));
      await tester.pumpWidget(MyApp(session: session));
      await tester.tap(find.byTooltip('Otvori meni'));
      await tester.pumpAndSettle();
      final banners = role == 'admin'
          ? 'Upravljanje banerima'
          : 'Brisanje banera';
      expect(find.text(banners), findsOneWidget);
      expect(find.text('Odjavi se'), findsOneWidget);
      expect(find.byType(LoyaltyCard), findsNothing);
      for (final title in [
        'Izmeni podatke',
        'Favoriti',
        'Istorija porudžbina',
        'Nedavno pregledano',
        'Vodič za veličine',
        'Česta pitanja',
        'Instagram · @cheriiwear',
        'O nama',
      ]) {
        expect(find.text(title), findsNothing);
      }
      expect(
        find.text('Sve porudžbine'),
        role == 'vlasnik' ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text(banners));
      await tester.pumpAndSettle();
      expect(
        find.text('Dodaj baner'),
        role == 'admin' ? findsOneWidget : findsNothing,
      );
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
