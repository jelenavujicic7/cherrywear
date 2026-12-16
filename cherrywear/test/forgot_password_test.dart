import 'package:cherrywear/screens/auth/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Zaboravljena lozinka prenosi i proverava e-mail', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.enterText(find.byType(TextFormField).first, 'iva@example.com');
    await tester.tap(find.text('Zaboravljena lozinka?'));
    await tester.pumpAndSettle();
    expect(find.text('iva@example.com'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'ana');
    await tester.tap(find.text('Zatraži link'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unesite ispravan e-mail'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'ana@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.textContaining('Unesite ispravan e-mail'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Prijavi se'), findsOneWidget);
  });
}
