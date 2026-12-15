import 'package:cherrywear/services/account_validators.dart';
import 'package:cherrywear/screens/auth/register.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('E-mail sa domenom, bez praznih delova', () {
    for (final email in [
      'ana@example.com',
      ' ana.ilic+test@shop.example.rs ',
    ]) {
      expect(AccountValidators.email(email), isNull);
    }
    for (final email in [
      '',
      'ana@',
      'ana@me',
      'ana..m@example.com',
      'a@-test.rs',
      'a@b..rs',
      'a b@c.rs',
      'a@@b.rs',
    ]) {
      expect(AccountValidators.email(email), isNotNull, reason: email);
    }
  });
  test('Domaći i međunarodni format telefona', () {
    for (final phone in [
      '0641234567',
      '064123456',
      '(011) 123-4567',
      '12345678',
      '+1234567890',
    ]) {
      expect(AccountValidators.phone(phone), isNull, reason: phone);
    }
    for (final phone in [
      '',
      '1',
      '1234567',
      '12345678901',
      '+381 64 123-4567',
      '06a12345678',
      '064+1234567',
      '(0641234567',
      '++381641234567',
    ]) {
      expect(AccountValidators.phone(phone), isNotNull, reason: phone);
    }
  });
  testWidgets('Registracija prikazuje i uklanja greške tokom unosa', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'ana..a@example.com');
    await tester.pumpAndSettle();
    expect(find.textContaining('Unesite ispravan e-mail'), findsOneWidget);
    await tester.enterText(fields.at(1), 'ana@example.com');
    await tester.pumpAndSettle();
    expect(find.textContaining('Unesite ispravan e-mail'), findsNothing);
    final phone = find.widgetWithIcon(TextFormField, Icons.phone_outlined);
    await tester.scrollUntilVisible(
      phone,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(phone, '12');
    await tester.pumpAndSettle();
    expect(find.textContaining('8 do 10'), findsOneWidget);
    await tester.enterText(phone, '064 123 4567');
    await tester.pumpAndSettle();
    expect(find.textContaining('8 do 10'), findsNothing);
  });
}
