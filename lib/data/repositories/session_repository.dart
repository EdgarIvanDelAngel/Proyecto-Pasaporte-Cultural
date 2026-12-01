import '../providers/local_storage_provider.dart';

/// Repositorio de sesión persistente entre ejecuciones.
class SessionRepository {
  final LocalStorageProvider _storage;

  SessionRepository(this._storage);

  String? getActiveUserId() => _storage.readActiveUserId();

  Future<void> saveActiveUserId(String userId) async {
    await _storage.writeActiveUserId(userId);
  }

  Future<void> clearActiveUserId() async {
    await _storage.clearActiveUserId();
  }
}
