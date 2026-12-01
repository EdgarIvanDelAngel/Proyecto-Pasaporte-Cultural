import 'package:get/get.dart';

import '../../core/app_errors.dart';
import '../../core/cultural_category.dart';
import '../../data/models/place_model.dart';
import '../../data/services/favorite_service.dart';
import '../../data/services/place_service.dart';
import '../../data/services/session_service.dart';

/// Controlador del módulo `places`: catálogo de lugares activos, filtros y detalle.
class PlacesController extends GetxController {
  final PlaceService _placeService;
  final FavoriteService _favoriteService;
  final SessionService _sessionService;

  PlacesController({
    required this._placeService,
    required this._favoriteService,
    required this._sessionService,
  });

  final RxList<PlaceModel> places = <PlaceModel>[].obs;
  final RxList<String> municipalities = <String>[].obs;
  final RxString searchText = ''.obs;
  final Rxn<CulturalCategory> selectedCategory = Rxn<CulturalCategory>();
  final RxnString selectedMunicipality = RxnString();
  final RxSet<String> favoriteIds = <String>{}.obs;
  final RxnString feedbackMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    refreshCatalog();
  }

  void refreshCatalog() {
    municipalities.assignAll(_placeService.listarMunicipiosActivos());
    places.assignAll(
      _placeService.buscar(
        texto: searchText.value,
        categoria: selectedCategory.value,
        municipio: selectedMunicipality.value,
      ),
    );
    _syncFavorites();
  }

  void _syncFavorites() {
    final user = _sessionService.usuarioActual();
    if (user == null) {
      favoriteIds.clear();
      return;
    }
    final favs = _favoriteService.listar(user);
    favoriteIds.assignAll(favs.map((p) => p.id));
  }

  void updateSearch(String value) {
    searchText.value = value;
    refreshCatalog();
  }

  void updateCategory(CulturalCategory? category) {
    selectedCategory.value = category;
    refreshCatalog();
  }

  void updateMunicipality(String? municipality) {
    selectedMunicipality.value = municipality;
    refreshCatalog();
  }

  void clearFilters() {
    searchText.value = '';
    selectedCategory.value = null;
    selectedMunicipality.value = null;
    refreshCatalog();
  }

  PlaceModel? getPlaceById(String id) => _placeService.obtenerOpcional(id);

  bool isFavorite(String placeId) => favoriteIds.contains(placeId);

  Future<bool?> toggleFavorite(String placeId) async {
    final user = _sessionService.usuarioActual();
    final targetState = !isFavorite(placeId);
    try {
      final result = await _favoriteService.establecer(
        user,
        placeId,
        targetState,
      );
      _syncFavorites();
      feedbackMessage.value = result
          ? 'Agregado a tus favoritos.'
          : 'Eliminado de tus favoritos.';
      return result;
    } on AppException catch (error) {
      feedbackMessage.value = error.message;
      return null;
    }
  }
}
