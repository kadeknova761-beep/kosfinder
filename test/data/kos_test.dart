import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos.dart';

void main() {
  test('US01-AC1: parsing KosRingkas dari JSON dengan harga int', () {
    final kos = KosRingkas.fromJson({
      'id': 'kos-1',
      'nama': 'Kos Melati',
      'area': 'Singaraja',
      'tipe': 'putri',
      'harga_dasar': 1500000,
      'fasilitas': ['WiFi', 'AC'],
      'jumlah_kamar': 5,
      'kamar_tersedia': 2,
    });

    expect(kos.id, 'kos-1');
    expect(kos.hargaDasar, isA<int>());
    expect(kos.hargaDasar, 1500000);
    expect(kos.fasilitas, ['WiFi', 'AC']);
    expect(kos.labelKetersediaan, '2 kamar tersedia');
  });

  test('US02-AC1: parsing Kos detail dan label Penuh jika kamar tersedia 0', () {
    final kos = Kos.fromJson({
      'id': 'kos-2',
      'pemilik_id': 'user-1',
      'nama': 'Kos Anggrek',
      'alamat': 'Jl. Udayana No. 10',
      'area': 'Singaraja',
      'tipe': 'campur',
      'harga_dasar': 900000,
      'fasilitas': ['WiFi'],
      'deskripsi': 'Dekat kampus',
      'nama_pemilik': 'Budi',
      'no_whatsapp': '081234567890',
      'jumlah_kamar': 3,
      'kamar_tersedia': 0,
    });

    expect(kos.alamat, 'Jl. Udayana No. 10');
    expect(kos.noWhatsapp, '081234567890');
    expect(kos.labelKetersediaan, 'Penuh');
  });
}
