import 'package:cherrywear/main.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/screens/root_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final signedIn in [false, true]) {
    testWidgets('Česta pitanja na profilu, prijava: $signedIn', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const MyApp());
      if (signedIn) {
        final session = tester
            .element(find.byType(RootScreen))
            .read<AccountSession>();
        await session.signIn((name: 'Ana', email: 'ana@example.com'));
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      final faq = find.text('Često postavljana pitanja');
      await tester.ensureVisible(faq);
      await tester.pumpAndSettle();
      await tester.tap(faq);
      await tester.pumpAndSettle();
      final question = find.text('Koliko košta poštarina?');
      final answer = find.textContaining('300 RSD');
      expect(answer, findsNothing);
      await tester.tap(question);
      await tester.pumpAndSettle();
      expect(answer, findsOneWidget);
      await tester.tap(question);
      await tester.pumpAndSettle();
      expect(answer, findsNothing);
    });
  }
}
