import 'package:cherrywear/widgets/products/product_widget.dart';
import 'package:cherrywear/main.dart';
import 'package:cherrywear/screens/inner_screen/product_details.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Na telefonu se vide tri proizvoda u jednom redu', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    final cards = find.byType(ProductWidget);
    expect(cards, findsNWidgets(3));
    expect(tester.getTopLeft(cards.first).dy, tester.getTopLeft(cards.last).dy);
    expect(tester.getTopRight(cards.last).dx, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Iznenadi me otvara detalje proizvoda', (tester) async {
    await tester.pumpWidget(const MyApp());
    final button = find.text('Iznenadi me');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailsScreen), findsOneWidget);
  });

  testWidgets('Iznenadi me kada je katalog prazan', (tester) async {
    SharedPreferences.setMockInitialValues({
      'cherrywear.catalog': '{"products":[],"supply":{},"banners":[]}',
    });
    await tester.pumpWidget(
      MyApp(prefs: await SharedPreferences.getInstance()),
    );
    final button = find.text('Iznenadi me');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Trenutno nema proizvoda na stanju.'), findsOneWidget);
  });

  testWidgets('Izbor kolekcije otvara odgovarajuću kategoriju', (tester) async {
    await tester.pumpWidget(const MyApp());
    for (final name in ['Kompleti', 'Futrole', 'Neseseri', 'Svi proizvodi']) {
      final menu = find.text('Istraži kolekciju');
      await tester.ensureVisible(menu);
      await tester.pumpAndSettle();
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      final selected = name == 'Svi proizvodi' ? 'Sve' : name;
      final chip = find.widgetWithText(ChoiceChip, selected);
      expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
      if (name == 'Neseseri') {
        expect(find.text('Neseseri uskoro u prodaji!'), findsOneWidget);
      }
      await tester.tap(find.text('Početna'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pretraga'));
      await tester.pumpAndSettle();
      final all = find.widgetWithText(ChoiceChip, 'Sve');
      expect(tester.widget<ChoiceChip>(all).selected, isTrue);
      await tester.tap(find.text('Početna'));
      await tester.pumpAndSettle();
    }
  });
}
