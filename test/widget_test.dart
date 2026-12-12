import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_aplikasi/main.dart';
import 'package:flutter_aplikasi/features/auth/screens/halaman_akun_page.dart';
import 'package:flutter_aplikasi/features/auth/screens/pilih_peran_page.dart';
import 'package:flutter_aplikasi/features/tunanetra/screens/minta_bantuan_page.dart';
import 'package:flutter_aplikasi/features/tunanetra/screens/panggilan_berakhir_page.dart';
import 'package:flutter_aplikasi/features/relawan/screens/menu_relawan_page.dart';
import 'package:flutter_aplikasi/features/relawan/screens/permintaan_bantuan_page.dart';
import 'package:flutter_aplikasi/shared/screens/tampilan_call_page.dart';

void main() {
  testWidgets('ending a call opens the call-ended page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: VideoCallPage()));

    await tester.tap(find.text('AKHIRI PANGGILAN'));
    await tester.pumpAndSettle();

    expect(find.text('Panggilan Berakhir'), findsOneWidget);
  });

  testWidgets('rating enables finish, then home returns to request-help page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PanggilanBerakhirPage()));
    await tester.pumpAndSettle();

    ElevatedButton finishButton() => tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Selesai'),
        matching: find.byType(ElevatedButton),
      ),
    );
    ElevatedButton homeButton() => tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Kembali ke Beranda'),
        matching: find.byType(ElevatedButton),
      ),
    );

    expect(finishButton().onPressed, isNull);
    expect(homeButton().onPressed, isNull);

    await tester.tap(find.byIcon(Icons.star_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(finishButton().onPressed, isNotNull);
    expect(homeButton().onPressed, isNull);

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(finishButton().onPressed, isNull);
    expect(homeButton().onPressed, isNotNull);

    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();

    expect(find.text('MINTA BANTUAN'), findsOneWidget);
  });

  testWidgets('tunanetra login navigates to request-help home page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saya membutuhkan bantuan'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('continueButton')));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('accountSubmitButton')));
    await tester.tap(find.byKey(const Key('accountSubmitButton')));
    await tester.pumpAndSettle();

    expect(find.byType(MyHomePage), findsOneWidget);
    expect(find.text('MINTA BANTUAN'), findsOneWidget);
  });

  testWidgets('volunteer login opens menu, then help request', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HalamanAkunPage(peran: PeranPengguna.inginMembantu),
      ),
    );

    await tester.tap(find.byKey(const Key('accountSubmitButton')));
    await tester.pumpAndSettle();
    expect(find.byType(MenuRelawanPage), findsOneWidget);

    await tester.tap(find.text('MULAI MEMBANTU'));
    await tester.pumpAndSettle();
    expect(find.byType(PermintaanBantuanPage), findsOneWidget);
  });
}