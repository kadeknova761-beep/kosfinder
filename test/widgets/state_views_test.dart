import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/widgets/state_views.dart';

void main() {
  testWidgets('N03: tampilkan LoadingView', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoadingView())),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Memuat data...'), findsOneWidget);
  });

  testWidgets('N03: tampilkan EmptyView dan tombol aksi opsional',
      (WidgetTester tester) async {
    var ditekan = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyView(
            pesan: 'Belum ada kos',
            labelAksi: 'Reset',
            onAksi: () => ditekan = true,
          ),
        ),
      ),
    );

    expect(find.text('Belum ada kos'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    expect(ditekan, isTrue);
  });

  testWidgets('N03: tampilkan ErrorView dan tombol Coba lagi memanggil callback',
      (WidgetTester tester) async {
    var dicoba = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            pesan: 'Koneksi gagal',
            onCobaLagi: () => dicoba = true,
          ),
        ),
      ),
    );

    expect(find.text('Koneksi gagal'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    expect(dicoba, isTrue);
  });
}
