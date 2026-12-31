/// Exception aplikasi dengan pesan error ramah berbahasa Indonesia.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
