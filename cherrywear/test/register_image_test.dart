import 'package:cherrywear/screens/auth/register.dart';
import 'package:cherrywear/widgets/auth/image_picker_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Izbor slike pri registraciji', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.tap(find.byTooltip('Izaberi profilnu sliku'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Galerija'), findsOneWidget);
    await tester.tap(find.text('Ukloni sliku'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      tester.widget<PickImageWidget>(find.byType(PickImageWidget)).pickedImage,
      isNull,
    );
  });

  testWidgets('Dijalog vraća izbor galerije ili odustajanje', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    final selection = imagePickerDialog(context);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Galerija'));
    await tester.pumpAndSettle();
    expect(await selection, PictureAction.gallery);
    final cancelled = imagePickerDialog(context);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(await cancelled, isNull);
  });
}
