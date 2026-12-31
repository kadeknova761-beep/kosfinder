import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/data/models/kos.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/providers/kos_detail_provider.dart';

class _FakeDetailKosRepository implements KosRepository {
  Kos? Function(String id)? onAmbilDetail;

  @override
  Future<List<KosRingkas>> ambilDaftarKos({
    int halaman = 0,
    int batas = 20,
  }) async =>
      const [];

  @override
  Future<Kos?> ambilDetailKos(String id) async {
    return onAmbilDetail?.call(id);
  }
}

void main() {
  test('US02-AC1: muatDetail berhasil memuat data kos', () async {
    final repo = _FakeDetailKosRepository()
      ..onAmbilDetail = (id) => Kos(
            id: id,
            pemilikId: 'p1',
            nama: 'Kos Melati',
            alamat: 'Jl. Melati 1',
            area: 'Singaraja',
            tipe: 'putri',
            hargaDasar: 1200000,
            fasilitas: const ['WiFi'],
            deskripsi: 'Bersih',
            namaPemilik: 'Ibu Ani',
            noWhatsapp: '081234567890',
            jumlahKamar: 4,
            kamarTersedia: 2,
          );

    final provider = KosDetailProvider(repo);
    await provider.muatDetail('k1');

    expect(provider.status, DetailStatus.loaded);
    expect(provider.kos?.nama, 'Kos Melati');
  });

  test('US02-AC2: muatDetail ketika kos tidak ditemukan menghasilkan notFound',
      () async {
    final repo = _FakeDetailKosRepository();
    final provider = KosDetailProvider(repo);

    await provider.muatDetail('tidak-ada');
    expect(provider.status, DetailStatus.notFound);
    expect(provider.kos, isNull);
  });

  test('US02: muatDetail saat gagal menghasilkan status error', () async {
    final repo = _FakeDetailKosRepository()
      ..onAmbilDetail = (_) => throw const AppException('Koneksi gagal');
    final provider = KosDetailProvider(repo);

    await provider.muatDetail('k1');
    expect(provider.status, DetailStatus.error);
    expect(provider.errorMessage, 'Koneksi gagal');
  });
}
