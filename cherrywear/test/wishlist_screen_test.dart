import 'package:cherrywear/main.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/screens/root_screen.dart';
import 'package:cherrywear/screens/search_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Favoriti iz menija, uklanjanje, potvrda i pretraga', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'cherrywear.favorites.ana@example.com': <String>['sive', 'crne'],
    });
    await tester.pumpWidget(const MyApp());
    final session = tester
        .element(find.byType(RootScreen))
        .read<AccountSession>();
    await session.signIn((name: 'Ana', email: 'ana@example.com'));
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Otvori meni'));
    await tap(find.text('Favoriti'));
    expect(find.text('Favoriti (2)'), findsOneWidget);
    await tap(find.byTooltip('Ukloni iz favorita').first);
    expect(find.text('Favoriti (1)'), findsOneWidget);
    await tap(find.byTooltip('Obriši sve favorite'));
    await tap(find.text('Otkaži'));
    expect(session.wishlist.getWishlists, hasLength(1));
    await tap(find.byTooltip('Obriši sve favorite'));
    await tap(find.text('Obriši sve'));
    expect(find.text('Još nemaš favorita'), findsOneWidget);
    await tap(find.text('Pogledaj proizvode'));
    expect(find.byType(SearchScreen), findsOneWidget);
  });
}
