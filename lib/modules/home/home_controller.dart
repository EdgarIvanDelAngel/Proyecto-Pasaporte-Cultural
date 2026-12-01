import 'package:get/get.dart';

import '../../data/models/challenge_model.dart';
import '../../data/models/user_model.dart';
import '../../data/services/challenge_service.dart';
import '../../data/services/favorite_service.dart';
import '../../data/services/session_service.dart';
import '../../data/services/visit_service.dart';

/// Controlador del módulo `home`: coordina el resumen del usuario y sus 3 retos activos.
class HomeController extends GetxController {
  final SessionService _sessionService;
  final VisitService _visitService;
  final FavoriteService _favoriteService;
  final ChallengeService _challengeService;

  HomeController({
    required this._sessionService,
    required this._visitService,
    required this._favoriteService,
    required this._challengeService,
  });

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxInt distinctVisitedCount = 0.obs;
  final RxInt favoritesCount = 0.obs;
  final RxList<ChallengeProgress> activeChallenges = <ChallengeProgress>[].obs;

  @override
  void onInit() {
    super.onInit();
    refreshSummary();
  }

  void refreshSummary() {
    final user = _sessionService.usuarioActual();
    currentUser.value = user;
    if (user == null) {
      distinctVisitedCount.value = 0;
      favoritesCount.value = 0;
      activeChallenges.clear();
      return;
    }

    distinctVisitedCount.value = _visitService.contarLugaresDistintosVisitados(
      user,
    );
    favoritesCount.value = _favoriteService.contar(user);
    activeChallenges.assignAll(
      _challengeService.listarActivos(user, limite: 3),
    );
  }
}
