import 'package:flutter_test/flutter_test.dart';

import 'package:kosfinder/app.dart';

void main() {
  testWidgets('N02: tampilkan layar konfigurasi jika belum diisi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KosFinderApp(configured: false));

    expect(find.text('Konfigurasi belum diisi'), findsOneWidget);
  });

  testWidgets('N02: tampilkan aplikasi jika konfigurasi sudah diisi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KosFinderApp(configured: true));

    expect(find.text('KosFinder siap dijalankan'), findsOneWidget);
  });
}
