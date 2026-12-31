import 'package:flutter_test/flutter_test.dart';

import 'package:kosfinder/app.dart';
import 'package:kosfinder/data/models/kos.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';

class _FakeKosRepository implements KosRepository {
  @override
  Future<List<KosRingkas>> ambilDaftarKos({
    int halaman = 0,
    int batas = 20,
  }) async {
    return const [
      KosRingkas(
        id: '1',
        nama: 'Kos Contoh',
        area: 'Singaraja',
        tipe: 'putra',
        hargaDasar: 1000000,
        fasilitas: ['WiFi'],
        jumlahKamar: 2,
        kamarTersedia: 1,
      ),
    ];
  }

  @override
  Future<Kos?> ambilDetailKos(String id) async => null;
}

void main() {
  testWidgets('N02: tampilkan layar konfigurasi jika belum diisi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KosFinderApp(configured: false));

    expect(find.text('Konfigurasi belum diisi'), findsOneWidget);
  });

  testWidgets('N02: tampilkan aplikasi jika konfigurasi sudah diisi',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      KosFinderApp(
        configured: true,
        kosRepository: _FakeKosRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KosFinder'), findsOneWidget);
    expect(find.text('Kos Contoh'), findsOneWidget);
  });
}
