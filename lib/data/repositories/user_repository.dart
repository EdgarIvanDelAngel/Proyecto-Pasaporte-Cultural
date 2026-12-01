import '../../core/app_constants.dart';
import '../models/user_model.dart';
import '../providers/local_storage_provider.dart';

/// Repositorio de usuarios que abstrae el proveedor de almacenamiento.
class UserRepository {
  final LocalStorageProvider _storage;

  UserRepository(this._storage);

  List<UserModel> getAll() {
    return _storage
        .readAll(AppConstants.usersBox)
        .map(UserModel.fromMap)
        .toList(growable: false);
  }

  UserModel? getById(String id) {
    final map = _storage.readByKey(AppConstants.usersBox, id.trim());
    return map == null ? null : UserModel.fromMap(map);
  }

  UserModel? getByCredential(String credential) {
    final normalized = credential.trim().toLowerCase();
    for (final user in getAll()) {
      if (user.accessCredential.toLowerCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  Future<void> save(UserModel user) async {
    await _storage.write(AppConstants.usersBox, user.id, user.toMap());
  }

  Future<void> saveAll(List<UserModel> users) async {
    final entries = <String, Map<String, dynamic>>{
      for (final user in users) user.id: user.toMap(),
    };
    await _storage.writeAll(AppConstants.usersBox, entries);
  }
}
