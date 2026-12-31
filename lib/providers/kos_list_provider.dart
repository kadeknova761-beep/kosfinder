import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../data/models/kos.dart';
import '../data/repositories/kos_repository.dart';

/// Status pemuatan daftar kos.
enum LoadStatus { initial, loading, loaded, empty, error }

/// Mengelola state daftar kos publik dan paginasi 20 item per halaman.
class KosListProvider extends ChangeNotifier {
  KosListProvider(this._repository);

  static const int _batasPerHalaman = 20;

  final KosRepository _repository;

  final List<KosRingkas> _items = [];
  LoadStatus _status = LoadStatus.initial;
  String? _errorMessage;
  int _halaman = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  List<KosRingkas> get items => List.unmodifiable(_items);
  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  /// Memuat halaman pertama daftar kos.
  Future<void> muatAwal() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    _halaman = 0;
    _hasMore = true;
    notifyListeners();

    try {
      final hasil = await _repository.ambilDaftarKos(
        halaman: 0,
        batas: _batasPerHalaman,
      );
      _items
        ..clear()
        ..addAll(hasil);
      _hasMore = hasil.length == _batasPerHalaman;
      _status = _items.isEmpty ? LoadStatus.empty : LoadStatus.loaded;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _errorMessage = 'Terjadi gangguan saat memuat daftar kos.';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Memuat halaman berikutnya untuk paginasi.
  Future<void> muatLagi() async {
    if (!_hasMore || _isLoadingMore || _status == LoadStatus.loading) {
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    try {
      final halamanBerikutnya = _halaman + 1;
      final hasil = await _repository.ambilDaftarKos(
        halaman: halamanBerikutnya,
        batas: _batasPerHalaman,
      );
      _halaman = halamanBerikutnya;
      _items.addAll(hasil);
      _hasMore = hasil.length == _batasPerHalaman;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat data tambahan.';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Menyegarkan daftar kos dari awal.
  Future<void> segarkan() => muatAwal();
}
