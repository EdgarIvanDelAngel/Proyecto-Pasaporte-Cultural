import '../../core/app_constants.dart';
import '../models/favorite_model.dart';
import '../providers/local_storage_provider.dart';

/// Repositorio de favoritos (relación única usuario–lugar).
class FavoriteRepository {
  final LocalStorageProvider _storage;

  FavoriteRepository(this._storage);

  List<FavoriteModel> getByUser(String userId) {
    final normalizedId = userId.trim();
    final items = _storage
        .readAll(AppConstants.favoritesBox)
        .map(FavoriteModel.fromMap)
        .where((favorite) => favorite.userId == normalizedId)
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<FavoriteModel>.unmodifiable(items);
  }

  bool exists(String userId, String placeId) {
    final key = FavoriteModel.buildKey(userId, placeId);
    return _storage.containsKey(AppConstants.favoritesBox, key);
  }

  Future<void> save(FavoriteModel favorite) async {
    await _storage.write(
      AppConstants.favoritesBox,
      favorite.compositeKey,
      favorite.toMap(),
    );
  }

  Future<void> delete(String userId, String placeId) async {
    final key = FavoriteModel.buildKey(userId, placeId);
    await _storage.delete(AppConstants.favoritesBox, key);
  }
}
