import 'package:get/get.dart';

import '../../data/models/place_model.dart';
import '../../data/services/favorite_service.dart';
import '../../data/services/session_service.dart';

/// Controlador del módulo `favorites`: consulta y gestiona la lista personal de favoritos.
class FavoritesController extends GetxController {
  final FavoriteService _favoriteService;
  final SessionService _sessionService;

  FavoritesController({
    required this._favoriteService,
    required this._sessionService,
  });

  final RxList<PlaceModel> favorites = <PlaceModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  void loadFavorites() {
    final user = _sessionService.usuarioActual();
    if (user == null) {
      favorites.clear();
      return;
    }
    favorites.assignAll(_favoriteService.listar(user));
  }

  Future<void> removeFavorite(String placeId) async {
    final user = _sessionService.usuarioActual();
    if (user == null) return;
    await _favoriteService.establecer(user, placeId, false);
    loadFavorites();
  }
}
