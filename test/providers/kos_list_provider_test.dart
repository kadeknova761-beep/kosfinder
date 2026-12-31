import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/data/models/kos.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';

class _FakeKosRepository implements KosRepository {
  List<KosRingkas> Function(int halaman, int batas)? onAmbilDaftar;

  @override
  Future<List<KosRingkas>> ambilDaftarKos({
    int halaman = 0,
    int batas = 20,
  }) async {
    return onAmbilDaftar?.call(halaman, batas) ?? const [];
  }

  @override
  Future<Kos?> ambilDetailKos(String id) async => null;
}

KosRingkas _buatKos(int indeks) => KosRingkas(
      id: 'kos-$indeks',
      nama: 'Kos $indeks',
      area: 'Singaraja',
      tipe: 'campur',
      hargaDasar: 1000000 + indeks * 100000,
      fasilitas: const ['WiFi'],
      jumlahKamar: 4,
      kamarTersedia: 2,
    );

void main() {
  test('US01-AC1: muatAwal dan muatLagi memuat halaman pertama dan kedua',
      () async {
    final repo = _FakeKosRepository()
      ..onAmbilDaftar = (halaman, batas) {
        if (halaman == 0) {
          return List.generate(20, _buatKos);
        }
        return [_buatKos(21)];
      };
    final provider = KosListProvider(repo);

    await provider.muatAwal();
    expect(provider.status, LoadStatus.loaded);
    expect(provider.items.length, 20);
    expect(provider.hasMore, isTrue);

    await provider.muatLagi();
    expect(provider.items.length, 21);
    expect(provider.hasMore, isFalse);
  });

  test('US01-AC2: muatAwal dengan data kosong menghasilkan status empty',
      () async {
    final repo = _FakeKosRepository();
    final provider = KosListProvider(repo);

    await provider.muatAwal();
    expect(provider.status, LoadStatus.empty);
    expect(provider.items, isEmpty);
  });

  test('US01-AC3: muatAwal saat koneksi gagal menghasilkan status error',
      () async {
    final repo = _FakeKosRepository()
      ..onAmbilDaftar = (_, _) => throw const AppException('Koneksi gagal');
    final provider = KosListProvider(repo);

    await provider.muatAwal();
    expect(provider.status, LoadStatus.error);
    expect(provider.errorMessage, 'Koneksi gagal');
  });
}
