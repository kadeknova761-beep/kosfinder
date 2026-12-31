/// Ringkasan data kos untuk tampilan daftar publik.
class KosRingkas {
  const KosRingkas({
    required this.id,
    required this.nama,
    required this.area,
    required this.tipe,
    required this.hargaDasar,
    required this.fasilitas,
    required this.jumlahKamar,
    required this.kamarTersedia,
  });

  final String id;
  final String nama;
  final String area;
  final String tipe;
  final int hargaDasar;
  final List<String> fasilitas;
  final int jumlahKamar;
  final int kamarTersedia;

  /// Label ketersediaan kamar untuk kartu daftar dan detail.
  String get labelKetersediaan =>
      kamarTersedia > 0 ? '$kamarTersedia kamar tersedia' : 'Penuh';

  factory KosRingkas.fromJson(Map<String, dynamic> json) {
    return KosRingkas(
      id: json['id'] as String,
      nama: json['nama'] as String,
      area: json['area'] as String,
      tipe: json['tipe'] as String,
      hargaDasar: (json['harga_dasar'] as num).toInt(),
      fasilitas: _parseFasilitas(json['fasilitas']),
      jumlahKamar: (json['jumlah_kamar'] as num? ?? 0).toInt(),
      kamarTersedia: (json['kamar_tersedia'] as num? ?? 0).toInt(),
    );
  }
}

/// Detail lengkap kos termasuk kontak pemilik.
class Kos extends KosRingkas {
  const Kos({
    required super.id,
    required super.nama,
    required super.area,
    required super.tipe,
    required super.hargaDasar,
    required super.fasilitas,
    required super.jumlahKamar,
    required super.kamarTersedia,
    required this.pemilikId,
    required this.alamat,
    required this.deskripsi,
    required this.namaPemilik,
    required this.noWhatsapp,
    this.aktif = true,
  });

  final String pemilikId;
  final String alamat;
  final String deskripsi;
  final String namaPemilik;
  final String noWhatsapp;
  final bool aktif;

  factory Kos.fromJson(Map<String, dynamic> json) {
    return Kos(
      id: json['id'] as String,
      pemilikId: json['pemilik_id'] as String,
      nama: json['nama'] as String,
      alamat: json['alamat'] as String? ?? '',
      area: json['area'] as String,
      tipe: json['tipe'] as String,
      hargaDasar: (json['harga_dasar'] as num).toInt(),
      fasilitas: _parseFasilitas(json['fasilitas']),
      deskripsi: json['deskripsi'] as String? ?? '',
      namaPemilik: json['nama_pemilik'] as String? ?? '',
      noWhatsapp: json['no_whatsapp'] as String? ?? '',
      jumlahKamar: (json['jumlah_kamar'] as num? ?? 0).toInt(),
      kamarTersedia: (json['kamar_tersedia'] as num? ?? 0).toInt(),
      aktif: json['aktif'] as bool? ?? true,
    );
  }
}

List<String> _parseFasilitas(Object? raw) {
  if (raw is List) {
    return raw.map((item) => item.toString()).toList();
  }
  return const [];
}
