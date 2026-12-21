import 'package:cherrywear/providers/user_provider.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cherrywear/main.dart';

class _AdminUsers extends UserProvider {
  @override
  Role get role => Role.admin;
}

void main() {
  testWidgets('Gost vidi smenu sačuvanih banera', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final session = AccountSession(_AdminUsers());
    await session.signIn((name: 'Test', email: 'test@example.com'));
    final store = ProductsProvider(session, prefs);
    await store.addBanner('assets/user/logo.png');
    await store.addBanner(store.getProducts.first.productImage);
    await tester.pumpWidget(MyApp(prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Baner 1 od 2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Baner 2 od 2'), findsOneWidget);
  });
}
