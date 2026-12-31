import 'package:intl/intl.dart';

/// Utilitas format uang (Rupiah bulat), tanggal WITA, dan nomor WhatsApp.
class FormatUtil {
  const FormatUtil._();

  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Memformat nominal Rupiah bulat (`int`), misalnya `2000000` -> `Rp2.000.000`.
  static String rupiah(int nominal) {
    final pola = NumberFormat.decimalPattern('id_ID');
    if (nominal < 0) {
      return '-Rp${pola.format(nominal.abs())}';
    }
    return 'Rp${pola.format(nominal)}';
  }

  /// Mengonversi waktu ke zona WITA (UTC+8).
  static DateTime keWita(DateTime waktu) {
    final wita = waktu.toUtc().add(const Duration(hours: 8));
    return DateTime(
      wita.year,
      wita.month,
      wita.day,
      wita.hour,
      wita.minute,
      wita.second,
    );
  }

  /// Mengembalikan waktu saat ini dalam zona WITA (UTC+8).
  static DateTime sekarangWita() => keWita(DateTime.now().toUtc());

  /// Memformat tanggal ke bahasa Indonesia, misalnya `31 Desember 2026`.
  static String tanggalIndonesia(DateTime tanggal) {
    final wita = keWita(tanggal);
    final bulan = _namaBulan[wita.month - 1];
    return '${wita.day} $bulan ${wita.year}';
  }

  /// Menormalisasi nomor WhatsApp Indonesia ke awalan `628...`.
  static String normalisasiWhatsApp(String nomor) {
    final digit = nomor.replaceAll(RegExp(r'[^0-9]'), '');
    if (digit.isEmpty) {
      return '';
    }
    if (digit.startsWith('0')) {
      return '62${digit.substring(1)}';
    }
    if (digit.startsWith('8')) {
      return '62$digit';
    }
    return digit;
  }
}
