import 'package:get/get.dart';

import '../../data/models/user_model.dart';
import '../../data/services/favorite_service.dart';
import '../../data/services/session_service.dart';
import '../../data/services/visit_service.dart';
import '../../routes/app_routes.dart';

/// Controlador del módulo `profile`: muestra datos del usuario, estadísticas y cierre de sesión.
class ProfileController extends GetxController {
  final SessionService _sessionService;
  final VisitService _visitService;
  final FavoriteService _favoriteService;

  ProfileController({
    required this._sessionService,
    required this._visitService,
    required this._favoriteService,
  });

  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxInt totalVisits = 0.obs;
  final RxInt distinctPlaces = 0.obs;
  final RxInt favoritesCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  void loadProfile() {
    final active = _sessionService.usuarioActual();
    user.value = active;
    if (active == null) return;
    totalVisits.value = _visitService.contarVisitasTotales(active);
    distinctPlaces.value = _visitService.contarLugaresDistintosVisitados(
      active,
    );
    favoritesCount.value = _favoriteService.contar(active);
  }

  Future<void> logout() async {
    await _sessionService.cerrarSesion();
    Get.offAllNamed(AppRoutes.access);
  }
}
