import 'package:cherrywear/widgets/auth/image_picker_widget.dart';
import 'package:flutter/services.dart';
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
    final image = await tester.runAsync(() async {
      final bytes = await rootBundle.load('assets/user/logo.png');
      return PickImageWidget.thumbnail(bytes.buffer.asUint8List());
    });
    expect(image, isNotNull);
    await LocalAccountStore.save(
      photo: image,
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
    expect(find.text('Pogledaj pogodnosti'), findsNothing);
    expect(find.text('Registruj se'), findsOneWidget);
    await tap(find.text('Prijavi se'));
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await session.signIn((name: 'Ana', email: 'ana@example.com'));
    await tester.pumpAndSettle();
    await tap(menu);
    expect(find.text('Cherry Blossom'), findsOneWidget);
    expect(find.text('0/5 porudžbina'), findsOneWidget);
    await tap(find.text('Pogledaj pogodnosti'));
    expect(find.text('CherryWear Club'), findsOneWidget);
    expect(find.text('Cherry Lover'), findsOneWidget);
    expect(find.text('Cherry Queen'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(menu);
    expect(find.text('Favoriti'), findsOneWidget);
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      isA<MemoryImage>(),
    );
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
    expect(
      tester.widget<PickImageWidget>(find.byType(PickImageWidget)).pickedImage,
      image,
    );
    await tap(find.byTooltip('Izaberi profilnu sliku'));
    await tap(find.text('Ukloni sliku'));
    await tester.enterText(find.byType(TextFormField).first, 'Promena');
    await tap(find.text('Otkaži'));
    await tap(menu);
    expect(find.text('Ana Ilić'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      isA<MemoryImage>(),
    );
    await tap(find.text('Izmeni podatke'));
    final replacement = await tester.runAsync(() async {
      final bytes = await rootBundle.load('assets/home/activewear.jpeg');
      return PickImageWidget.thumbnail(bytes.buffer.asUint8List());
    });
    expect(replacement, isNotNull);
    expect(replacement, isNot(equals(image)));
    tester
        .widget<PickImageWidget>(find.byType(PickImageWidget))
        .onChanged(replacement);
    await tester.pumpAndSettle();
    await tap(find.text('Sačuvaj izmene'));
    session.logout();
    await session.signIn((name: 'Ana Ilić', email: 'ana@example.com'));
    await tester.pumpAndSettle();
    await tap(menu);
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect((avatar.backgroundImage as MemoryImage).bytes, replacement);
    await tap(find.text('Izmeni podatke'));
    await tap(find.byTooltip('Izaberi profilnu sliku'));
    await tap(find.text('Ukloni sliku'));
    await tap(find.text('Sačuvaj izmene'));
    expect(await LocalAccountStore.photo('ana@example.com'), isNull);
    await tap(menu);
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage,
      isNull,
    );
    await tap(find.text('Odjavi se'));
    await tap(find.text('Odjavi se'));
    expect(session.user, isNull);
  });
}
