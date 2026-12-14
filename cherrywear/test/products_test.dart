import 'package:cherrywear/providers/products_provider.dart';
import 'package:cherrywear/screens/products_screen.dart';
import 'package:cherrywear/screens/inner_screen/product_details.dart';
import 'package:cherrywear/widgets/products/product_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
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

  testWidgets('Kategorije i galerija proizvoda', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final provider = ProductsProvider();
    await tester.pumpWidget(
      Provider.value(
        value: provider,
        child: MaterialApp(
          home: const ProductsScreen(),
          routes: {
            ProductDetailsScreen.routeName: (_) => const ProductDetailsScreen(),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProductWidget), findsNWidgets(6));
    expect(find.text('Još nema recenzija'), findsOneWidget);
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
    expect(find.text('4,5 (25 recenzija)'), findsOneWidget);
    expect(find.text('O futroli'), findsNothing);
    expect(find.text('Dodaj u korpu'), findsOneWidget);
    expect(find.text('Dodaj u favorite'), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.text('M'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(provider.selectionFor('sive'), (size: 'M', quantity: 2));
    expect(provider.selectionFor('crne'), (size: null, quantity: 1));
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
      expect(find.text('Dodaj u favorite'), findsOneWidget);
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
