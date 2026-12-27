import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saku_serba/main.dart';
import 'package:saku_serba/setelan.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('navigasi dan tambah catatan', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(MyApp(setelan: Setelan(prefs)));
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsOneWidget);

    await tester.tap(find.text('Semua Fitur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catatan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'halo');
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();

    expect(find.text('halo'), findsOneWidget);
    expect(prefs.getStringList('catatan'), ['halo']);
  });

  test('urutan menu tersimpan', () async {
    SharedPreferences.setMockInitialValues({});
    final setelan = Setelan(await SharedPreferences.getInstance());
    setelan.pindahMenu(0, 3);
    expect(setelan.urutan.take(3), ['catatan', 'spin', 'sertifikat']);
  });
}
