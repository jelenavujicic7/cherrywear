import 'package:cherrywear/main.dart';
import 'package:cherrywear/widgets/products/product_widget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Pregled proizvoda i brisanje istorije', (tester) async {
    await tester.pumpWidget(const MyApp());
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Otvori meni'));
    await tap(find.text('Nedavno pregledano'));
    await tap(find.text('Pogledaj proizvode'));
    final cards = find.byType(ProductWidget);
    final first = tester.widget<ProductWidget>(cards.first).productId;
    for (final index in [0, 1, 0]) {
      await tap(cards.at(index));
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    await tap(find.byTooltip('Otvori meni'));
    await tap(find.text('Nedavno pregledano'));
    expect(find.text('Nedavno pregledano (2)'), findsOneWidget);
    expect(tester.widget<ProductWidget>(cards.first).productId, first);
    await tap(find.byTooltip('Obriši istoriju'));
    await tap(find.text('Otkaži'));
    expect(cards, findsNWidgets(2));
    await tap(find.byTooltip('Obriši istoriju'));
    await tap(find.text('Obriši sve'));
    expect(find.text('Još nema pregleda'), findsOneWidget);
  });
}
