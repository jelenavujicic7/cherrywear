import 'package:cherrywear/providers/viewed_recently_provider.dart';
import 'package:cherrywear/providers/cart_provider.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/screens/search_screen.dart';
import 'package:cherrywear/screens/inner_screen/product_details.dart';
import 'package:cherrywear/widgets/products/product_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  test('Brisanje favorita važi samo za prijavljeni nalog', () async {
    SharedPreferences.setMockInitialValues({
      'cherrywear.favorites.ana@example.com': <String>['sive'],
    });
    final session = AccountSession();
    final wishlist = session.wishlist;
    const ana = (name: 'Ana', email: 'ana@example.com');
    const eva = (name: 'Eva', email: 'eva@example.com');
    await session.signIn(ana);
    expect(wishlist.isProdinWishlist(productId: 'sive'), isTrue);
    session.logout();
    expect(wishlist.getWishlists, isEmpty);
    expect(await wishlist.clearLocalWishlist(), isFalse);
    await session.signIn(eva);
    expect(await wishlist.addOrRemoveFromWishlist(productId: 'crne'), isTrue);
    await session.signIn(ana);
    expect(await wishlist.clearLocalWishlist(), isTrue);
    await session.signIn(eva);
    expect(wishlist.getWishlists.keys, ['crne']);
    await session.signIn(ana);
    expect(wishlist.getWishlists, isEmpty);
  });

  testWidgets('Srce traži prijavu i pamti favorite po nalogu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final session = AccountSession();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProductsProvider()),
          ChangeNotifierProvider.value(value: session),
        ],
        child: const MaterialApp(home: SearchScreen()),
      ),
    );
    final add = find.byTooltip('Dodaj u favorite').first;
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('Prijava je potrebna'), findsOneWidget);
    await tester.tap(find.text('Otkaži'));
    await tester.pumpAndSettle();
    const account = (name: 'Ana', email: 'ana@example.com');
    await session.signIn(account);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    final remove = find.byTooltip('Ukloni iz favorita');
    expect(remove, findsOneWidget);
    final favoriteId = session.wishlist.getWishlists.values.single.productId;
    session.logout();
    await session.signIn((name: 'Eva', email: 'eva@example.com'));
    await tester.pumpAndSettle();
    expect(remove, findsNothing);
    expect(session.wishlist.getWishlists, isEmpty);
    await session.signIn(account);
    await tester.pumpAndSettle();
    expect(remove, findsOneWidget);
    expect(session.wishlist.getWishlists.values.single.productId, favoriteId);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(remove, findsNothing);
    expect(session.wishlist.getWishlists, isEmpty);
  });

  testWidgets('Ocena 4,5 popunjava polovinu pete zvezdice', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: RatingStars(rating: 4.5))),
    );
    final fills = find.descendant(
      of: find.byType(RatingStars),
      matching: find.byType(FractionallySizedBox),
    );
    expect(fills, findsNWidgets(5));
    final width = tester.getSize(fills.first).width;
    for (var i = 0; i < 5; i++) {
      final paint = find.descendant(
        of: fills.at(i),
        matching: find.byType(ColoredBox),
      );
      expect(tester.getSize(paint).width, i == 4 ? width / 2 : width);
    }
  });

  testWidgets('Sortiranje po ceni u oba smera', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AccountSession()),
          ChangeNotifierProvider(create: (_) => ProductsProvider()),
        ],
        child: const MaterialApp(home: SearchScreen()),
      ),
    );
    Future<void> sortBy(String label) async {
      await tester.tap(find.text('Cena'));
      await tester.pumpAndSettle();
      expect(find.text('Podrazumevano'), findsNothing);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    String firstId() => tester
        .widget<ProductWidget>(find.byType(ProductWidget).first)
        .productId;
    await sortBy('Cena rastuće');
    expect(firstId(), 'kroko');
    await sortBy('Cena opadajuće');
    expect(firstId(), 'lila');
    await sortBy('Cena rastuće');
    await tester.tap(find.text('Kompleti'));
    await tester.pumpAndSettle();
    expect(firstId(), 'crne');
    await tester.tap(find.text('Sve'));
    await tester.pumpAndSettle();
    expect(firstId(), 'kroko');
  });
  testWidgets('Pretraga po nazivu unutar kategorije', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AccountSession(),
        child: ChangeNotifierProvider.value(
          value: ProductsProvider(),
          child: const MaterialApp(home: SearchScreen()),
        ),
      ),
    );
    for (final word in ['komplet', 'futrola']) {
      await tester.enterText(find.byType(TextField), word);
      await tester.pumpAndSettle();
      expect(find.byType(ProductWidget), findsNWidgets(3));
      expect(
        find.descendant(
          of: find.byType(ProductWidget),
          matching: find.textContaining(RegExp(word, caseSensitive: false)),
        ),
        findsNWidgets(3),
      );
    }

    await tester.enterText(find.byType(TextField), '  ZeB  ');
    await tester.pumpAndSettle();
    expect(find.byType(ProductWidget), findsOneWidget);
    expect(find.text('Futrola Zebra'), findsOneWidget);

    await tester.tap(find.text('Kompleti'));
    await tester.pumpAndSettle();
    expect(find.text('Nema proizvoda za ovu pretragu.'), findsOneWidget);
    expect(find.byType(ProductWidget), findsNothing);

    await tester.tap(find.byTooltip('Obriši pretragu'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductWidget), findsNWidgets(3));
    expect(find.text('Futrola Zebra'), findsNothing);
  });

  testWidgets('Kategorije i galerija proizvoda', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final session = AccountSession();
    final cart = CartProvider(session);
    final provider = ProductsProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: session),
          ChangeNotifierProvider.value(value: cart),
          ChangeNotifierProvider(create: (_) => ViewedProdProvider(session)),
        ],
        child: ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            home: const SearchScreen(),
            routes: {
              ProductDetailsScreen.routeName: (_) =>
                  const ProductDetailsScreen(),
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProductWidget), findsNWidgets(6));
    expect(find.text('Još nema recenzija'), findsOneWidget);
    await tester.tap(find.text('Neseseri'));
    await tester.pumpAndSettle();
    expect(find.text('Neseseri uskoro u prodaji!'), findsOneWidget);
    expect(find.byType(ProductWidget), findsNothing);
    for (final category in ['Futrole', 'Kompleti']) {
      await tester.tap(find.text(category));
      await tester.pumpAndSettle();
      expect(find.byType(ProductWidget), findsNWidgets(3));
    }
    await tester.tap(find.text('Sivi komplet'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-450, 0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Sivi komplet, slika 2 od 4'), findsOneWidget);
    expect(find.textContaining('Vita Zodiaco'), findsOneWidget);
    final guide = find.text('Vodič za veličine');
    await tester.ensureVisible(guide);
    await tester.pumpAndSettle();
    await tester.tap(guide);
    await tester.pumpAndSettle();
    expect(find.text('Kukovi'), findsOneWidget);
    expect(find.text('Kako da se izmeriš?'), findsOneWidget);
    await tester.tap(find.byTooltip('Zatvori vodič'));
    await tester.pumpAndSettle();
    expect(find.text('Kukovi'), findsNothing);
    expect(find.text('4,5 (25 recenzija)'), findsOneWidget);
    expect(find.text('O futroli'), findsNothing);
    expect(find.text('Dodaj u korpu'), findsOneWidget);
    expect(find.text('Dodaj u favorite'), findsNothing);
    await tester.ensureVisible(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dodaj u korpu'));
    await tester.tap(find.text('Dodaj u korpu'));
    await tester.pumpAndSettle();
    expect(cart.getQty(), 0);
    final sizeError = find.text('Izaberi veličinu kompleta.');
    expect(sizeError, findsOneWidget);
    expect(find.text('Prijava je potrebna'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    expect(sizeError, findsOneWidget);
    await tester.tap(find.text('M'));
    await tester.pumpAndSettle();
    expect(sizeError, findsNothing);
    await tester.tap(find.text('Dodaj u korpu'));
    await tester.pumpAndSettle();
    expect(find.text('Prijava je potrebna'), findsOneWidget);
    await tester.tap(find.text('Otkaži'));
    await tester.pumpAndSettle();
    expect(cart.getQty(), 0);
    await session.signIn((name: 'Ana', email: 'ana@example.com'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(provider.selectionFor('sive'), (size: 'M', quantity: 2));
    expect(provider.selectionFor('crne'), (size: null, quantity: 1));
    await tester.tap(find.text('Dodaj u korpu'));
    await tester.pumpAndSettle();
    expect(cart.getCartitems.values.single.size, 'M');
    expect(cart.getQty(), 2);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.remove))
          .onPressed,
      isNull,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Futrole'));
    await tester.pumpAndSettle();
    for (final item in provider.findByCategory(categoryName: 'Futrole')) {
      await tester.tap(find.text(item.productTitle));
      await tester.pumpAndSettle();
      expect(find.textContaining('od prave kože'), findsOneWidget);
      expect(find.text('Izaberi veličinu'), findsNothing);
      expect(find.text('Količina'), findsOneWidget);
      expect(find.text('Dodaj u korpu'), findsOneWidget);
      expect(find.text('Dodaj u favorite'), findsNothing);
      expect(provider.selectionFor(item.productId).quantity, 1);
      await tester.ensureVisible(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(provider.selectionFor(item.productId).quantity, 2);
    }
  });
}
