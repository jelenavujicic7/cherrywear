import 'package:cherrywear/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
