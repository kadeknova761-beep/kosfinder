import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../data/models/kos.dart';
import '../data/repositories/kos_repository.dart';

/// Status pemuatan detail kos.
enum DetailStatus { initial, loading, loaded, notFound, error }

/// Mengelola state halaman detail kos.
class KosDetailProvider extends ChangeNotifier {
  KosDetailProvider(this._repository);

  final KosRepository _repository;

  DetailStatus _status = DetailStatus.initial;
  Kos? _kos;
  String? _errorMessage;

  DetailStatus get status => _status;
  Kos? get kos => _kos;
  String? get errorMessage => _errorMessage;

  /// Memuat detail kos berdasarkan [id].
  Future<void> muatDetail(String id) async {
    _status = DetailStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final hasil = await _repository.ambilDetailKos(id);
      if (hasil == null) {
        _kos = null;
        _status = DetailStatus.notFound;
      } else {
        _kos = hasil;
        _status = DetailStatus.loaded;
      }
    } on AppException catch (e) {
      _errorMessage = e.message;
      _status = DetailStatus.error;
    } catch (_) {
      _errorMessage = 'Terjadi gangguan saat memuat detail kos.';
      _status = DetailStatus.error;
    }
    notifyListeners();
  }
}
