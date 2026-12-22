import 'dart:async';

import 'package:cherrywear/widgets/banner_strip.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
  testWidgets('Baneri prate izmene i nestaju posle poslednjeg brisanja', (
    tester,
  ) async {
    final stream = StreamController<Map<String, String>>(sync: true);
    final store = ProductsProvider();
    store.fetchBanners(source: stream.stream);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: store,
        child: const MaterialApp(home: Scaffold(body: BannerStrip())),
      ),
    );
    expect(find.byType(PageView), findsNothing);
    const first = 'assets/user/logo.png';
    final second = store.getProducts.first.productImage;
    stream.add({'a': first});
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Baner 1 od 1'), findsOneWidget);
    final selected = store.bannerId(0);
    stream.add({'b': second, 'a': first});
    await tester.pumpAndSettle();
    expect(store.bannerId(1), selected);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Baner 2 od 2'), findsOneWidget);
    stream.add({'b': second});
    await tester.pumpAndSettle();
    expect(store.banners, [second]);
    stream.add({});
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsNothing);
    store.dispose();
    expect(stream.hasListener, isFalse);
      unawaited(stream.close());
      await tester.pump();
  });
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
