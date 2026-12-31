import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';
import '../models/kos.dart';

/// Kontrak akses data kos agar Provider dapat diuji dengan fake manual.
abstract class KosRepository {
  Future<List<KosRingkas>> ambilDaftarKos({
    int halaman = 0,
    int batas = 20,
  });

  Future<Kos?> ambilDetailKos(String id);
}

/// Implementasi `KosRepository` menggunakan Supabase.
class SupabaseKosRepository implements KosRepository {
  SupabaseKosRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<List<KosRingkas>> ambilDaftarKos({
    int halaman = 0,
    int batas = 20,
  }) async {
    try {
      final dari = halaman * batas;
      final sampai = dari + batas - 1;

      final hasil = await _client
          .from('v_kos_publik')
          .select(
            'id, nama, area, tipe, harga_dasar, fasilitas, '
            'jumlah_kamar, kamar_tersedia',
          )
          .order('created_at', ascending: false)
          .range(dari, sampai);

      return hasil.map(KosRingkas.fromJson).toList();
    } on SocketException {
      throw const AppException(
        'Koneksi internet terputus. Periksa jaringan Anda lalu coba lagi.',
      );
    } on PostgrestException {
      throw const AppException(
        'Gagal memuat daftar kos dari server. Silakan coba lagi.',
      );
    } catch (_) {
      throw const AppException(
        'Terjadi gangguan saat memuat daftar kos. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<Kos?> ambilDetailKos(String id) async {
    try {
      final hasil = await _client
          .from('v_kos_publik')
          .select(
            'id, pemilik_id, nama, alamat, area, tipe, harga_dasar, '
            'fasilitas, deskripsi, nama_pemilik, no_whatsapp, '
            'jumlah_kamar, kamar_tersedia',
          )
          .eq('id', id)
          .maybeSingle();

      if (hasil == null) {
        return null;
      }
      return Kos.fromJson(hasil);
    } on SocketException {
      throw const AppException(
        'Koneksi internet terputus. Periksa jaringan Anda lalu coba lagi.',
      );
    } on PostgrestException {
      throw const AppException(
        'Gagal memuat detail kos. Silakan coba lagi.',
      );
    } catch (_) {
      throw const AppException(
        'Terjadi gangguan saat memuat detail kos. Silakan coba lagi.',
      );
    }
  }
}
