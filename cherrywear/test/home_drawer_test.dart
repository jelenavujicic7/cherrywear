import 'package:flutter/material.dart';
import 'package:cherrywear/services/local_account_store.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:cherrywear/main.dart';
import 'package:cherrywear/providers/account_session.dart';
import 'package:cherrywear/screens/root_screen.dart';
import 'package:cherrywear/screens/auth/login.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Meni za goste, prijava i odjava', (tester) async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await LocalAccountStore.save(
      email: 'ana@example.com',
      name: 'Ana',
      phone: '0611234567',
      address: 'Ulica 1',
    );
    await tester.pumpWidget(const MyApp());
    final session = tester
        .element(find.byType(RootScreen))
        .read<AccountSession>();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final menu = find.byTooltip('Otvori meni');
    await tap(menu);
    expect(find.text('Registruj se'), findsOneWidget);
    await tap(find.text('Prijavi se'));
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await session.signIn((name: 'Ana', email: 'ana@example.com'));
    await tester.pumpAndSettle();
    await tap(menu);
    expect(find.text('Favoriti'), findsOneWidget);
    await tap(find.text('Izmeni podatke'));
    expect(find.text('Moji podaci'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    expect(find.text('Ulica 1'), findsOneWidget);
    expect(find.text('0611234567'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Ana Ilić');
    await tester.enterText(find.byType(TextFormField).at(2), 'Ulica 2');
    await tap(find.text('Sačuvaj izmene'));
    expect(await LocalAccountStore.findName('ana@example.com'), 'Ana Ilić');
    expect(
      (await LocalAccountStore.contact('ana@example.com')).address,
      'Ulica 2',
    );
    await tap(menu);
    await tap(find.text('Izmeni podatke'));
    expect(find.text('Ulica 2'), findsOneWidget);
    expect(find.text('0611234567'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Promena');
    await tap(find.text('Otkaži'));
    await tap(menu);
    expect(find.text('Ana Ilić'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    await tap(find.text('Odjavi se'));
    await tap(find.text('Odjavi se'));
    expect(session.user, isNull);
  });
}
