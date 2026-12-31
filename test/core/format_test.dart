import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/utils/format.dart';

void main() {
  test('N04: format Rupiah bulat tanpa desimal', () {
    expect(FormatUtil.rupiah(2000000), 'Rp2.000.000');
    expect(FormatUtil.rupiah(900000), 'Rp900.000');
    expect(FormatUtil.rupiah(0), 'Rp0');
  });

  test('US02-AC3: normalisasi nomor WhatsApp ke awalan 628', () {
    expect(FormatUtil.normalisasiWhatsApp('0812-3456-7890'), '6281234567890');
    expect(FormatUtil.normalisasiWhatsApp('+62 812 3456 7890'), '6281234567890');
    expect(FormatUtil.normalisasiWhatsApp('81234567890'), '6281234567890');
    expect(FormatUtil.normalisasiWhatsApp(''), '');
  });

  test('N04: konversi UTC ke WITA (UTC+8) dan format tanggal Indonesia', () {
    final utc = DateTime.utc(2026, 12, 31, 18, 0); // 02:00 WITA hari berikutnya
    final wita = FormatUtil.keWita(utc);
    expect(wita.year, 2027);
    expect(wita.month, 1);
    expect(wita.day, 1);
    expect(FormatUtil.tanggalIndonesia(utc), '1 Januari 2027');
  });
}
